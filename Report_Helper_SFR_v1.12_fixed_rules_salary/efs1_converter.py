from __future__ import annotations

import re
from datetime import datetime
from pathlib import Path
from typing import Any, Dict, List, Optional, Tuple
from xml.etree import ElementTree as ET

NEW_ROOT_NS = "http://пф.рф/ЕФС-1/2026-01-01"
NEW_EFS_NS = "http://пф.рф/ВС/ЕФС/2026-01-01"
OLD_2024_ROOT_NS = "http://пф.рф/ЕФС-1/2024-01-01"
OLD_2024_EFS_NS = "http://пф.рф/ВС/ЕФС/2024-01-01"

# Версия 1.12: конвертер больше не переводит файл в формат 2022.
# Единственный целевой старый формат — 2024-01-01.
TARGET = {
    "name": "ЕФС-1 2024-01-01",
    "root_ns": OLD_2024_ROOT_NS,
    "efs_ns": OLD_2024_EFS_NS,
    "suffix": "_old_pfr",
}

# Базовые замены взяты из рабочей версии sfr_to_pfr_old_converter_fixed_v3.
# Они меняют только техническую оболочку/пространства имен СФР -> ПФР 2024.
REPLACEMENTS: Tuple[Tuple[str, str, str], ...] = (
    ("ЭДСФР", "ЭДПФР", "корневой тег документа"),
    ('xmlns:АФ8="http://пф.рф/АФ/2025-01-01"', 'xmlns:АФ5="http://пф.рф/АФ/2018-12-07"', "namespace АФ"),
    ('xmlns:ВС8="http://пф.рф/ВС/типы/2025-01-01"', 'xmlns:ВС2="http://пф.рф/ВС/типы/2017-10-23"', "namespace ВС/типы"),
    ('xmlns:ЕФС8="http://пф.рф/ВС/ЕФС/2026-01-01"', 'xmlns:ЕФС="http://пф.рф/ВС/ЕФС/2024-01-01"', "namespace ВС/ЕФС"),
    ('xmlns:УТ8="http://пф.рф/УТ/2025-01-01"', 'xmlns:УТ2="http://пф.рф/УТ/2017-08-21"', "namespace УТ"),
    (f'xmlns="{NEW_ROOT_NS}"', f'xmlns="{OLD_2024_ROOT_NS}"', "namespace корневого документа ЕФС-1"),
    (NEW_ROOT_NS, OLD_2024_ROOT_NS, "URI корневого документа ЕФС-1"),
    (NEW_EFS_NS, OLD_2024_EFS_NS, "URI внутренних типов ВС/ЕФС"),
    ("АФ8:", "АФ5:", "префикс АФ"),
    ("ВС8:", "ВС2:", "префикс ВС"),
    ("ЕФС8:", "ЕФС:", "префикс ЕФС"),
    ("УТ8:", "УТ2:", "префикс УТ"),
)

_PREFIX = r"[A-Za-zА-Яа-яЁё_][\wА-Яа-яЁё.-]*:"
QUAL_RE = re.compile(rf"<(?P<prefix>{_PREFIX})?Квалификация(?P<attrs>[^>]*)>[\s\S]*?</(?:{_PREFIX})?Квалификация>")
SALARY_ROW_RE = re.compile(rf"<({_PREFIX})?СведОЗаработПлате\b")
ITOGO_RE = re.compile(rf"(?P<indent>[ \t]*)<(?P<prefix>{_PREFIX})?Итого(?P<attrs>[^>]*)>\s*(?P<value>[^<]*)\s*</(?:{_PREFIX})?Итого>")


def _local(tag: str) -> str:
    return tag.split("}", 1)[-1] if "}" in tag else tag.split(":", 1)[-1]


def _namespace(tag: str) -> str:
    if tag.startswith("{") and "}" in tag:
        return tag[1:].split("}", 1)[0]
    return ""


def _parse_info(xml_text: str) -> Dict[str, Any]:
    root = ET.fromstring(xml_text.encode("utf-8"))
    root_ns = _namespace(root.tag)
    tags = [_local(e.tag) for e in root.iter()]
    return {
        "root": _local(root.tag),
        "rootNamespace": root_ns,
        "hasEfs1": any(t == "ЕФС-1" for t in tags),
        "persons": sum(1 for t in tags if t == "ЗЛ"),
        "events": sum(1 for t in tags if t == "Мероприятие"),
        "stazhPeriods": sum(1 for t in tags if t == "СтажевыйПериод"),
        "szpgosBlocks": sum(1 for t in tags if t == "УЗиЗП"),
        "salaryRows": sum(1 for t in tags if t == "СведОЗаработПлате"),
        "qualificationBlocks": sum(1 for t in tags if t == "Квалификация"),
        "sections": [
            label
            for name, label in [
                ("СЗВ-ТД", "1.1 СЗВ-ТД"),
                ("СЗВ-СТАЖ", "1.2 СЗВ-СТАЖ"),
                ("СЗПГос", "1.3 СЗПГос"),
            ]
            if name in tags
        ],
    }


def _download_name(filename: str, suffix: str = TARGET["suffix"]) -> str:
    name = Path(filename or "efs1.xml").name
    stem = name[:-4] if name.lower().endswith(".xml") else name
    stem = re.sub(r"^СФР", "ПФР", stem, flags=re.IGNORECASE)
    if stem == (name[:-4] if name.lower().endswith(".xml") else name):
        stem = "ПФР_" + stem
    return stem + suffix + ".xml"


def _replace_count(text: str, old: str, new: str) -> Tuple[str, int]:
    count = text.count(old)
    if count:
        text = text.replace(old, new)
    return text, count


def _normalize_money(value: str) -> str:
    value = (value or "0").strip().replace(",", ".")
    if not value:
        return "0.00"
    if re.fullmatch(r"0+(?:\.0+)?", value):
        return "0.00"
    return value


def _detect_efs_prefix(text: str) -> str:
    """Return the prefix used for ВС/ЕФС in converted text, including ':' when found."""
    m = re.search(r'xmlns:([^=\s]+)="' + re.escape(OLD_2024_EFS_NS) + r'"', text)
    if m:
        return m.group(1) + ":"
    m = re.search(r'xmlns:([^=\s]+)="' + re.escape(NEW_EFS_NS) + r'"', text)
    if m:
        return m.group(1) + ":"
    return "ЕФС:"


def _add_missing_salary_rows(text: str) -> Tuple[str, int]:
    """Insert a technical salary row before <Итого> in <Квалификация> blocks if old XSD requires it."""
    efs_prefix = _detect_efs_prefix(text)
    inserted = 0

    def fix_qualification(match: re.Match[str]) -> str:
        nonlocal inserted
        block = match.group(0)
        if not ITOGO_RE.search(block):
            return block
        if SALARY_ROW_RE.search(block):
            return block

        total_match = ITOGO_RE.search(block)
        if not total_match:
            return block

        indent = total_match.group("indent") or ""
        total = _normalize_money(total_match.group("value") or "0")
        insertion = (
            f"{indent}<СведОЗаработПлате>\n"
            f"{indent}\t<{efs_prefix}КодВыплаты>ПВ-03</{efs_prefix}КодВыплаты>\n"
            f"{indent}\t<Сумма>{total}</Сумма>\n"
            f"{indent}</СведОЗаработПлате>\n"
        )
        inserted += 1
        return block[: total_match.start()] + insertion + block[total_match.start() :]

    text = QUAL_RE.sub(fix_qualification, text)
    return text, inserted


def convert_xml(xml_text: str, filename: str = "uploaded.xml", target: str = "2024") -> Dict[str, Any]:
    """Convert ЕФС-1 XML from the new SFR 2026 structure to the old PFR 2024 structure.

    Version 1.12 intentionally does not support conversion to 2022. Business values are
    not recalculated. The only content-like repair is adding a required technical
    <СведОЗаработПлате> row inside <Квалификация> when the old 2024 XSD rejects a block
    that contains <Итого> without any salary row.
    """
    warnings: List[str] = []
    operations: List[Dict[str, Any]] = []
    if str(target or "2024") != "2024":
        warnings.append("Конвертация в 2022 отключена. Выполнена конвертация только в старый формат 2024-01-01.")

    try:
        before = _parse_info(xml_text)
    except Exception as exc:
        return {
            "ok": False,
            "error": f"XML не разобран: {exc}",
            "filename": filename,
            "converted": "",
            "warnings": ["Конвертация не выполнена: исходный файл не является корректным XML."],
            "operations": [],
        }

    converted = xml_text
    for old, new, label in REPLACEMENTS:
        converted, count = _replace_count(converted, old, new)
        if count:
            operations.append({"type": "replace", "label": label, "from": old, "to": new, "count": count})

    fixed_itog = len(re.findall(r"<Итог>|</Итог>", converted))
    if fixed_itog:
        converted = re.sub(r"<(/?)Итог>", r"<\1Итого>", converted)
        operations.append({"type": "repair", "label": "исправление тега Итог -> Итого", "from": "Итог", "to": "Итого", "count": fixed_itog})

    converted, inserted = _add_missing_salary_rows(converted)
    if inserted:
        operations.append({
            "type": "repair",
            "label": "добавлены технические строки СведОЗаработПлате для старой XSD",
            "from": "Квалификация без СведОЗаработПлате",
            "to": "Квалификация со строкой ПВ-03",
            "count": inserted,
        })

    if not operations:
        if before.get("rootNamespace") == TARGET["root_ns"]:
            warnings.append("Файл уже похож на целевой старый формат 2024-01-01; содержимое оставлено без изменений.")
        else:
            warnings.append("В файле не найдены признаки нового формата 2026. Проверьте, что выбран нужный XML.")

    try:
        after = _parse_info(converted)
    except Exception as exc:
        return {
            "ok": False,
            "error": f"После конвертации XML не разобран: {exc}",
            "filename": filename,
            "converted": converted,
            "warnings": warnings + ["Получившийся XML не прошел технический разбор."],
            "operations": operations,
            "before": before,
        }

    if before.get("persons") != after.get("persons") or before.get("szpgosBlocks") != after.get("szpgosBlocks"):
        warnings.append("Количество ключевых блоков изменилось. Это не должно происходить; проверьте файл вручную.")
    if inserted:
        warnings.append("Добавлена техническая строка СведОЗаработПлате/ПВ-03, чтобы блок Квалификация проходил старую XSD 2024.")
    if "1.3 СЗПГос" not in after.get("sections", []):
        warnings.append("В отчете не найден подраздел 1.3 СЗПГос. Конвертер не добавляет отсутствующие разделы.")

    warnings.append("Конвертер не переводит файл в формат 2022 и не пересчитывает суммы, ФИО, СНИЛС, периоды и другие значения отчета.")
    warnings.append("Если XML уже был подписан электронной подписью, после конвертации файл нужно подписывать заново.")

    return {
        "ok": True,
        "filename": filename,
        "downloadName": _download_name(filename),
        "target": TARGET["name"],
        "converted": converted,
        "warnings": warnings,
        "operations": operations,
        "before": before,
        "after": after,
        "summary": {
            "changedOperations": len(operations),
            "changedOccurrences": sum(int(op.get("count", 0)) for op in operations),
            "checkedAt": datetime.now().isoformat(timespec="seconds"),
        },
    }
