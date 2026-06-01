from __future__ import annotations

import csv
import io
import re
from decimal import Decimal, InvalidOperation, ROUND_HALF_UP
from typing import Any, Dict, List, Optional, Tuple
from xml.etree import ElementTree as ET

OV4_CODES = {"ОВ-04", "ОВ-4", "OB-04", "OB-4"}
TWO = Decimal("0.01")

AMOUNT_NAMES = ["Сумма", "СуммаВыплаты", "РазмерВыплаты", "СуммаНачисления", "СуммаОклад", "Начислено"]
SIZE_NAMES = ["РазмерФЧ", "РазмерФиксЧ", "РазмерФиксированнойЧасти"]
SHTAT_NAMES = ["ШтатЕд", "КоличествоСтавок", "КолСтавок", "Ставка"]
NORM_NAMES = ["РабВремяНорма", "РабочееВремяНорма", "НормаРабВремени"]
FACT_NAMES = ["РабВремяФакт", "РабочееВремяФакт", "ФактРабВремени", "ОтработанныеФактическиеЧасы"]
CODE_NAMES = ["КодВыплаты", "Код"]

# RH_SALARY_TEXT_PRESERVE_V4_START
# We parse XML only for calculations, then replace text inside existing РазмерФЧ tags
# in the original XML string. This preserves namespaces/prefixes such as ЕФС8/УТ8 and
# prevents ElementTree from rewriting the file with ns0/ns1/ns2.
_SIZE_TAG_RE = re.compile(
    r"(<(?:[\wА-Яа-яЁё.-]+:)?(?:РазмерФЧ|РазмерФиксЧ|РазмерФиксированнойЧасти)\b[^>]*>)(.*?)(</(?:[\wА-Яа-яЁё.-]+:)?(?:РазмерФЧ|РазмерФиксЧ|РазмерФиксированнойЧасти)>)",
    re.DOTALL,
)
# RH_SALARY_TEXT_PRESERVE_V4_END


def _local(tag: str) -> str:
    if "}" in tag:
        return tag.split("}", 1)[1]
    if ":" in tag:
        return tag.split(":", 1)[1]
    return tag


def _children(el: ET.Element, name: str) -> List[ET.Element]:
    return [x for x in list(el) if _local(x.tag) == name]


def _child(el: ET.Element, name: str) -> Optional[ET.Element]:
    for x in list(el):
        if _local(x.tag) == name:
            return x
    return None


def _find_first(el: ET.Element, names: str | List[str]) -> Optional[ET.Element]:
    wanted = {names} if isinstance(names, str) else set(names)
    if _local(el.tag) in wanted:
        return el
    for x in el.iter():
        if _local(x.tag) in wanted:
            return x
    return None


def _find_direct_or_deep(el: ET.Element, names: List[str]) -> Optional[ET.Element]:
    for name in names:
        direct = _child(el, name)
        if direct is not None:
            return direct
    return _find_first(el, names)


def _text(el: Optional[ET.Element]) -> str:
    if el is None or el.text is None:
        return ""
    return str(el.text).strip()


def _dec(value: Any) -> Optional[Decimal]:
    s = str(value or "").strip().replace(" ", "").replace("\u00a0", "").replace(",", ".")
    if not s:
        return None
    try:
        return Decimal(s)
    except (InvalidOperation, ValueError):
        return None


def _money(value: Decimal) -> str:
    return str(value.quantize(TWO, rounding=ROUND_HALF_UP))


def _register_namespaces(xml_text: str) -> None:
    try:
        for prefix, uri in ET.iterparse(io.StringIO(xml_text), events=("start-ns",)):
            ET.register_namespace(prefix or "", uri)
    except Exception:
        pass


def _build_parent_map(root: ET.Element) -> Dict[int, ET.Element]:
    return {id(ch): p for p in root.iter() for ch in list(p)}


def _path(el: Optional[ET.Element], parent: Dict[int, ET.Element]) -> str:
    parts: List[str] = []
    cur = el
    for _ in range(40):
        if cur is None:
            break
        parts.append(_local(cur.tag))
        cur = parent.get(id(cur))
    return "/" + "/".join(reversed(parts)) if parts else ""


def _nearest_ancestor_with(parent: Dict[int, ET.Element], start: ET.Element, required_groups: List[List[str]]) -> Optional[ET.Element]:
    cur: Optional[ET.Element] = start
    for _ in range(30):
        if cur is None:
            return None
        ok = True
        for names in required_groups:
            if _find_first(cur, names) is None:
                ok = False
                break
        if ok:
            return cur
        cur = parent.get(id(cur))
    return None


def _person_hint(el: ET.Element, parent: Dict[int, ET.Element]) -> str:
    cur: Optional[ET.Element] = el
    for _ in range(12):
        if cur is None:
            break
        snils = _text(_find_first(cur, ["СНИЛС", "СтраховойНомер", "СНИЛСЗЛ"]))
        fam = _text(_find_first(cur, ["Фамилия"]))
        name = _text(_find_first(cur, ["Имя"]))
        otch = _text(_find_first(cur, ["Отчество"]))
        fio = " ".join(x for x in [fam, name, otch] if x)
        if snils or fio:
            return (snils + " " + fio).strip()
        cur = parent.get(id(cur))
    return ""


def _code_elements(root: ET.Element) -> List[ET.Element]:
    result: List[ET.Element] = []
    for el in root.iter():
        if _local(el.tag) in CODE_NAMES and _text(el).upper() in OV4_CODES:
            result.append(el)
    return result


def _payment_container(code_el: ET.Element, parent: Dict[int, ET.Element]) -> ET.Element:
    # Обычно КодВыплаты находится внутри СведОЗаработПлате. Если нет — берем ближайшего родителя.
    cur = parent.get(id(code_el)) or code_el
    for _ in range(5):
        if cur is None:
            break
        lname = _local(cur.tag)
        if lname in {"СведОЗаработПлате", "СведенияОЗаработнойПлате", "СведВыплат", "Выплата", "Начисление"}:
            return cur
        nxt = parent.get(id(cur))
        if nxt is None:
            break
        cur = nxt
    return parent.get(id(code_el)) or code_el


def _amount_for_payment(pay: ET.Element) -> Optional[ET.Element]:
    for name in AMOUNT_NAMES:
        direct = _child(pay, name)
        if direct is not None:
            return direct
    return _find_first(pay, AMOUNT_NAMES)


def _csv(rows: List[Dict[str, Any]]) -> str:
    out = io.StringIO()
    fields = ["n", "status", "person", "path", "code", "old_size", "new_size", "amount", "shtat", "norm", "fact", "message"]
    writer = csv.DictWriter(out, fieldnames=fields, delimiter=";")
    writer.writeheader()
    for row in rows:
        writer.writerow({k: row.get(k, "") for k in fields})
    return "\ufeff" + out.getvalue()


def _size_nodes_in_order(root: ET.Element) -> List[ET.Element]:
    return [el for el in root.iter() if _local(el.tag) in SIZE_NAMES]


def _apply_size_replacements(original_xml: str, replacements: Dict[int, str]) -> Tuple[str, int]:
    """Replace only text inside РазмерФЧ-like tags by occurrence index.

    The occurrence order is aligned with ElementTree document traversal. All tags, prefixes,
    attributes, whitespace and declaration are taken from original_xml unchanged.
    """
    if not replacements:
        return original_xml, 0
    idx = -1
    applied = 0

    def repl(match: re.Match[str]) -> str:
        nonlocal idx, applied
        idx += 1
        if idx not in replacements:
            return match.group(0)
        applied += 1
        return match.group(1) + replacements[idx] + match.group(3)

    return _SIZE_TAG_RE.sub(repl, original_xml), applied


def transfer_salary(xml_text: str, filename: str = "uploaded.xml") -> Dict[str, Any]:
    warnings: List[str] = []
    rows: List[Dict[str, Any]] = []
    try:
        _register_namespaces(xml_text)
        root = ET.fromstring(xml_text.lstrip("\ufeff").encode("utf-8"))
    except Exception as exc:
        return {"ok": False, "filename": filename, "error": f"Некорректный XML: {exc}"}

    parent = _build_parent_map(root)
    size_nodes_order = _size_nodes_in_order(root)
    size_index_by_id = {id(el): idx for idx, el in enumerate(size_nodes_order)}
    size_replacements: Dict[int, str] = {}
    changed = 0
    skipped = 0
    same = 0
    seen_payments: set[int] = set()

    for code_el in _code_elements(root):
        code = _text(code_el).upper()
        pay = _payment_container(code_el, parent)
        if id(pay) in seen_payments:
            continue
        seen_payments.add(id(pay))

        kval = _nearest_ancestor_with(parent, pay, [SHTAT_NAMES, SIZE_NAMES])
        if kval is None:
            # Файл все равно вернется, а строка попадет в протокол.
            kval = parent.get(id(pay)) or pay

        shtat_el = _find_direct_or_deep(kval, SHTAT_NAMES)
        size_el = _find_direct_or_deep(kval, SIZE_NAMES)
        norm_el = _find_direct_or_deep(kval, NORM_NAMES)
        fact_el = _find_direct_or_deep(kval, FACT_NAMES)
        amount_el = _amount_for_payment(pay)

        shtat = _dec(_text(shtat_el))
        old_size = _dec(_text(size_el))
        norm = _dec(_text(norm_el))
        fact = _dec(_text(fact_el))
        amount = _dec(_text(amount_el))
        person = _person_hint(kval, parent)
        path = _path(kval, parent)

        row: Dict[str, Any] = {
            "n": len(rows) + 1,
            "status": "skipped",
            "person": person,
            "path": path,
            "code": code,
            "old_size": "" if old_size is None else str(old_size),
            "new_size": "",
            "amount": "" if amount is None else str(amount),
            "shtat": "" if shtat is None else str(shtat),
            "norm": "" if norm is None else str(norm),
            "fact": "" if fact is None else str(fact),
            "message": "",
        }

        if size_el is None:
            row["message"] = "Не найден элемент РазмерФЧ"
            skipped += 1
        elif amount is None:
            row["message"] = "Не заполнена или некорректна сумма ОВ-04/ОВ-4"
            skipped += 1
        elif shtat is None or shtat <= 0:
            row["message"] = "ШтатЕд / кол-во ставок должно быть больше 0"
            skipped += 1
        elif norm is None or norm <= 0:
            row["message"] = "РабВремяНорма должно быть больше 0"
            skipped += 1
        elif fact is None or fact <= 0:
            row["message"] = "РабВремяФакт должно быть больше 0"
            skipped += 1
        else:
            new_size = (amount * norm / (shtat * fact)).quantize(TWO, rounding=ROUND_HALF_UP)
            new_text = _money(new_size)
            old_text = _text(size_el)
            row["new_size"] = new_text
            if old_text.replace(",", ".") == new_text:
                row["status"] = "same"
                row["message"] = "РазмерФЧ уже соответствует формуле"
                same += 1
            else:
                row["status"] = "changed"
                row["message"] = "РазмерФЧ пересчитан по формуле"
                size_idx = size_index_by_id.get(id(size_el))
                if size_idx is None:
                    row["status"] = "skipped"
                    row["message"] = "РазмерФЧ найден в XML-дереве, но не найден в исходном тексте"
                    skipped += 1
                else:
                    size_replacements[size_idx] = new_text
                    changed += 1
        rows.append(row)

    if not rows:
        warnings.append("В XML не найдены выплаты с кодом ОВ-04/ОВ-4. Файл сохранен без изменений.")

    converted, applied_replacements = _apply_size_replacements(xml_text, size_replacements)
    if applied_replacements != len(size_replacements):
        warnings.append(
            f"РазмерФЧ пересчитан для {len(size_replacements)} строк, но в исходном XML заменено {applied_replacements}; проверьте протокол."
        )

    stem = re.sub(r"\.xml$", "", filename or "report", flags=re.I)
    download_name = f"{stem}_salary_recalc.xml"

    return {
        "ok": True,
        "filename": filename,
        "downloadName": download_name,
        "converted": converted or xml_text,
        "xml": converted or xml_text,
        "summary": {
            "foundOv4": len(rows),
            "changed": changed,
            "same": same,
            "skipped": skipped,
            "formula": "РазмерФЧ = Сумма ОВ-04 × РабВремяНорма / (ШтатЕд × РабВремяФакт)",
        },
        "rows": rows,
        "csv": _csv(rows),
        "warnings": warnings,
    }
