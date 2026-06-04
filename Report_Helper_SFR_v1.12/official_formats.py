from __future__ import annotations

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
