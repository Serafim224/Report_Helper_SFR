from __future__ import annotations

import datetime as _dt
import re
import shutil
from pathlib import Path

ROOT = Path(__file__).resolve().parent

# Allow running either from repository root or directly from Report_Helper_SFR_v1.12.
if not (ROOT / "efs1_validator.py").exists():
    candidates = [p for p in ROOT.iterdir() if p.is_dir() and (p / "efs1_validator.py").exists()]
    if len(candidates) == 1:
        ROOT = candidates[0]

REQ = ["efs1_validator.py", "validation_rules.py", "server.py", "index.html"]
missing = [name for name in REQ if not (ROOT / name).exists()]
if missing:
    raise SystemExit("Patch failed: run this patch in Report_Helper_SFR_v1.12 folder. Missing: " + ", ".join(missing))

stamp = _dt.datetime.now().strftime("%Y%m%d_%H%M%S")
backup = ROOT / f"backup_before_POPD_ALL_FORMS_{stamp}"
backup.mkdir(exist_ok=True)
for name in REQ + ["official_formats.py"]:
    p = ROOT / name
    if p.exists():
        shutil.copy2(p, backup / name)

OFFICIAL_FORMATS = r'''from __future__ import annotations

import re
from typing import Dict

# Human-readable names for document formats available in the bundled ПО ПД.
# The official checker itself is still the source of truth; this registry is used
# for UI labels, metadata and rule grouping.
OFFICIAL_FORMATS_BY_NAMESPACE: Dict[str, str] = {
    "http://пф.рф/ЕФС-1/2022-09-22": "ЕФС-1 / 2022-09-22",
    "http://пф.рф/ЕФС-1/2024-01-01": "ЕФС-1 / 2024-01-01",
    "http://пф.рф/ЕФС-1/2026-01-01": "ЕФС-1 / 2026-01-01",
    "http://пф.рф/СЗВ-ТД/2020-09-26": "СЗВ-ТД / 2020-09-26",
    "http://пф.рф/СЗВ-КОРР/2020-08-10": "СЗВ-КОРР / 2020-08-10",
    "http://пф.рф/СЗВ-СТАЖ/2020-08-10": "СЗВ-СТАЖ / 2020-08-10",
    "http://пф.рф/СЗВ-ДСО/2022-07-08": "СЗВ-ДСО / 2022-07-08",
    "http://пф.рф/ВС/СЗВ-М/2017-01-01": "СЗВ-М / 2017-01-01",
    "http://пф.рф/ВС/СЗВ-ИСХ/2018-11-20": "СЗВ-ИСХ / 2018-11-20",
    "http://пф.рф/ВС/ОДВ-1/2017-12-25": "ОДВ-1 / 2017-12-25",
    "http://пф.рф/АДВ-1/2022-03-23": "АДВ-1 / 2022-03-23",
    "http://пф.рф/АДВ-2/2022-02-23": "АДВ-2 / 2022-02-23",
    "http://пф.рф/АДВ-3/2022-03-23": "АДВ-3 / 2022-03-23",
    "http://пф.рф/ЗПЭД/2020-02-11": "ЗПЭД / 2020-02-11",
    "http://пф.рф/ЗОЭД/2020-02-04": "ЗОЭД / 2020-02-04",
    "http://пф.рф/УПУП/2020-02-03": "УПУП / 2020-02-03",
    "http://пф.рф/УПРУП/2020-02-03": "УПРУП / 2020-02-03",
}

_FORM_TOKENS = [
    ("EFS-1", "ЕФС-1"),
    ("SZV-KORR", "СЗВ-КОРР"),
    ("SZV-STAZH", "СЗВ-СТАЖ"),
    ("SZV-STAZ", "СЗВ-СТАЖ"),
    ("SZV-TD", "СЗВ-ТД"),
    ("SZV-M", "СЗВ-М"),
    ("SZV-ISCH", "СЗВ-ИСХ"),
    ("SZV-ISH", "СЗВ-ИСХ"),
    ("SZV-DSO", "СЗВ-ДСО"),
    ("ODV-1", "ОДВ-1"),
    ("ADV-1", "АДВ-1"),
    ("ADV-2", "АДВ-2"),
    ("ADV-3", "АДВ-3"),
    ("DSV-1", "ДСВ-1"),
    ("DSV-3", "ДСВ-3"),
    ("SZV-K", "СЗВ-К"),
    ("ZPED", "ЗПЭД"),
    ("ZOED", "ЗОЭД"),
    ("UPUP", "УПУП"),
    ("UPRUP", "УПРУП"),
    ("ZUS", "ЗУС"),
]

_CYR_TOKENS = [
    ("ЕФС-1", "ЕФС-1"),
    ("СЗВ-КОРР", "СЗВ-КОРР"),
    ("СЗВ-СТАЖ", "СЗВ-СТАЖ"),
    ("СЗВ-ТД", "СЗВ-ТД"),
    ("СЗВ-М", "СЗВ-М"),
    ("СЗВ-ИСХ", "СЗВ-ИСХ"),
    ("СЗВ-ДСО", "СЗВ-ДСО"),
    ("ОДВ-1", "ОДВ-1"),
    ("АДВ-1", "АДВ-1"),
    ("АДВ-2", "АДВ-2"),
    ("АДВ-3", "АДВ-3"),
    ("ДСВ-1", "ДСВ-1"),
    ("ДСВ-3", "ДСВ-3"),
    ("СЗВ-К", "СЗВ-К"),
    ("ЗПЭД", "ЗПЭД"),
    ("ЗОЭД", "ЗОЭД"),
    ("УПУП", "УПУП"),
    ("УПРУП", "УПРУП"),
    ("ЗУС", "ЗУС"),
]


def _norm(text: str) -> str:
    return (text or "").upper().replace("_", "-").replace(" ", "-")


def form_from_text(text: str, default: str = "") -> str:
    raw = text or ""
    up = raw.upper()
    for token, label in _CYR_TOKENS:
        if token in up:
            return label
    n = _norm(raw)
    for token, label in _FORM_TOKENS:
        if token in n:
            return label
    return default


def version_from_text(text: str) -> str:
    m = re.search(r"(20\d{2}-\d{2}-\d{2})", text or "")
    return m.group(1) if m else ""


def format_name(ns: str, root_local: str = "") -> str:
    if ns in OFFICIAL_FORMATS_BY_NAMESPACE:
        return OFFICIAL_FORMATS_BY_NAMESPACE[ns]
    form = form_from_text((root_local or "") + " " + (ns or ""))
    ver = version_from_text(ns or root_local or "")
    if form:
        return f"{form} / {ver}" if ver else form
    return ns or root_local or "без namespace"


def section_from_text(text: str, default: str = "Общие") -> str:
    form = form_from_text(text or "")
    if form:
        if form == "ЕФС-1":
            low = (text or "").lower()
            if "szv-td" in low or "сзв-тд" in low:
                return "ЕФС-1 / 1.1 СЗВ-ТД"
            if "stazh" in low or "стаж" in low:
                return "ЕФС-1 / 1.2 СЗВ-СТАЖ"
            if "szpgos" in low or "сзпгос" in low:
                return "ЕФС-1 / 1.3 СЗПГос"
        return form
    low = (text or "").lower()
    if "strach" in low or "страх" in low:
        return "Страхователь"
    if "vszl" in low or "зл" in low or "застрах" in low:
        return "Застрахованные лица"
    if "xsd" in low or "schema" in low or "schem" in low:
        return "XSD-схемы"
    return default


def display_format_from_folder(folder_name: str) -> str:
    name = folder_name[2:] if folder_name.startswith("S_") else folder_name
    form = form_from_text(name, default=name)
    ver = version_from_text(name)
    return f"{form} / {ver}" if ver and form else form
'''

(ROOT / "official_formats.py").write_text(OFFICIAL_FORMATS, encoding="utf-8")

# --- Patch efs1_validator.py ---
efs = (ROOT / "efs1_validator.py").read_text(encoding="utf-8")
if "from official_formats import OFFICIAL_FORMATS_BY_NAMESPACE" not in efs:
    efs = efs.replace(
        "from xml.etree import ElementTree as ET\n",
        "from xml.etree import ElementTree as ET\nfrom official_formats import OFFICIAL_FORMATS_BY_NAMESPACE, format_name as _official_format_name, section_from_text as _official_section_from_text\n",
    )

old_block = '''SUPPORTED_ROOT_NS = {
    "http://пф.рф/ЕФС-1/2022-09-22": "старый формат ЕФС-1 / 2022-09-22",
    "http://пф.рф/ЕФС-1/2024-01-01": "старый формат ЕФС-1 / 2024-01-01",
    "http://пф.рф/ЕФС-1/2026-01-01": "новый формат ЕФС-1 / 2026-01-01",
}
'''
new_block = '''SUPPORTED_ROOT_NS = {
    "http://пф.рф/ЕФС-1/2022-09-22": "старый формат ЕФС-1 / 2022-09-22",
    "http://пф.рф/ЕФС-1/2024-01-01": "старый формат ЕФС-1 / 2024-01-01",
    "http://пф.рф/ЕФС-1/2026-01-01": "новый формат ЕФС-1 / 2026-01-01",
}
SUPPORTED_ROOT_NS.update(OFFICIAL_FORMATS_BY_NAMESPACE)
'''
efs = efs.replace(old_block, new_block)

efs = efs.replace("# v5: official POPD bridge for 2022/2024 formats", "# v6: universal official POPD bridge for all bundled formats")
efs = efs.replace("# Для форматов, которые есть в приложенном архиве ПО ПД, программа не пытается", "# Для форматов, которые есть в приложенном архиве ПО ПД, программа не пытается")
efs = efs.replace("# ФЛК/XSD, которые есть в архиве. Для 2026, где официальных XSD/XQuery в архиве", "# ФЛК/XSD, которые есть в архиве. Для ЕФС-1 2026, где официальных XSD/XQuery в архиве")
efs = efs.replace("# Переопределяем публичную функцию validate_xml: для 2022/2024 сначала точный\n# оригинальный модуль ПО ПД, для 2026 — адаптированный валидатор.", "# Переопределяем публичную функцию validate_xml: для всех форм, которые знает\n# bundled ПО ПД, сначала запускается официальный модуль. Для ЕФС-1 2026\n# остается адаптированный Python-валидатор.")

efs = efs.replace('''_OLD_OFFICIAL_FORMATS = {
    "http://пф.рф/ЕФС-1/2022-09-22",
    "http://пф.рф/ЕФС-1/2024-01-01",
}
''', '''_EFS_2026_FORMAT = "http://пф.рф/ЕФС-1/2026-01-01"
_EFS_OFFICIAL_FORMATS = {
    "http://пф.рф/ЕФС-1/2022-09-22",
    "http://пф.рф/ЕФС-1/2024-01-01",
}
''')

old_quick = re.search(r"def _quick_xml_info\(xml_text: str, filename: str = \"\"\) -> Dict\[str, Any\]:\n.*?\n\ndef _local_static", efs, flags=re.S)
if not old_quick:
    raise SystemExit("Patch failed: cannot find _quick_xml_info block")
new_quick = r'''def _quick_xml_info(xml_text: str, filename: str = "") -> Dict[str, Any]:
    meta: Dict[str, Any] = {
        "fileName": filename,
        "format": None,
        "formatName": None,
        "documentType": None,
        "rootElement": None,
        "sections": [],
        "insuredPersons": 0,
        "events": 0,
        "stazhPeriods": 0,
        "szpgosBlocks": 0,
        "checkerMode": "custom",
    }
    try:
        root = ET.fromstring(xml_text.encode("utf-8"))
    except Exception:
        return meta
    ns = ""
    if root.tag.startswith("{"):
        ns = root.tag[1:].split("}", 1)[0]
    root_local = _local_static(root.tag)
    meta["format"] = ns
    meta["rootElement"] = root_local
    meta["formatName"] = _official_format_name(ns, root_local)
    meta["documentType"] = str(meta["formatName"] or "").split(" / ", 1)[0]
    zls = [e for e in root.iter() if _local_static(e.tag) == "ЗЛ"]
    meta["insuredPersons"] = len(zls)
    sections = []
    seen = set()
    for text in [root_local, str(meta["formatName"] or "")]:
        section = _official_section_from_text(text, default="")
        if section and section not in seen:
            sections.append(section); seen.add(section)
    for e in root.iter():
        section = _official_section_from_text(_local_static(e.tag), default="")
        if section and section not in seen:
            sections.append(section); seen.add(section)
    # Preserve familiar EFS-1 subsection labels.
    for name, label in [("СЗВ-ТД", "ЕФС-1 / 1.1 СЗВ-ТД"), ("СЗВ-СТАЖ", "ЕФС-1 / 1.2 СЗВ-СТАЖ"), ("СЗПГос", "ЕФС-1 / 1.3 СЗПГос")]:
        if any(_local_static(e.tag) == name for e in root.iter()) and label not in seen:
            sections.append(label); seen.add(label)
    meta["sections"] = sections
    meta["events"] = sum(1 for e in root.iter() if _local_static(e.tag) == "Мероприятие")
    meta["stazhPeriods"] = sum(1 for e in root.iter() if _local_static(e.tag) == "СтажевыйПериод")
    meta["szpgosBlocks"] = sum(1 for e in root.iter() if _local_static(e.tag) == "УЗиЗП")
    return meta


def _local_static'''
efs = efs[:old_quick.start()] + new_quick + efs[old_quick.end():]

efs = efs.replace('work = _Path(_tempfile.mkdtemp(prefix="efs1_official_"))', 'work = _Path(_tempfile.mkdtemp(prefix="rh_official_popd_"))')
efs = efs.replace('result.setdefault("metadata", {})["checkerMode"] = "official_popd_2022_2024"', 'result.setdefault("metadata", {})["checkerMode"] = "official_popd_all_forms"')
efs = efs.replace('meta["checkerMode"] = "official_popd_2022_2024"', 'meta["checkerMode"] = "official_popd_all_forms"')
efs = efs.replace('severity = "error" if result_code == "30" else "warning" if result_code == "20" else "info"', 'severity = "error" if result_code in {"30", "40", "50"} else "warning" if result_code == "20" else "info"')

# Insert generic result helper before fallback function.
if "def _generic_official_failure_result" not in efs:
    efs = efs.replace('''def _fallback_with_official_error(xml_text: str, filename: str, msg: str) -> Dict[str, Any]:
    res = Validator(xml_text, filename).validate()
''', '''def _is_efs_document(xml_text: str) -> bool:
    try:
        root = ET.fromstring(xml_text.encode("utf-8"))
    except Exception:
        return True  # let the regular validator produce XML parse errors
    ns = ""
    if root.tag.startswith("{"):
        ns = root.tag[1:].split("}", 1)[0]
    root_local = _local_static(root.tag)
    return "ЕФС-1" in (ns + " " + root_local)


def _generic_official_failure_result(xml_text: str, filename: str, msg: str) -> Dict[str, Any]:
    meta = _quick_xml_info(xml_text, filename)
    meta["checkerMode"] = "official_failed_no_custom_fallback"
    issue = {
        "severity": "error",
        "code": "OFFICIAL-001",
        "section": "Служебное",
        "rule": "Оригинальный модуль ПО ПД",
        "message": msg,
        "human_message": "Не удалось выполнить встроенный оригинальный модуль ПО ПД для этого типа документа. Проверка не завершена; проверьте наличие official_checker и корректность XML.",
        "path": "",
        "obj": "",
        "value": "",
        "expected": "",
        "source": "official_checker",
    }
    return {
        "summary": {
            "verdict": "Не принят",
            "errors": 1,
            "warnings": 0,
            "info": 0,
            "total": 1,
            "checkedAt": datetime.now().isoformat(timespec="seconds"),
        },
        "metadata": meta,
        "issues": [issue],
    }


def _fallback_with_official_error(xml_text: str, filename: str, msg: str) -> Dict[str, Any]:
    if not _is_efs_document(xml_text):
        return _generic_official_failure_result(xml_text, filename, msg)
    res = Validator(xml_text, filename).validate()
''')

old_section = re.search(r"def _section_from_block\(block: str, code: str\) -> str:\n.*?\n\ndef _official_human_message", efs, flags=re.S)
if not old_section:
    raise SystemExit("Patch failed: cannot find _section_from_block")
new_section = r'''def _section_from_block(block: str, code: str) -> str:
    text = (block + " " + code)
    section = _official_section_from_text(text, default="")
    if section:
        return section
    low = text.lower()
    if "зл" in low or "застрах" in low:
        return "Застрахованные лица"
    return "Общие"


def _official_human_message'''
efs = efs[:old_section.start()] + new_section + efs[old_section.end():]

old_validate = re.search(r"def validate_xml\(xml_text: str, filename: str = \"\"\) -> Dict\[str, Any\]:  # type: ignore\[override\]\n.*?\n    return res\n", efs, flags=re.S)
if not old_validate:
    raise SystemExit("Patch failed: cannot find final validate_xml")
new_validate = r'''def validate_xml(xml_text: str, filename: str = "") -> Dict[str, Any]:  # type: ignore[override]
    ns = _detect_root_ns(xml_text)
    # ЕФС-1 2026 пока отсутствует в bundled ПО ПД, поэтому оставляем наш
    # адаптированный валидатор. Все остальные XML сначала отправляем в
    # официальный модуль, который сам выбирает нужные XSD/XQuery.
    if ns != _EFS_2026_FORMAT and _official_available():
        official = _run_official_checker(xml_text, filename)
        if official is not None:
            # RH_PATCH_CUSTOM_OVERLAY_START
            # Дополнительные RH-правила по ЕФС-1 1.3 накладываем только на ЕФС-1,
            # чтобы не портить протоколы СЗВ-КОРР/СЗВ-М/АДВ и других форм.
            if ns in _EFS_OFFICIAL_FORMATS:
                try:
                    custom = Validator(xml_text, filename).validate()
                    extra = [i for i in custom.get("issues", []) if i.get("code") in {"SG-024", "SG-025"}]
                    if extra:
                        official.setdefault("issues", []).extend(extra)
                        errors = sum(1 for i in official["issues"] if i.get("severity") == "error")
                        warnings = sum(1 for i in official["issues"] if i.get("severity") == "warning")
                        info = sum(1 for i in official["issues"] if i.get("severity") == "info")
                        official.setdefault("summary", {})["errors"] = errors
                        official.setdefault("summary", {})["warnings"] = warnings
                        official.setdefault("summary", {})["info"] = info
                        official.setdefault("summary", {})["total"] = len(official["issues"])
                        official.setdefault("summary", {})["verdict"] = "Принят" if errors == 0 else "Не принят"
                        official.setdefault("metadata", {})["customOverlay"] = "SG-024/SG-025"
                except Exception as exc:
                    official.setdefault("metadata", {})["customOverlayError"] = str(exc)
            # RH_PATCH_CUSTOM_OVERLAY_END
            return official
    if ns and ns != _EFS_2026_FORMAT and not _is_efs_document(xml_text):
        return _generic_official_failure_result(xml_text, filename, "Встроенный официальный модуль ПО ПД недоступен; для данного типа документа нет резервного Python-валидатора.")
    res = Validator(xml_text, filename).validate()
    res.setdefault("metadata", {})["checkerMode"] = "custom_efs1_2026_or_no_official"
    return res
'''
efs = efs[:old_validate.start()] + new_validate + efs[old_validate.end():]

(ROOT / "efs1_validator.py").write_text(efs, encoding="utf-8")

# --- Patch validation_rules.py ---
vr = (ROOT / "validation_rules.py").read_text(encoding="utf-8")
if "from official_formats import display_format_from_folder" not in vr:
    vr = vr.replace("from typing import Any, Dict, List, Optional\n", "from typing import Any, Dict, List, Optional\nfrom official_formats import display_format_from_folder, section_from_text as _official_section_from_text, version_from_text\n")
old_official = re.search(r"def _official_rules\(base_dir: Path\) -> List\[Dict\[str, Any\]\]:\n.*?\n    return rules\n", vr, flags=re.S)
if not old_official:
    raise SystemExit("Patch failed: cannot find _official_rules")
new_official = r'''def _official_rules(base_dir: Path) -> List[Dict[str, Any]]:
    rules: List[Dict[str, Any]] = []
    xq_root = base_dir / "official_checker" / "data" / "basex-ucp" / "src" / "AF" / "XQuery"
    if xq_root.exists():
        for folder in sorted(xq_root.glob("S_*")):
            if not folder.is_dir():
                continue
            fmt = display_format_from_folder(folder.name)
            for file in sorted(folder.glob("*.xquery")):
                stem = file.stem
                section = _official_section_from_text(folder.name + " " + stem)
                rel = file.relative_to(base_dir).as_posix()
                rules.append({
                    "mode": "Официальный модуль ПО ПД",
                    "format": fmt,
                    "section": section,
                    "severity": "по протоколу ПО ПД",
                    "code": stem,
                    "rule": f"XQuery/ФЛК модуль {file.name}",
                    "description": "Выполняется оригинальным проверочным модулем из комплекта ПО ПД. Результат берется из XML-протокола модуля.",
                    "source": rel,
                })
    schemy_root = base_dir / "official_checker" / "data" / "basex-ucp" / "src" / "AF" / "Schemy"
    if schemy_root.exists():
        seen = set()
        for file in sorted(schemy_root.rglob("*.xsd")):
            rel = file.relative_to(base_dir).as_posix()
            key = rel.lower()
            if key in seen:
                continue
            seen.add(key)
            fmt = _official_section_from_text(file.stem, default="XSD")
            ver = version_from_text(file.stem)
            if ver and fmt != "XSD":
                fmt = f"{fmt} / {ver}"
            rules.append({
                "mode": "Официальный модуль ПО ПД",
                "format": fmt,
                "section": "XSD-схемы",
                "severity": "error",
                "code": file.stem,
                "rule": f"Проверка структуры XML по схеме {file.name}",
                "description": "Контроль обязательных элементов, типов данных, допустимой структуры и справочных ограничений, заданных XSD.",
                "source": rel,
            })
    return rules
'''
vr = vr[:old_official.start()] + new_official + vr[old_official.end():]
vr = vr.replace('"note": "Официальные проверки берутся из XSD/XQuery official_checker. Адаптированные проверки берутся из efs1_validator.py; если источник недоступен, используется встроенный снимок правил.",', '"note": "Официальные проверки всех доступных форм берутся из XSD/XQuery official_checker. Адаптированные проверки Report Helper используются для ЕФС-1 2026/fallback.",')
(ROOT / "validation_rules.py").write_text(vr, encoding="utf-8")

# --- Patch index.html visible labels ---
idx = (ROOT / "index.html").read_text(encoding="utf-8")
repls = {
    '<span class="nav-label">ЕФС-1</span>': '<span class="nav-label">СФР / ПО ПД</span>',
    "RH · проверка отчетов СФР": "RH · проверки СФР ПО ПД",
    "Выберите один или несколько XML-файлов ЕФС-1": "Выберите один или несколько XML-файлов СФР / ПО ПД",
    "Форматы: ЕФС-1 2024-01-01 и 2026-01-01": "Форматы: ЕФС-1, СЗВ-КОРР, СЗВ-М, СЗВ-СТАЖ, СЗВ-ТД, АДВ, ОДВ и другие из ПО ПД",
    "Проверка отчетности','Загрузка XML, проверка ошибок, протокол и Excel по сотрудникам": "Проверка отчетности','Загрузка XML любых поддерживаемых форм СФР ПО ПД, протокол и Excel",
    "Конвертер','Перевод структуры XML в старый формат 2024 без перехода в 2022": "Конвертер ЕФС-1','Перевод структуры ЕФС-1 в формат 2024 без перехода в 2022",
    "Перекидка оклада','ЕФС-1 1.3: расчет РазмерФЧ по формуле ОВ-04": "Перекидка оклада ЕФС-1','ЕФС-1 1.3: расчет РазмерФЧ по формуле ОВ-04",
    "Все пункты и источники проверок отчета": "Все пункты и источники проверок СФР ПО ПД",
    "Все пункты, по которым программа проверяет отчет": "Все пункты, по которым программа проверяет документы через ПО ПД и адаптированные правила RH",
    "Python-валидатор 2026/fallback": "Python-валидатор ЕФС-1 2026/fallback",
    "группы проверок": "формы и группы проверок",
}
for a, b in repls.items():
    idx = idx.replace(a, b)
(ROOT / "index.html").write_text(idx, encoding="utf-8")

# --- Patch server console label ---
srv = (ROOT / "server.py").read_text(encoding="utf-8")
srv = srv.replace("Локальная проверка отчетности СФР/ЕФС-1", "Локальная проверка отчетности СФР / ПО ПД")
(ROOT / "server.py").write_text(srv, encoding="utf-8")

print("DONE. Backup:", backup.name)
print("Patched folder:", ROOT)
