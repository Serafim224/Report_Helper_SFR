from __future__ import annotations

import csv
import io
import json
import re
import zipfile
from html import escape as _xml_escape
from dataclasses import dataclass, asdict
from datetime import date, datetime
from decimal import Decimal, InvalidOperation, ROUND_HALF_UP
from typing import Any, Dict, Iterable, List, Optional, Tuple
from xml.etree import ElementTree as ET
from official_formats import OFFICIAL_FORMATS_BY_NAMESPACE, format_name as _official_format_name, section_from_text as _official_section_from_text

EXPECTED_ROOT_NS = "http://пф.рф/ЕФС-1/2026-01-01"
EXPECTED_EFS_NS = "http://пф.рф/ВС/ЕФС/2026-01-01"
SUPPORTED_ROOT_NS = {
    "http://пф.рф/ЕФС-1/2022-09-22": "старый формат ЕФС-1 / 2022-09-22",
    "http://пф.рф/ЕФС-1/2024-01-01": "старый формат ЕФС-1 / 2024-01-01",
    "http://пф.рф/ЕФС-1/2026-01-01": "новый формат ЕФС-1 / 2026-01-01",
}
SUPPORTED_ROOT_NS.update(OFFICIAL_FORMATS_BY_NAMESPACE)

GPH_CODES = {"ДГПХ", "ДАВТ", "ДОИП", "ИЗЛД", "ЛДПИ", "ДГПХФЛНС", "ДАВТФЛНС"}
ZL_STATUSES = {"ГРФ", "ПЖИГ", "ВЖИГ", "ВПЖИ", "ВКС", "БЕЗР", "МДИГ"}
STAZH_DOP_NO_TU = {"ДЕТИПРЛ", "НЕОПЛ", "ОБЩЕСТ", "СДКРОВ", "ОТСТРАН", "ПРОСТОЙ", "УЧОТПУСК", "ДЛДЕТИ", "ЧАЭС", "ДОПВЫХ"}
STAZH_OVERLAP_EXCEPTIONS = {"ДОГОВОР", "НЕОПЛДОГ", "НЕОПЛАВТ"}
TU_NEEDS_COEF = {"РКС", "МКС", "РКСР", "МКСР", "МКС-РКСР", "ОКУ"}

SZPGOS_ALLOWED_OKVED = {
    "85", "85.1", "85.11", "85.12", "85.13", "85.14", "85.2", "85.21", "85.22", "85.22.1",
    "85.22.2", "85.22.3", "85.23", "85.3", "85.30", "85.4", "85.41", "85.41.1", "85.41.2",
    "85.41.9", "85.41.91", "85.42", "85.42.1", "85.42.2", "85.42.9", "93.11", "93.12",
    "93.19", "72", "72.1", "72.11", "72.19", "72.19.1", "72.19.11", "72.19.12", "72.19.3",
    "72.19.4", "72.19.9", "72.2", "72.20", "72.20.1", "72.20.11", "72.20.19", "72.20.2",
    "91.04", "86.1", "86.10", "86.2", "86.21", "86.22.1", "86.22.9", "86.22", "86.23",
    "86.90.1", "86.90.2", "86.90.4", "86.90.9", "87.10", "87.20", "87.3", "87.30", "87.9",
    "87.90", "88.1", "88.10", "88.99", "59.11", "59.11.1", "59.11.9", "59.13", "59.14",
    "60", "60.1", "60.10", "60.2", "60.20", "90", "90.0", "90.01", "90.02", "90.03", "90.03.1",
    "90.03.2", "90.03.9", "90.04", "90.04.1", "90.04.2", "90.04.3", "91.01", "91.02", "91.03",
    "91.04.1", "93.21", "93.29.2", "93.29.9"
}

PAYMENT_LIMITS: Dict[str, Decimal] = {}
for _code in ["ОВ-01", "ОВ-02", "ОВ-03", "ОВ-04", "КВ-23", "СЗ-03", "ПВ-01"]:
    PAYMENT_LIMITS[_code] = Decimal("1000000.00")
for _code in [
    "КВ-01", "КВ-02", "КВ-03", "КВ-04", "КВ-09", "КВ-10", "КВ-11", "КВ-12", "КВ-13", "КВ-14",
    "КВ-15", "КВ-16", "КВ-17", "КВ-18", "КВ-19", "КВ-20", "КВ-21", "КВ-22", "СВ-01", "СВ-02",
    "СВ-03", "СВ-04", "СВ-05", "СВ-06", "СВ-07", "СВ-08", "СВ-09", "СВ-10", "СВ-11", "СВ-12",
    "СВ-13", "СВ-14", "СВ-15"
]:
    PAYMENT_LIMITS[_code] = Decimal("200000.00")
for _code in ["КВ-05", "КВ-06", "КВ-07", "КВ-08"]:
    PAYMENT_LIMITS[_code] = Decimal("500000.00")
for _code in ["СВ-16", "СВ-17", "СВ-18", "СЗ-01", "РВ-01", "РВ-02", "РВ-03", "РВ-04", "РВ-05", "ПВ-02", "ПВ-03"]:
    PAYMENT_LIMITS[_code] = Decimal("10000000.00")
for _code in ["СЗ-02", "СЗ-04"]:
    PAYMENT_LIMITS[_code] = Decimal("2000000.00")
PAYMENT_LIMITS["ИВ-01"] = Decimal("100000.00")

SPECIAL_HOURS_LIMITS = {
    "СРПР": Decimal("44"),
    "СРДР": Decimal("22"),
    "ВПДН": Decimal("120"),
    "ВПДС": Decimal("120"),
    "КЧНВ": Decimal("150"),
    "КЧДД": Decimal("255"),
    "КЧДЧ": Decimal("496"),
}

@dataclass
class ValidationIssue:
    severity: str
    code: str
    section: str
    rule: str
    message: str
    human_message: str = ""
    path: str = ""
    obj: str = ""
    value: str = ""
    expected: str = ""
    source: str = ""

class Validator:
    def __init__(self, xml_text: str, filename: str = "") -> None:
        self.xml_text = xml_text
        self.filename = filename
        self.issues: List[ValidationIssue] = []
        self.parent: Dict[ET.Element, ET.Element] = {}
        self.root: Optional[ET.Element] = None
        self.main: Optional[ET.Element] = None
        self.fill_date: Optional[date] = None
        self.today = date.today()
        self.metadata: Dict[str, Any] = {
            "fileName": filename,
            "format": None,
            "formatName": None,
            "sections": [],
            "insuredPersons": 0,
            "events": 0,
            "stazhPeriods": 0,
            "szpgosBlocks": 0,
        }

    def add(self, severity: str, code: str, section: str, rule: str, message: str,
            element: Optional[ET.Element] = None, obj: str = "", value: Any = "",
            expected: str = "", source: str = "") -> None:
        self.issues.append(ValidationIssue(
            severity=severity,
            code=code,
            section=section,
            rule=rule,
            message=message,
            human_message=self.human_message(code, section, rule, message, obj, value, expected),
            path=self.path(element) if element is not None else "",
            obj=obj,
            value="" if value is None else str(value),
            expected=expected,
            source=source,
        ))


    def human_message(self, code: str, section: str, rule: str, message: str,
                      obj: str = "", value: Any = "", expected: str = "") -> str:
        """Возвращает понятный текст для пользователя сайта.

        В исходных ФЛК сообщения часто технические: "КодВФпоОКЗ должен быть заполнен".
        Здесь приводим их к формату "что не так + у кого + что исправить".
        """
        person = self.person_name_from_label(obj)
        who = f" у {person}" if person else ""
        rule_name = normalize_rule_name(rule)
        value_s = "" if value is None else str(value)
        expected_s = "" if expected is None else str(expected)

        if code == "TD-103":
            return f"Не заполнен код ОКЗ{who}. Заполните поле «КодВФпоОКЗ» в мероприятии СЗВ-ТД."
        if code == "INS-007":
            tail = f" Было: «{value_s}», должно быть: «{expected_s}»." if value_s or expected_s else ""
            return f"В коде ОКВЭД страхователя есть лишний пробел.{tail}"
        if code == "INS-009":
            return "Некорректно заполнен телефон страхователя: оставьте только допустимые символы и 5–20 цифр."
        if code in {"ZL-002", "ZL-015", "ZL-016", "ZL-017"}:
            return f"Некорректно заполнен СНИЛС{who}: {message.lower()}."
        if code in {"INN-001", "INN-002", "INN-003", "INS-004"}:
            return f"Некорректно заполнен ИНН{who}: {message.lower()}."
        if code.startswith("XML-"):
            return f"Файл не является корректным XML: {message}."
        if code in {"ВС.ЕФС-СЗПГос.1.13", "SG-013"}:
            if "OID" in expected_s or expected_s:
                return f"Не заполнен код СоУЗ{who}. Для медицинской организации с OID нельзя указывать СоУЗ 0/0; заполните код и значение по справочнику."
            return f"Неверно заполнен СоУЗ{who}. Для организации без OID в СоУЗ должны стоять Код=0 и Значение=0."
        if code == "ПОПД.ФАЙЛ.1":
            return "Имя файла не соответствует маске СФР/ПФР. Переименуйте файл без приписок вроде “(1)” и лишних слов: СФР_регномер_ЕФС-1_дата_GUID.xml."

        msg_l = message.lower()
        if "обязател" in msg_l or "должен быть заполнен" in msg_l or "не заполнено" in msg_l:
            return f"Не заполнено поле/блок «{rule_name}»{who}. {message}."
        if "должен отсутствовать" in msg_l or "должны отсутствовать" in msg_l:
            return f"Лишний элемент в блоке «{rule_name}»{who}: по этому правилу он должен отсутствовать. {message}."
        if "не может быть позже" in msg_l or "не может быть раньше" in msg_l or "не должна быть позже" in msg_l:
            extra = f" Значение: «{value_s}»." if value_s else ""
            return f"Неверная дата в поле/блоке «{rule_name}»{who}. {message}.{extra}"
        if "пересека" in msg_l:
            extra = f" Пересечение: {value_s}." if value_s else ""
            return f"Пересекаются периоды{who}. {message}.{extra}"
        if "повторяется" in msg_l or "дубликат" in msg_l:
            return f"Найден дубль{who}: {message}."
        if "не соответствует" in msg_l:
            extra = f" Значение: «{value_s}»." if value_s else ""
            exp = f" Ожидается: «{expected_s}»." if expected_s else ""
            return f"Значение поля «{rule_name}» не соответствует правилу{who}.{extra}{exp}"
        if "превышает" in msg_l:
            extra = f" Значение: «{value_s}»." if value_s else ""
            exp = f" Максимум: «{expected_s}»." if expected_s else ""
            return f"Превышен допустимый максимум в поле «{rule_name}»{who}.{extra}{exp}"
        if "меньше 0" in msg_l:
            return f"В поле «{rule_name}» указано отрицательное значение{who}. Значение должно быть не меньше 0."
        if "формат" in msg_l:
            extra = f" Значение: «{value_s}»." if value_s else ""
            exp = f" Формат: «{expected_s}»." if expected_s else ""
            return f"Неверный формат поля «{rule_name}»{who}.{extra}{exp}"

        tail = f" у {person}" if person and person not in message else ""
        return f"{message}{tail}."

    @staticmethod
    def person_name_from_label(label: str) -> str:
        if not label:
            return ""
        parts = [p.strip() for p in str(label).split(",") if p.strip()]
        if len(parts) >= 2:
            return parts[-1]
        return parts[0] if parts else ""

    def validate(self) -> Dict[str, Any]:
        try:
            parser = ET.XMLParser(encoding="utf-8")
            self.root = ET.fromstring(self.xml_text.encode("utf-8"), parser=parser)
        except ET.ParseError as exc:
            self.add("error", "XML-001", "XML", "Файл должен быть корректным XML", f"XML не разобран: {exc}")
            return self.result()
        except Exception as exc:
            self.add("error", "XML-002", "XML", "Файл должен быть корректным XML", f"XML не разобран: {exc}")
            return self.result()

        self.parent = {child: parent for parent in self.root.iter() for child in list(parent)}
        self.validate_common()
        if self.main is None:
            return self.result()

        self.validate_insurer()
        self.validate_persons()
        self.validate_sections()
        return self.result()

    def result(self) -> Dict[str, Any]:
        counts = {"error": 0, "warning": 0, "info": 0}
        for issue in self.issues:
            counts[issue.severity] = counts.get(issue.severity, 0) + 1
        verdict = "Принят" if counts["error"] == 0 else "Не принят"
        return {
            "summary": {
                "verdict": verdict,
                "errors": counts["error"],
                "warnings": counts["warning"],
                "info": counts["info"],
                "total": len(self.issues),
                "checkedAt": datetime.now().isoformat(timespec="seconds"),
            },
            "metadata": self.metadata,
            "issues": [asdict(i) for i in self.issues],
        }

    def validate_common(self) -> None:
        assert self.root is not None
        if self.local(self.root) not in {"ЭДСФР", "ЭДПФР"}:
            self.add("error", "GEN-001", "Общие", "Корневой элемент", "Корневой элемент должен быть ЭДСФР или ЭДПФР", self.root, value=self.local(self.root), expected="ЭДСФР/ЭДПФР")
        ns = self.ns(self.root)
        self.metadata["format"] = ns
        self.metadata["formatName"] = SUPPORTED_ROOT_NS.get(ns, "неизвестный формат")
        if ns not in SUPPORTED_ROOT_NS:
            sev = "warning" if "ЕФС-1" in ns else "error"
            self.add(sev, "GEN-002", "Общие", "Версия формата", "Формат ЕФС-1 не входит в поддерживаемые 2022/2024/2026", self.root, value=ns, expected=", ".join(SUPPORTED_ROOT_NS))

        self.validate_filename_mask()
        self.main = self.child(self.root, "ЕФС-1")
        if self.main is None:
            self.add("error", "GEN-003", "Общие", "Структура документа", "Внутри ЭДСФР должен быть блок ЕФС-1", self.root)
            return

        for name in ["Страхователь", "СЗВ", "Руководитель", "ДатаЗаполнения", "СлужебнаяИнформация"]:
            parent = self.root if name == "СлужебнаяИнформация" else self.main
            if self.child(parent, name) is None:
                self.add("error", "GEN-004", "Общие", "Обязательные блоки", f"Отсутствует обязательный блок/элемент {name}", parent, expected=name)

        df_el = self.child(self.main, "ДатаЗаполнения")
        if df_el is not None:
            self.fill_date = self.parse_date(self.text(df_el), df_el, "GEN-005", "Дата заполнения должна быть в формате ГГГГ-ММ-ДД")
            if self.fill_date and self.fill_date > self.today:
                self.add("warning", "GEN-006", "Общие", "Дата заполнения", "Дата заполнения позже текущей даты", df_el, value=self.text(df_el), expected=f"не позже {self.today.isoformat()}")

        service = self.child(self.root, "СлужебнаяИнформация")
        if service is not None:
            guid = self.find_first(service, "GUID")
            if guid is not None and self.has_text(guid) and not is_uuid(self.text(guid)):
                self.add("warning", "GEN-007", "Общие", "GUID служебной информации", "GUID должен иметь формат UUID", guid, value=self.text(guid), expected="xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx")


    def validate_filename_mask(self) -> None:
        """Предупреждение как в ПО ПД: имя файла должно соответствовать маске.

        Маска в протоколе ПО ПД формулируется как:
        ПФР|СФР_[рег.номер]_[код документа]_[дата формирования файла]_[GUID].xml.
        На практике встречается дополнительный территориальный код после регномера,
        поэтому он разрешен. Приписки Windows вроде "(1)" не разрешены.
        """
        name = (self.filename or "").split("/")[-1].split("\\")[-1]
        if not name:
            return
        # Явно ловим распространенный случай: файл был скачан повторно и получил приписку (1).
        if re.search(r"\(\d+\)(?=\.xml$)", name, re.I):
            self.add("warning", "ПОПД.ФАЙЛ.1", "Файл", "Имя файла", "Имя проверяемого файла не соответствует маске: ПФР|СФР_[рег.номер]_[код документа]_[дата формирования файла]_[GUID].xml", value=name, expected="без приписок (1), (2) перед .xml")
            return
        pattern = re.compile(
            r"^(ПФР|СФР)_[0-9_-]+(?:_[0-9]{6})?_(ЕФС-1|ЕФС_1)_\d{8}_[0-9a-fA-F]{8}[-_][0-9a-fA-F]{4}[-_][0-9a-fA-F]{4}[-_][0-9a-fA-F]{4}[-_][0-9a-fA-F]{12}\.xml$",
            re.I,
        )
        if not pattern.match(name):
            self.add("warning", "ПОПД.ФАЙЛ.1", "Файл", "Имя файла", "Имя проверяемого файла не соответствует маске: ПФР|СФР_[рег.номер]_[код документа]_[дата формирования файла]_[GUID].xml", value=name, expected="СФР_регномер_ЕФС-1_ГГГГММДД_GUID.xml")

    def validate_insurer(self) -> None:
        insurer = self.child(self.main, "Страхователь") if self.main is not None else None
        if insurer is None:
            return
        reg = self.find_first(insurer, "РегНомер")
        if reg is None or not self.has_text(reg):
            self.add("error", "INS-001", "Страхователь", "Регистрационный номер", "Регистрационный номер страхователя обязателен", insurer)
        elif not re.fullmatch(r"(?:\d{3}-\d{3}-\d{6}|\d{10,12})", self.text(reg)):
            self.add("warning", "INS-002", "Страхователь", "Регистрационный номер", "Необычный формат регистрационного номера", reg, value=self.text(reg), expected="000-000-000000 или 10-12 цифр")

        name = self.find_first(insurer, "Наименование")
        if name is None or not self.has_text(name):
            self.add("error", "INS-003", "Страхователь", "Наименование", "Наименование страхователя обязательно", insurer)

        inn_el = self.find_first(insurer, "ИНН")
        inn = self.text(inn_el) if inn_el is not None else ""
        if not inn:
            self.add("error", "INS-004", "Страхователь", "ИНН", "ИНН страхователя обязателен", insurer)
        else:
            self.validate_inn(inn_el, section="Страхователь", org=True)

        kpp_el = self.find_first(insurer, "КПП")
        if inn and len(only_digits(inn)) == 10 and (kpp_el is None or not self.has_text(kpp_el)):
            self.add("warning", "INS-005", "Страхователь", "КПП", "Для организации обычно указывается КПП", insurer)
        if kpp_el is not None and self.has_text(kpp_el) and not re.fullmatch(r"\d{9}", self.text(kpp_el)):
            self.add("error", "INS-006", "Страхователь", "КПП", "КПП должен состоять из 9 цифр", kpp_el, value=self.text(kpp_el), expected="9 цифр")

        ogrn_el = self.find_first(insurer, "ОГРН")
        if ogrn_el is None:
            ogrn_el = self.find_first(insurer, "ОГРНИП")
        if ogrn_el is not None and self.has_text(ogrn_el):
            self.validate_ogrn(ogrn_el)

        okved_el = self.find_first(insurer, "КодПоОКВЭД")
        if okved_el is not None and okved_el.text is not None:
            raw = okved_el.text
            clean = raw.strip()
            if raw != clean:
                self.add("error", "INS-007", "Страхователь", "Код по ОКВЭД", "Код по ОКВЭД не должен содержать начальные/конечные пробелы", okved_el, value=raw, expected=clean)
            if clean and not re.fullmatch(r"\d{2}(?:\.\d{1,2}){0,2}", clean):
                self.add("warning", "INS-008", "Страхователь", "Код по ОКВЭД", "Необычный формат кода ОКВЭД", okved_el, value=clean, expected="например 85.14")

        phone = self.find_first(insurer, "Телефон")
        if phone is not None and self.has_text(phone):
            digits = only_digits(self.text(phone))
            if not re.fullmatch(r"[+0-9()\-\s]+", self.text(phone)) or len(digits) < 5 or len(digits) > 20:
                self.add("warning", "INS-009", "Страхователь", "Телефон", "Телефон должен содержать допустимые символы и 5-20 цифр", phone, value=self.text(phone), expected="5-20 цифр")

        email = self.find_first(insurer, "АдресЭлПочты")
        if email is not None and self.has_text(email) and not re.fullmatch(r"[^@\s]+@[^@\s]+\.[^@\s]+", self.text(email)):
            self.add("warning", "INS-010", "Страхователь", "Адрес электронной почты", "Некорректный формат email", email, value=self.text(email))

    def validate_persons(self) -> None:
        szv = self.child(self.main, "СЗВ") if self.main is not None else None
        zls = self.children(szv, "ЗЛ") if szv is not None else []
        self.metadata["insuredPersons"] = len(zls)
        if not zls:
            self.add("error", "ZL-001", "Застрахованные лица", "Наличие ЗЛ", "В блоке СЗВ должен быть хотя бы один блок ЗЛ", szv or self.main)
            return

        snils_seen: Dict[str, ET.Element] = {}
        for zl in zls:
            fio = self.find_first(zl, "ФИО")
            snils_el = self.find_first(zl, "СНИЛС")
            snils = self.text(snils_el) if snils_el is not None else ""
            obj = self.person_label(zl)
            if snils_el is None or not self.has_text(snils_el):
                self.add("error", "ZL-002", "Застрахованные лица", "СНИЛС", "СНИЛС обязателен", zl, obj=obj)
            else:
                self.validate_snils(snils_el, obj=obj)
                norm = only_digits(snils)
                if norm in snils_seen:
                    self.add("warning", "ZL-003", "Застрахованные лица", "Уникальность СНИЛС", "СНИЛС повторяется в документе", snils_el, obj=obj, value=snils)
                snils_seen[norm] = snils_el

            if fio is None:
                self.add("error", "ZL-004", "Застрахованные лица", "ФИО", "Блок ФИО обязателен", zl, obj=obj)
            else:
                for part in ["Фамилия", "Имя"]:
                    el = self.find_first(fio, part)
                    if el is None or not self.has_text(el):
                        self.add("error", "ZL-005", "Застрахованные лица", "ФИО", f"Поле {part} обязательно", fio, obj=obj)
                    elif not re.fullmatch(r"[А-Яа-яЁёA-Za-z\- ']+", self.text(el)):
                        self.add("warning", "ZL-006", "Застрахованные лица", "ФИО", f"Поле {part} содержит необычные символы", el, obj=obj, value=self.text(el))

            birth_el = self.find_first(zl, "ДатаРождения")
            birth = None
            if birth_el is not None and self.has_text(birth_el):
                birth = self.parse_date(self.text(birth_el), birth_el, "ZL-007", "Дата рождения должна быть в формате ГГГГ-ММ-ДД")
                if birth and self.fill_date and birth > self.fill_date:
                    self.add("error", "ZL-008", "Застрахованные лица", "Дата рождения", "Дата рождения не может быть позже даты заполнения", birth_el, obj=obj, value=self.text(birth_el), expected=self.fill_date.isoformat())
            else:
                self.add("warning", "ZL-009", "Застрахованные лица", "Дата рождения", "Дата рождения не указана", zl, obj=obj)

            inn_el = self.child(zl, "ИНН")
            if inn_el is None:
                inn_el = self.find_first(zl, "ИНН")
            if inn_el is not None and self.has_text(inn_el):
                self.validate_inn(inn_el, section="Застрахованные лица", org=False, obj=obj)

            status = self.child(zl, "СтатусЗЛ")
            if status is None or not self.has_text(status):
                self.add("error", "ZL-010", "Застрахованные лица", "Статус ЗЛ", "Статус ЗЛ обязателен", zl, obj=obj)
            elif self.text(status) not in ZL_STATUSES:
                self.add("warning", "ZL-011", "Застрахованные лица", "Статус ЗЛ", "Неизвестный статус ЗЛ", status, obj=obj, value=self.text(status), expected=", ".join(sorted(ZL_STATUSES)))

            citizenship = self.child(zl, "Гражданство")
            # В ПО ПД для приложенного эталонного файла правило "ГРФ => 643" не срабатывает
            # как предупреждение, поэтому не добавляем его в основной протокол.
            if citizenship is not None and self.has_text(citizenship) and not re.fullmatch(r"\d{3}", self.text(citizenship)):
                self.add("error", "ZL-013", "Застрахованные лица", "Гражданство", "Код гражданства должен состоять из 3 цифр", citizenship, obj=obj, value=self.text(citizenship), expected="999")

            sections = [name for name in ["СЗВ-ТД", "СЗВ-СТАЖ", "СЗПГос"] if self.child(zl, name) is not None]
            if not sections:
                self.add("error", "ZL-013", "Застрахованные лица", "Подразделы ЗЛ", "У ЗЛ должен быть хотя бы один подраздел 1.1, 1.2 или 1.3", zl, obj=obj)
            elif len(sections) > 1:
                self.add("warning", "ZL-014", "Застрахованные лица", "Подразделы ЗЛ", "У одного ЗЛ найдено несколько подразделов; проверьте допустимость для вашего сценария", zl, obj=obj, value=", ".join(sections))

    def validate_sections(self) -> None:
        assert self.main is not None
        if self.descendants(self.main, "СЗВ-ТД"):
            self.metadata["sections"].append("1.1 СЗВ-ТД")
            self.validate_szv_td()
        if self.descendants(self.main, "СЗВ-СТАЖ"):
            self.metadata["sections"].append("1.2 СЗВ-СТАЖ")
            self.validate_szv_stazh()
        if self.descendants(self.main, "СЗПГос"):
            self.metadata["sections"].append("1.3 СЗПГос")
            self.validate_szpgos()

    def validate_szv_td(self) -> None:
        events = self.descendants(self.main, "Мероприятие") if self.main is not None else []
        self.metadata["events"] = len(events)
        uuid_seen: Dict[str, ET.Element] = {}
        insurer_regs = {self.text(e) for e in self.descendants(self.main, "РегНомер") if self.has_text(e)}

        for td in self.descendants(self.main, "СЗВ-ТД"):
            zl = self.ancestor(td, "ЗЛ")
            obj = self.person_label(zl)
            if self.child(td, "Заявления") is None and self.child(td, "ТД") is None:
                self.add("error", "TD-012", "1.1 СЗВ-ТД", "Заявления или трудовая деятельность", "СЗВ-ТД должен содержать хотя бы один из блоков Заявления или ТД", td, obj=obj, source="P_EFS-SZV-TD.xquery ID 12")

        for ev in events:
            zl = self.ancestor(ev, "ЗЛ")
            obj = self.person_label(zl)
            uuid_el = self.find_first(ev, "UUID")
            uuid = self.text(uuid_el) if uuid_el is not None else ""
            if not uuid:
                self.add("error", "TD-001", "1.1 СЗВ-ТД", "UUID мероприятия", "UUID мероприятия обязателен", ev, obj=obj)
            elif not is_uuid(uuid):
                self.add("error", "TD-002", "1.1 СЗВ-ТД", "UUID мероприятия", "UUID должен иметь формат UUID", uuid_el, obj=obj, value=uuid)
            else:
                if uuid.lower() in uuid_seen:
                    self.add("error", "TD-010", "1.1 СЗВ-ТД", "Уникальность UUID", "UUID мероприятия не должен повторяться в документе", uuid_el, obj=obj, value=uuid, source="P_EFS-SZV-TD.xquery ID 10")
                uuid_seen[uuid.lower()] = uuid_el

            vid_el = self.find_first(ev, "Вид")
            vid = self.text(vid_el) if vid_el is not None else ""
            if not vid:
                self.add("error", "TD-003", "1.1 СЗВ-ТД", "Вид мероприятия", "Вид мероприятия обязателен", ev, obj=obj)
            elif vid not in {str(i) for i in range(1, 11)}:
                self.add("warning", "TD-004", "1.1 СЗВ-ТД", "Вид мероприятия", "Неизвестный код вида мероприятия", vid_el, obj=obj, value=vid)

            date_el = self.find_first(ev, "Дата")
            ev_date = None
            if date_el is None or not self.has_text(date_el):
                self.add("error", "TD-005", "1.1 СЗВ-ТД", "Дата мероприятия", "Дата мероприятия обязательна", ev, obj=obj)
            else:
                ev_date = self.parse_date(self.text(date_el), date_el, "TD-006", "Дата мероприятия должна быть в формате ГГГГ-ММ-ДД")
                if ev_date and ev_date > self.today:
                    self.add("warning", "TD-007", "1.1 СЗВ-ТД", "Дата мероприятия", "Дата мероприятия не может быть позже текущей даты", date_el, obj=obj, value=self.text(date_el), expected=self.today.isoformat(), source="P_EFS-SZV-TD.xquery ID 7")
                if ev_date and self.fill_date and ev_date > self.fill_date:
                    self.add("warning", "TD-008", "1.1 СЗВ-ТД", "Дата мероприятия", "Дата мероприятия не может быть позже даты заполнения", date_el, obj=obj, value=self.text(date_el), expected=self.fill_date.isoformat(), source="P_EFS-SZV-TD.xquery ID 8")
                birth_el = self.find_first(zl, "ДатаРождения") if zl is not None else None
                birth = parse_date_silent(self.text(birth_el)) if birth_el is not None else None
                if ev_date and birth and ev_date < birth:
                    self.add("error", "TD-021", "1.1 СЗВ-ТД", "Дата мероприятия и дата рождения", "Дата мероприятия не может быть раньше даты рождения", date_el, obj=obj, value=self.text(date_el), expected=birth.isoformat(), source="P_EFS-SZV-TD.xquery ID 21")

            if vid == "9":
                forbidden = ["Должность", "ВидПР", "СтруктурноеПодразделение", "Сведения", "ЯвляетсяСовместителем", "ДатаС", "ДатаПо"]
                present = [name for name in forbidden if self.has_text(self.find_first(ev, name))]
                if present:
                    self.add("error", "TD-101", "1.1 СЗВ-ТД", "Начало договора ГПХ", "Для начала договора ГПХ лишние элементы должны отсутствовать", ev, obj=obj, value=", ".join(present), expected="отсутствуют", source="P_EFS-SZV-TD.xquery ID 1")

            code_vf = self.text(self.find_first(ev, "КодВФ"))
            if vid in {"9", "10"} and code_vf not in GPH_CODES:
                self.add("error", "TD-102", "1.1 СЗВ-ТД", "КодВФ для ГПХ", "Для начала/окончания договора ГПХ КодВФ должен быть из классификатора ГПХ", self.find_first(ev, "КодВФ") if self.find_first(ev, "КодВФ") is not None else ev, obj=obj, value=code_vf, expected=", ".join(sorted(GPH_CODES)), source="P_EFS-SZV-TD.xquery ID 2")
            if vid and vid not in {"3", "9", "10"} and code_vf in GPH_CODES:
                self.add("error", "TD-124", "1.1 СЗВ-ТД", "КодВФ", "ГПХ-коды КодВФ нельзя указывать для этого вида мероприятия", self.find_first(ev, "КодВФ") if self.find_first(ev, "КодВФ") is not None else ev, obj=obj, value=code_vf, source="P_EFS-SZV-TD.xquery ID 24")

            okz_el = self.find_first(ev, "КодВФпоОКЗ")
            okz = self.text(okz_el)
            if vid in {"1", "2", "4", "5", "7", "8", "9", "10"} and ev_date and ev_date >= date(2021, 7, 1) and not okz:
                self.add("error", "TD-103", "1.1 СЗВ-ТД", "КодВФпоОКЗ", "Для мероприятия с датой с 01.07.2021 должен быть заполнен КодВФпоОКЗ", okz_el if okz_el is not None else ev, obj=obj, expected="заполнено", source="P_EFS-SZV-TD.xquery ID 3")
            if okz and not re.fullmatch(r"\d{4}(?:\.\d)?", okz):
                self.add("warning", "TD-104", "1.1 СЗВ-ТД", "КодВФпоОКЗ", "Необычный формат кода ОКЗ", okz_el, obj=obj, value=okz, expected="например 9112.0")

            if vid == "10" and self.find_first(ev, "ОснованиеУвольнения") is not None:
                self.add("error", "TD-105", "1.1 СЗВ-ТД", "Окончание договора ГПХ", "Для окончания договора ГПХ блок ОснованиеУвольнения должен отсутствовать", ev, obj=obj, source="P_EFS-SZV-TD.xquery ID 4")
            if vid in {"1", "2", "4", "7", "8"} and not self.has_text(self.find_first(ev, "Сведения")) and not self.has_text(self.find_first(ev, "Должность")):
                self.add("error", "TD-106", "1.1 СЗВ-ТД", "Должность/сведения", "Для этого вида мероприятия нужно заполнить Должность и/или Сведения", ev, obj=obj, source="P_EFS-SZV-TD.xquery ID 5")
            if vid == "3":
                if not self.has_text(self.find_first(ev, "Сведения")):
                    self.add("error", "TD-109", "1.1 СЗВ-ТД", "Переименование", "Для переименования должен быть заполнен элемент Сведения", ev, obj=obj, source="P_EFS-SZV-TD.xquery ID 9")
                reg1 = self.text(self.find_first(ev, "РегНомер1"))
                reg2 = self.text(self.find_first(ev, "РегНомер2"))
                if not reg1 or not reg2:
                    self.add("error", "TD-125", "1.1 СЗВ-ТД", "Переименование", "Для переименования должны быть заполнены РегНомер1 и РегНомер2", ev, obj=obj, source="P_EFS-SZV-TD.xquery ID 25")
                elif reg1 not in insurer_regs and reg2 not in insurer_regs:
                    self.add("error", "TD-126", "1.1 СЗВ-ТД", "Переименование", "Один из РегНомер1/РегНомер2 должен совпадать с регистрационным номером страхователя", ev, obj=obj, value=f"{reg1}, {reg2}", expected=", ".join(sorted(insurer_regs)), source="P_EFS-SZV-TD.xquery ID 26")
            if vid == "5":
                if not self.has_text(self.find_first(ev, "КодПричиныУвольнения")):
                    self.add("error", "TD-111", "1.1 СЗВ-ТД", "Увольнение", "Для увольнения должен быть заполнен КодПричиныУвольнения", ev, obj=obj, source="P_EFS-SZV-TD.xquery ID 11")
                if not self.has_text(self.find_first(ev, "Причина")):
                    self.add("warning", "TD-120", "1.1 СЗВ-ТД", "Увольнение", "Для увольнения должен быть заполнен элемент Причина", ev, obj=obj, source="P_EFS-SZV-TD.xquery ID 20")
            if vid in {"7", "8"} and ev_date and ev_date <= date(2022, 9, 20):
                self.add("error", "TD-119", "1.1 СЗВ-ТД", "Приостановление/возобновление", "Дата мероприятия не может быть раньше 21.09.2022", ev, obj=obj, value=ev_date.isoformat(), expected="с 2022-09-21", source="P_EFS-SZV-TD.xquery ID 19")

            for basis in self.children(ev, "Основание"):
                bdate_el = self.find_first(basis, "Дата")
                bdate = self.parse_date(self.text(bdate_el), bdate_el, "TD-013", "Дата документа-основания должна быть в формате ГГГГ-ММ-ДД") if bdate_el is not None and self.has_text(bdate_el) else None
                if bdate and self.fill_date and bdate > self.fill_date:
                    self.add("error", "TD-113", "1.1 СЗВ-ТД", "Дата документа-основания", "Дата документа-основания не может быть позже даты заполнения", bdate_el, obj=obj, value=bdate.isoformat(), expected=self.fill_date.isoformat(), source="P_EFS-SZV-TD.xquery ID 13")
                birth_el = self.find_first(zl, "ДатаРождения") if zl is not None else None
                birth = parse_date_silent(self.text(birth_el)) if birth_el is not None else None
                if bdate and birth and bdate < birth:
                    self.add("error", "TD-122", "1.1 СЗВ-ТД", "Дата документа-основания", "Дата документа-основания не может быть раньше даты рождения", bdate_el, obj=obj, value=bdate.isoformat(), expected=birth.isoformat(), source="P_EFS-SZV-TD.xquery ID 22")

            for field in ["Наименование", "Номер", "Серия", "Должность", "Причина", "НормативныйДокумент", "Статья", "Часть", "Пункт", "Подпункт", "Абзац"]:
                for el in self.descendants(ev, field):
                    if el.text is not None and el.text != "" and el.text.strip() == "":
                        self.add("error", "TD-117", "1.1 СЗВ-ТД", "Пустые строки", f"Элемент {field} не должен состоять из одних пробелов", el, obj=obj, source="P_EFS-SZV-TD.xquery ID 17")

        for st in self.descendants(self.main, "СтатусЗаявления"):
            app = self.parent.get(st)
            if self.text(st) == "1" and app is not None and not self.has_text(self.child(app, "Дата")):
                self.add("error", "TD-123", "1.1 СЗВ-ТД", "Заявления", "Если статус заявления «Подано», дата подачи заявления должна быть указана", app, obj=self.person_label(self.ancestor(app, "ЗЛ")), source="P_EFS-SZV-TD.xquery ID 23")

    def validate_szv_stazh(self) -> None:
        all_periods: List[ET.Element] = []
        for stazh in self.descendants(self.main, "СЗВ-СТАЖ") if self.main is not None else []:
            zl = self.ancestor(stazh, "ЗЛ")
            obj = self.person_label(zl)
            typ = self.text(self.child(stazh, "Тип"))
            report_year = as_int(self.text(self.child(stazh, "ОтчетныйПериод")))
            corr_el = self.child(stazh, "КоррОтмПериод")
            corr_year = self.extract_year(corr_el)

            if typ in {"2", "3"} and corr_el is None:
                self.add("error", "ST-001", "1.2 СЗВ-СТАЖ", "КоррОтмПериод", "Для корректирующей/отменяющей формы должен быть заполнен год, за который корректируются/отменяются сведения", stazh, obj=obj, source="P_EFS-SZV-STAZh.xquery ID 1")
            if typ in {"1", "4", "5"} and corr_el is not None:
                self.add("error", "ST-002", "1.2 СЗВ-СТАЖ", "КоррОтмПериод", "Для исходной формы/назначения пенсии/назначения ОСС КоррОтмПериод должен отсутствовать", corr_el, obj=obj, source="P_EFS-SZV-STAZh.xquery ID 2")

            if not report_year:
                self.add("error", "ST-003", "1.2 СЗВ-СТАЖ", "ОтчетныйПериод", "ОтчетныйПериод обязателен и должен быть годом", stazh, obj=obj)
            else:
                if report_year < 2023:
                    self.add("error", "ST-026", "1.2 СЗВ-СТАЖ", "ОтчетныйПериод", "Значение года в ОтчетныйПериод не может быть ранее 2023", self.child(stazh, "ОтчетныйПериод"), obj=obj, value=report_year, expected=">= 2023", source="P_EFS-SZV-STAZh.xquery ID 26")
                current_year = self.today.year
                if typ in {"1", "4"} and report_year > current_year:
                    self.add("error", "ST-029", "1.2 СЗВ-СТАЖ", "ОтчетныйПериод", "Для исходной формы/назначения пенсии ОтчетныйПериод не может быть позже текущего года", self.child(stazh, "ОтчетныйПериод"), obj=obj, value=report_year, expected=f"<= {current_year}", source="P_EFS-SZV-STAZh.xquery ID 29")
                if typ == "5" and report_year > current_year + 1:
                    self.add("error", "ST-028", "1.2 СЗВ-СТАЖ", "ОтчетныйПериод", "Для назначения выплат по ОСС год может быть позже текущего не более чем на один год", self.child(stazh, "ОтчетныйПериод"), obj=obj, value=report_year, expected=f"<= {current_year + 1}", source="P_EFS-SZV-STAZh.xquery ID 28")

            periods = self.children(stazh, "СтажевыйПериод")
            all_periods.extend(periods)
            if typ != "3" and not periods:
                self.add("error", "ST-025", "1.2 СЗВ-СТАЖ", "СтажевыйПериод", "Если тип не «Отменяющая», сведения о стажевом периоде должны быть заполнены", stazh, obj=obj, source="P_EFS-SZV-STAZh.xquery ID 25")

            base_year = corr_year if typ in {"2", "3"} else report_year
            intervals = []
            for sp in periods:
                p = self.child(sp, "Период")
                start_el = self.find_first(p, "С") if p is not None else None
                end_el = self.find_first(p, "По") if p is not None else None
                start = self.parse_date(self.text(start_el), start_el, "ST-004", "Дата начала периода должна быть в формате ГГГГ-ММ-ДД") if start_el is not None and self.has_text(start_el) else None
                end = self.parse_date(self.text(end_el), end_el, "ST-005", "Дата окончания периода должна быть в формате ГГГГ-ММ-ДД") if end_el is not None and self.has_text(end_el) else None
                if start is None:
                    self.add("error", "ST-006", "1.2 СЗВ-СТАЖ", "Период.С", "Дата начала периода обязательна", sp, obj=obj)
                if end is None:
                    self.add("error", "ST-007", "1.2 СЗВ-СТАЖ", "Период.По", "Дата окончания периода обязательна", sp, obj=obj)
                if start and end:
                    if start > end:
                        self.add("error", "ST-030", "1.2 СЗВ-СТАЖ", "Период работы", "Дата начала периода работы не должна быть позже даты окончания", sp, obj=obj, value=f"{start} — {end}", source="P_Stazhevyy_period.xquery ID 30")
                    if self.fill_date and end > self.fill_date:
                        self.add("error", "ST-024", "1.2 СЗВ-СТАЖ", "Дата окончания периода", "Дата окончания периода работы не может быть позже даты заполнения", end_el, obj=obj, value=end.isoformat(), expected=self.fill_date.isoformat(), source="P_EFS-SZV-STAZh.xquery ID 24")
                    if base_year and (start.year != base_year or end.year != base_year):
                        self.add("error", "ST-010", "1.2 СЗВ-СТАЖ", "Период в пределах отчетного года", "Даты периода работы должны находиться в пределах отчетного периода", sp, obj=obj, value=f"{start} — {end}", expected=str(base_year), source="P_EFS-SZV-STAZh.xquery ID 4")
                    if typ == "4" and end > self.today:
                        self.add("error", "ST-011", "1.2 СЗВ-СТАЖ", "Назначение пенсии", "Для назначения пенсии даты периода работы должны быть не позже текущей даты", sp, obj=obj, value=end.isoformat(), expected=self.today.isoformat(), source="P_EFS-SZV-STAZh.xquery ID 3")
                    intervals.append((start, end, sp))

                self.validate_lgotny_stazh(sp, obj)

            intervals.sort(key=lambda x: (x[0], x[1]))
            for prev, cur in zip(intervals, intervals[1:]):
                p_start, p_end, p_el = prev
                c_start, c_end, c_el = cur
                if c_start <= p_end:
                    prev_dop = {self.text(x) for x in self.descendants(p_el, "ДопСведенияИС")}
                    cur_dop = {self.text(x) for x in self.descendants(c_el, "ДопСведенияИС")}
                    if not ((prev_dop | cur_dop) & STAZH_OVERLAP_EXCEPTIONS):
                        self.add("warning", "ST-031", "1.2 СЗВ-СТАЖ", "Пересечение периодов стажа", "Стажевые периоды пересекаются; допускается только для отдельных кодов допсведений", c_el, obj=obj, value=f"{p_start}—{p_end} и {c_start}—{c_end}", expected=", ".join(sorted(STAZH_OVERLAP_EXCEPTIONS)), source="P_Stazhevyy_period.xquery ID 31")

        self.metadata["stazhPeriods"] = len(all_periods)

    def validate_lgotny_stazh(self, sp: ET.Element, obj: str) -> None:
        for lg in self.children(sp, "ЛьготныйСтаж"):
            useful = [self.child(lg, name) for name in ["ТУ", "ОУТ", "ИС", "ДопСведенияИС", "ВЛ"]]
            if not any(x is not None and self.has_content(x) for x in useful):
                self.add("error", "LG-001", "1.2 СЗВ-СТАЖ", "Льготный стаж", "Блок ЛьготныйСтаж не может быть пустым", lg, obj=obj, source="P_Lgotnyy_stazh.xquery ID 1")
            dop = self.text(self.child(lg, "ДопСведенияИС"))
            tu = self.child(lg, "ТУ")
            if dop in STAZH_DOP_NO_TU and tu is not None:
                self.add("error", "LG-002", "1.2 СЗВ-СТАЖ", "ДопСведенияИС и ТУ", "При таком ДопСведенияИС блок ТУ должен отсутствовать", tu, obj=obj, value=dop, source="P_EFS-SZV-STAZh.xquery ID 8/21")
            if tu is not None:
                osn = self.text(self.child(tu, "Основание"))
                if osn in TU_NEEDS_COEF and not self.has_text(self.child(tu, "Коэффициент")):
                    self.add("error", "LG-003", "1.2 СЗВ-СТАЖ", "Коэффициент ТУ", "Для основания территориальных условий должен быть заполнен коэффициент", tu, obj=obj, value=osn, expected="Коэффициент", source="P_EFS-SZV-STAZh.xquery ID 5")
            if dop == "ДЛОТПУСК":
                if self.child(lg, "ОУТ") is None or self.child(lg, "ВЛ") is None:
                    self.add("warning", "LG-004", "1.2 СЗВ-СТАЖ", "ДЛОТПУСК", "Код ДЛОТПУСК обычно указывается только в сочетании с ОУТ и ВЛ", lg, obj=obj, source="P_EFS-SZV-STAZh.xquery ID 6")

    def validate_szpgos(self) -> None:
        okved_el = self.find_first(self.child(self.main, "Страхователь"), "КодПоОКВЭД") if self.main is not None else None
        okved = self.text(okved_el)
        if okved and okved not in SZPGOS_ALLOWED_OKVED:
            self.add("error", "SG-021", "1.3 СЗПГос", "ОКВЭД", "При представлении подраздела 1.3 КодПоОКВЭД должен быть из допустимого перечня", okved_el, value=okved, expected="перечень для СЗПГос", source="P_EFS-SZPGos.xquery ID 21")

        uz_total = 0
        seen_keys: Dict[Tuple[str, ...], ET.Element] = {}
        overlaps: Dict[str, List[Tuple[date, date, str, ET.Element]]] = {}

        for szp in self.descendants(self.main, "СЗПГос") if self.main is not None else []:
            zl = self.ancestor(szp, "ЗЛ")
            obj = self.person_label(zl)
            typ = self.text(self.child(szp, "Тип"))
            report_month, report_year = self.extract_month_year(self.child(szp, "ОтчетныйПериод"))
            corr_month, corr_year = self.extract_month_year(self.child(szp, "КоррОтмПериод"))
            if typ in {"2", "3"} and self.child(szp, "КоррОтмПериод") is None:
                self.add("error", "SG-001", "1.3 СЗПГос", "КоррОтмПериод", "Для корректирующей/отменяющей формы должен быть заполнен КоррОтмПериод", szp, obj=obj, source="P_EFS-SZPGos.xquery ID 1")
            if typ == "1" and self.child(szp, "КоррОтмПериод") is not None:
                self.add("error", "SG-002", "1.3 СЗПГос", "КоррОтмПериод", "Для исходной формы КоррОтмПериод должен отсутствовать", self.child(szp, "КоррОтмПериод"), obj=obj, source="P_EFS-SZPGos.xquery ID 2")
            if typ in {"1", "2"} and not self.children(szp, "УЗиЗП"):
                self.add("error", "SG-022", "1.3 СЗПГос", "УЗиЗП", "Если тип формы исходная или корректирующая, блок УЗиЗП обязателен", szp, obj=obj, source="P_EFS-SZPGos.xquery ID 22")
            if report_year and report_month and self.fill_date:
                if (report_year, report_month) > (self.fill_date.year, self.fill_date.month):
                    self.add("error", "SG-023", "1.3 СЗПГос", "ОтчетныйПериод", "Отчетный период не может быть позже даты заполнения", self.child(szp, "ОтчетныйПериод"), obj=obj, value=f"{report_month}.{report_year}", expected=f"не позже {self.fill_date.month}.{self.fill_date.year}", source="P_EFS-SZPGos.xquery ID 23")

            base_month, base_year = (corr_month, corr_year) if typ in {"2", "3"} else (report_month, report_year)
            org = self.child(szp, "Организация")
            has_org_oid = bool(self.text(self.find_first(org, "OID"))) if org is not None else False
            for uz in self.children(szp, "УЗиЗП"):
                uz_total += 1
                p = self.child(uz, "Период")
                start_el = self.find_first(p, "С") if p is not None else None
                end_el = self.find_first(p, "По") if p is not None else None
                start = self.parse_date(self.text(start_el), start_el, "SG-003", "Дата начала периода должна быть в формате ГГГГ-ММ-ДД") if start_el is not None and self.has_text(start_el) else None
                end = self.parse_date(self.text(end_el), end_el, "SG-004", "Дата окончания периода должна быть в формате ГГГГ-ММ-ДД") if end_el is not None and self.has_text(end_el) else None
                if start and end:
                    if start > end:
                        self.add("error", "SG-019", "1.3 СЗПГос", "Период", "Дата начала периода не должна быть позже даты окончания", uz, obj=obj, value=f"{start} — {end}", source="P_EFS-SZPGos.xquery ID 19")
                    if base_year and base_month and (start.year != base_year or end.year != base_year or start.month != base_month or end.month != base_month):
                        self.add("error", "SG-003A", "1.3 СЗПГос", "Период в пределах отчетного месяца", "Даты периода работы должны находиться в пределах отчетного периода", uz, obj=obj, value=f"{start} — {end}", expected=f"{base_month:02d}.{base_year}", source="P_EFS-SZPGos.xquery ID 3")

                souz = self.child(uz, "СоУЗ")
                souz_code = self.text(self.child(souz, "Код")) if souz is not None else ""
                souz_val = self.text(self.child(souz, "Значение")) if souz is not None else ""
                self.validate_souz(souz, souz_code, souz_val, obj, has_org_oid)

                dog = self.child(uz, "Договор")
                dog_vid = self.text(self.child(dog, "Вид")) if dog is not None else ""
                dog_srok = self.text(self.child(dog, "Срок")) if dog is not None else ""
                if not dog_vid:
                    self.add("error", "SG-005", "1.3 СЗПГос", "Договор.Вид", "Вид договора обязателен", uz, obj=obj)
                elif dog_vid not in {"1", "2", "3"}:
                    self.add("warning", "SG-006", "1.3 СЗПГос", "Договор.Вид", "Неизвестный вид договора", dog if dog is not None else uz, obj=obj, value=dog_vid)
                if not dog_srok:
                    self.add("warning", "SG-007", "1.3 СЗПГос", "Договор.Срок", "Срок договора не заполнен", dog if dog is not None else uz, obj=obj)
                if start and end and dog_vid:
                    overlaps.setdefault(obj, []).append((start, end, dog_vid, uz))

                kval = self.child(uz, "Квалификация")
                if kval is None:
                    self.add("error", "SG-008", "1.3 СЗПГос", "Квалификация", "Блок Квалификация обязателен", uz, obj=obj)
                    continue
                self.validate_szpgos_kval(kval, uz, obj)

                key = self.szpgos_duplicate_key(zl, uz, kval, start, end, souz_code, souz_val, dog_vid, dog_srok)
                if key in seen_keys:
                    self.add("error", "SG-008D", "1.3 СЗПГос", "Дубликаты УЗиЗП", "В подразделе 1.3 найден полный дубликат идентификатора трудового договора", uz, obj=obj, value="|".join(key), source="P_EFS-SZPGos.xquery ID 8")
                seen_keys[key] = uz

        self.metadata["szpgosBlocks"] = uz_total
        for obj, intervals in overlaps.items():
            intervals.sort(key=lambda x: (x[0], x[1]))
            for i in range(len(intervals)):
                for j in range(i + 1, len(intervals)):
                    a_s, a_e, a_v, a_el = intervals[i]
                    b_s, b_e, b_v, b_el = intervals[j]
                    if b_s > a_e:
                        break
                    if a_v == b_v == "1":
                        self.add("error", "SG-009", "1.3 СЗПГос", "Пересечение договоров вида 1", "Периоды договоров с видом 1 не должны пересекаться", b_el, obj=obj, value=f"{a_s}—{a_e} и {b_s}—{b_e}", source="P_EFS-SZPGos.xquery ID 9")
                    if {a_v, b_v} in [{"1", "3"}, {"2", "3"}]:
                        self.add("error", "SG-010", "1.3 СЗПГос", "Пересечение договоров", "Одновременное наличие видов 1/3 или 2/3 допустимо только без пересечений периодов", b_el, obj=obj, value=f"виды {a_v}/{b_v}: {a_s}—{a_e} и {b_s}—{b_e}", source="P_EFS-SZPGos.xquery ID 10")

    def validate_souz(self, souz: Optional[ET.Element], code: str, val: str, obj: str, has_org_oid: bool) -> None:
        if souz is None:
            return
        allowed: Optional[set[str]] = None
        if code == "ВМП":
            allowed = {"0", "1", "2", "3", "4"}
        elif code == "УОМП":
            allowed = {"0", "1", "2", "3"}
        elif code == "ПС":
            allowed = {"0", "1", "2"}
        elif code in {"ФМП", "РМБ", "РСМП", "ФАП"}:
            allowed = {"0", "1"}
        if allowed is not None and val not in allowed:
            self.add("error", "SG-011", "1.3 СЗПГос", "СоУЗ", "Значение СоУЗ не соответствует коду", souz, obj=obj, value=f"{code}:{val}", expected=", ".join(sorted(allowed)), source="P_EFS-SZPGos.xquery ID 4-7")
        # ВС.ЕФС-СЗПГос.1.13 / Код результата 30.
        # Логика из XQuery 2024-01-01:
        # 1) если OID организации нет, Код/Значение должны быть 0/0;
        # 2) если OID организации есть, Код СоУЗ не может быть 0.
        if not has_org_oid and (code != "0" or val != "0"):
            self.add("error", "ВС.ЕФС-СЗПГос.1.13", "1.3 СЗПГос", "СоУЗ и OID организации", "Для организации без OID в СоУЗ должны быть Код=0 и Значение=0", souz, obj=obj, value=f"{code}/{val}", expected="0/0", source="P_EFS-SZPGos.xquery ID 13")
        if has_org_oid and code == "0":
            self.add("error", "ВС.ЕФС-СЗПГос.1.13", "1.3 СЗПГос", "СоУЗ и OID организации", "Для организации с OID медицинской организации Код СоУЗ не должен быть 0", souz, obj=obj, value=f"{code}/{val}", expected="код и значение по справочнику СоУЗ", source="P_EFS-SZPGos.xquery ID 13")

    def validate_szpgos_kval(self, kval: ET.Element, uz: ET.Element, obj: str) -> None:
        required = ["КодКУ", "Уровень", "ШтатЕд", "СистемаОплаты", "РазмерФЧ", "РабВремяНорма", "РабВремяФакт", "Итого"]
        for name in required:
            if not self.has_text(self.find_first(kval, name)):
                self.add("warning", "SG-012", "1.3 СЗПГос", "Квалификация", f"Поле {name} не заполнено", kval, obj=obj)

        shtat_el = self.find_first(kval, "ШтатЕд")
        fact_el = self.find_first(kval, "РабВремяФакт")
        shtat = dec(self.text(shtat_el))
        system = self.text(self.find_first(kval, "СистемаОплаты"))
        size = dec(self.text(self.find_first(kval, "РазмерФЧ")))
        norm = dec(self.text(self.find_first(kval, "РабВремяНорма")))
        fact = dec(self.text(fact_el))
        total = dec(self.text(self.find_first(kval, "Итого")))

        # RH_PATCH_SG024_START
        shtat_el = self.find_first(kval, "ШтатЕд")
        if not self.has_text(shtat_el) or shtat is None or shtat <= 0:
            self.add("error", "SG-024", "1.3 СЗПГос", "Кол-во ставок", "Кол-во ставок / ШтатЕд обязательно должно быть больше 0", shtat_el or kval, obj=obj, value=self.text(shtat_el), expected="> 0", source="Пользовательское правило ЕФС-1 1.3")
        # RH_PATCH_SG024_END

        for name, value, max_value in [
            ("РабВремяНорма", norm, Decimal("372")),
            ("РабВремяФакт", fact, Decimal("496")),
            ("РазмерФЧ", size, Decimal("1000000.00")),
        ]:
            el = self.find_first(kval, name)
            if value is not None:
                if value < 0:
                    self.add("error", "SG-016", "1.3 СЗПГос", "Минимальные значения", f"{name} не может быть меньше 0", el, obj=obj, value=value, expected=">= 0", source="P_EFS-SZPGos.xquery ID 16/18")
                if value > max_value:
                    self.add("warning", "SG-017", "1.3 СЗПГос", "Максимальные значения", f"{name} превышает максимум", el, obj=obj, value=value, expected=f"<= {max_value}", source="P_EFS-SZPGos.xquery ID 17/18")

        payments = []
        for pay in self.children(kval, "СведОЗаработПлате"):
            code = self.text(self.find_first(pay, "КодВыплаты"))
            amount = dec(self.text(self.child(pay, "Сумма")))
            payments.append((code, amount, pay))
            if amount is not None:
                if amount < 0:
                    self.add("error", "SG-018", "1.3 СЗПГос", "Сумма выплаты", "Сумма выплаты не может быть меньше 0", pay, obj=obj, value=amount, expected=">= 0", source="P_EFS-SZPGos.xquery ID 18")
                limit = PAYMENT_LIMITS.get(code)
                if limit is not None and amount > limit:
                    self.add("warning", "SG-015", "1.3 СЗПГос", "Максимум суммы по коду выплаты", "Сумма превышает максимум для кода выплаты", pay, obj=obj, value=f"{code}: {amount}", expected=f"<= {limit}", source="P_EFS-SZPGos.xquery ID 15")

        # RH_PATCH_SG025_START
        has_ov4 = any(code in {"ОВ-04", "ОВ-4"} for code, _, _ in payments)
        fact_el = self.find_first(kval, "РабВремяФакт")
        if has_ov4 and (not self.has_text(fact_el) or fact is None):
            self.add("error", "SG-025", "1.3 СЗПГос", "ОВ-04 и фактические часы", "Если заполнен код ОВ-04 / ОВ-4, должны быть заполнены отработанные фактические часы", fact_el or kval, obj=obj, value=self.text(fact_el), expected="заполненное РабВремяФакт", source="Пользовательское правило ЕФС-1 1.3")
        # RH_PATCH_SG025_END

        if total is not None:
            if total < 0:
                self.add("error", "SG-018T", "1.3 СЗПГос", "Итого", "Итого не может быть меньше 0", self.find_first(kval, "Итого"), obj=obj, value=total, expected=">= 0", source="P_EFS-SZPGos.xquery ID 18")
            sum_payments = sum((a for _, a, _ in payments if a is not None), Decimal("0.00"))
            if quantize2(sum_payments) != quantize2(total):
                self.add("error", "SG-020", "1.3 СЗПГос", "Итого", "Итого должно быть равно сумме всех выплат по трудовому договору", self.find_first(kval, "Итого"), obj=obj, value=f"{total}; сумма выплат {sum_payments}", expected=str(sum_payments), source="P_EFS-SZPGos.xquery ID 20")

        primary = [(c, a, p) for c, a, p in payments if c.startswith("ОВ-")]
        if system in {"1", "2", "3"} and len(primary) > 1:
            self.add("error", "SG-011A", "1.3 СЗПГос", "Основные выплаты", "Для систем оплаты 1, 2 или 3 может быть указан только один код основной выплаты ОВ", kval, obj=obj, value=", ".join(c for c, _, _ in primary), source="P_EFS-SZPGos.xquery ID 11")
        allowed_primary = {"1": {"ОВ-01", "ОВ-02"}, "2": {"ОВ-04"}, "3": {"ОВ-03"}}
        if system in allowed_primary:
            for code, amount, pay in primary:
                if code not in allowed_primary[system]:
                    self.add("error", "SG-011B", "1.3 СЗПГос", "Основные выплаты", "Код основной выплаты не соответствует системе оплаты", pay, obj=obj, value=f"Система {system}, код {code}", expected=", ".join(sorted(allowed_primary[system])), source="P_EFS-SZPGos.xquery ID 11")

        for code, amount, pay in payments:
            if code in {"ОВ-04", "ОВ-4"} and amount is not None and all(x is not None for x in [shtat, size, fact, norm]) and norm != 0:
                base = shtat * size * fact / norm
                low = quantize2(base * Decimal("0.8"))
                high = quantize2(base * Decimal("1.2"))
                if amount < low or amount > high:
                    self.add("warning", "SG-012A", "1.3 СЗПГос", "Диапазон ОВ-04", "Сумма по коду ОВ-04 вне расчетного диапазона", pay, obj=obj, value=amount, expected=f"от {low} до {high}", source="P_EFS-SZPGos.xquery ID 12")

        for h in self.children(kval, "КолСпецЧасовРаб"):
            code = self.text(self.child(h, "КодСпецЧ"))
            count = dec(self.text(self.child(h, "КоличСпецЧ")))
            if count is not None:
                if count < 0:
                    self.add("error", "SG-014A", "1.3 СЗПГос", "КоличСпецЧ", "КоличСпецЧ не может быть меньше 0", h, obj=obj, value=count, expected=">= 0", source="P_EFS-SZPGos.xquery ID 16")
                limit = SPECIAL_HOURS_LIMITS.get(code)
                if limit is not None and count > limit:
                    self.add("warning", "SG-014", "1.3 СЗПГос", "КоличСпецЧ", "КоличСпецЧ превышает максимум для кода спецчасов", h, obj=obj, value=f"{code}: {count}", expected=f"<= {limit}", source="P_EFS-SZPGos.xquery ID 14")

    def szpgos_duplicate_key(self, zl: Optional[ET.Element], uz: ET.Element, kval: ET.Element, start: Optional[date], end: Optional[date], souz_code: str, souz_val: str, dog_vid: str, dog_srok: str) -> Tuple[str, ...]:
        struct = self.child(uz, "СтруктурноеПодразделение")
        return (
            self.text(self.find_first(zl, "СНИЛС")) if zl is not None else "",
            str(start or ""), str(end or ""),
            self.text(self.child(uz, "РабНеВклРасчЧисл")),
            self.text(self.child(struct, "Наименование")) if struct is not None else "",
            self.text(self.child(struct, "OID")) if struct is not None else "",
            self.text(self.find_first(uz, "КодДолжности")),
            souz_code, souz_val, dog_vid, dog_srok,
            self.text(self.find_first(kval, "КодКУ")), self.text(self.child(kval, "Уровень")),
            self.text(self.child(kval, "ШтатЕд")), self.text(self.child(kval, "РазмерФЧ")),
        )

    # XML helpers
    @staticmethod
    def local(el: Optional[ET.Element]) -> str:
        if el is None:
            return ""
        tag = el.tag
        if "}" in tag:
            return tag.split("}", 1)[1]
        if ":" in tag:
            return tag.split(":", 1)[1]
        return tag

    @staticmethod
    def ns(el: Optional[ET.Element]) -> str:
        if el is None:
            return ""
        tag = el.tag
        if tag.startswith("{") and "}" in tag:
            return tag[1:].split("}", 1)[0]
        return ""

    def child(self, el: Optional[ET.Element], name: str) -> Optional[ET.Element]:
        if el is None:
            return None
        for c in list(el):
            if self.local(c) == name:
                return c
        return None

    def children(self, el: Optional[ET.Element], name: str) -> List[ET.Element]:
        if el is None:
            return []
        return [c for c in list(el) if self.local(c) == name]

    def descendants(self, el: Optional[ET.Element], name: str) -> List[ET.Element]:
        if el is None:
            return []
        return [c for c in el.iter() if c is not el and self.local(c) == name]

    def find_first(self, el: Optional[ET.Element], name: str) -> Optional[ET.Element]:
        if el is None:
            return None
        if self.local(el) == name:
            return el
        for c in el.iter():
            if c is not el and self.local(c) == name:
                return c
        return None

    def ancestor(self, el: Optional[ET.Element], name: str) -> Optional[ET.Element]:
        cur = el
        while cur is not None:
            if self.local(cur) == name:
                return cur
            cur = self.parent.get(cur)
        return None

    def text(self, el: Optional[ET.Element]) -> str:
        if el is None or el.text is None:
            return ""
        return el.text.strip()

    def has_text(self, el: Optional[ET.Element]) -> bool:
        return bool(self.text(el))

    def has_content(self, el: Optional[ET.Element]) -> bool:
        if el is None:
            return False
        return self.has_text(el) or any(self.has_content(c) for c in list(el))

    def path(self, el: Optional[ET.Element]) -> str:
        if el is None:
            return ""
        parts = []
        cur = el
        while cur is not None:
            parent = self.parent.get(cur)
            name = self.local(cur)
            if parent is not None:
                same = [c for c in list(parent) if self.local(c) == name]
                if len(same) > 1:
                    idx = same.index(cur) + 1
                    name = f"{name}[{idx}]"
            parts.append(name)
            cur = parent
        return "/" + "/".join(reversed(parts))

    def person_label(self, zl: Optional[ET.Element]) -> str:
        if zl is None:
            return ""
        snils = self.text(self.find_first(zl, "СНИЛС"))
        fio = self.find_first(zl, "ФИО")
        if fio is not None:
            parts = [self.text(self.child(fio, p)) for p in ["Фамилия", "Имя", "Отчество"]]
            fio_s = " ".join(p for p in parts if p)
        else:
            fio_s = ""
        return ", ".join(p for p in [snils, fio_s] if p)

    def parse_date(self, value: str, el: Optional[ET.Element], code: str, message: str) -> Optional[date]:
        d = parse_date_silent(value)
        if d is None:
            self.add("error", code, "Даты", "Формат даты", message, el, value=value, expected="ГГГГ-ММ-ДД")
        return d

    def extract_year(self, el: Optional[ET.Element]) -> Optional[int]:
        if el is None:
            return None
        txt = self.text(el)
        if txt.isdigit() and len(txt) == 4:
            return int(txt)
        for name in ["Год", "ОтчетныйГод"]:
            val = as_int(self.text(self.child(el, name)))
            if val:
                return val
        return None

    def extract_month_year(self, el: Optional[ET.Element]) -> Tuple[Optional[int], Optional[int]]:
        if el is None:
            return None, None
        month = as_int(self.text(self.child(el, "Месяц")))
        year = as_int(self.text(self.child(el, "Год")))
        if month is not None and not (1 <= month <= 12):
            self.add("error", "PER-001", "Период", "Месяц", "Месяц должен быть от 1 до 12", self.child(el, "Месяц"), value=month, expected="1-12")
        return month, year

    def validate_snils(self, el: ET.Element, obj: str = "") -> None:
        value = self.text(el)
        digits = only_digits(value)
        if set(digits) <= {"0"}:
            self.add("error", "ZL-015", "Застрахованные лица", "СНИЛС", "СНИЛС не должен состоять из одних нулей", el, obj=obj, value=value, source="P_EFS-SZV-TD.xquery ID 15")
            return
        if not re.fullmatch(r"\d{11}", digits):
            self.add("error", "ZL-016", "Застрахованные лица", "СНИЛС", "СНИЛС должен содержать 11 цифр", el, obj=obj, value=value, expected="11 цифр")
            return
        if not check_snils(digits):
            self.add("error", "ZL-017", "Застрахованные лица", "СНИЛС", "Контрольное число СНИЛС неверное", el, obj=obj, value=value)

    def validate_inn(self, el: ET.Element, section: str, org: bool, obj: str = "") -> None:
        value = self.text(el)
        digits = only_digits(value)
        if set(digits) <= {"0"}:
            self.add("error", "INN-001", section, "ИНН", "ИНН не должен состоять из одних нулей", el, obj=obj, value=value, source="P_EFS-SZV-TD.xquery ID 14")
            return
        expected_lens = {10} if org else {12}
        if len(digits) not in expected_lens and len(digits) not in {10, 12}:
            self.add("error", "INN-002", section, "ИНН", "ИНН должен содержать 10 или 12 цифр", el, obj=obj, value=value, expected="10/12 цифр")
            return
        if not check_inn(digits):
            self.add("error", "INN-003", section, "ИНН", "Контрольное число ИНН неверное", el, obj=obj, value=value)

    def validate_ogrn(self, el: ET.Element) -> None:
        value = self.text(el)
        digits = only_digits(value)
        if len(digits) == 13:
            control = int((int(digits[:12]) % 11) % 10)
            if control != int(digits[-1]):
                self.add("error", "INS-011", "Страхователь", "ОГРН", "Контрольное число ОГРН неверное", el, value=value)
        elif len(digits) == 15:
            control = int((int(digits[:14]) % 13) % 10)
            if control != int(digits[-1]):
                self.add("error", "INS-012", "Страхователь", "ОГРНИП", "Контрольное число ОГРНИП неверное", el, value=value)
        else:
            self.add("error", "INS-013", "Страхователь", "ОГРН/ОГРНИП", "ОГРН должен содержать 13 цифр, ОГРНИП — 15", el, value=value, expected="13/15 цифр")


def validate_xml(xml_text: str, filename: str = "") -> Dict[str, Any]:
    return Validator(xml_text, filename).validate()


def result_to_csv(result: Dict[str, Any]) -> str:
    out = io.StringIO()
    writer = csv.DictWriter(out, fieldnames=["severity", "code", "section", "rule", "human_message", "message", "path", "obj", "value", "expected", "source", "occurrences"], delimiter=";")
    writer.writeheader()
    for row in result.get("issues", []):
        writer.writerow({k: row.get(k, "") for k in writer.fieldnames})
    return out.getvalue()


# ---------------------------------------------------------------------------
# Excel export without external dependencies.
# The program is intentionally self-contained, so it generates a minimal XLSX
# package directly with zipfile/XML instead of requiring openpyxl/xlsxwriter.
# ---------------------------------------------------------------------------

def _excel_safe_text(value: Any, limit: int = 32700) -> str:
    if value is None:
        return ""
    text = str(value)
    text = re.sub(r"[\x00-\x08\x0B\x0C\x0E-\x1F]", " ", text)
    if len(text) > limit:
        text = text[:limit - 20] + " ...[обрезано]"
    return text


def _excel_col_name(n: int) -> str:
    name = ""
    while n:
        n, r = divmod(n - 1, 26)
        name = chr(65 + r) + name
    return name


def _excel_cell_ref(row: int, col: int) -> str:
    return f"{_excel_col_name(col)}{row}"


def _xlsx_sheet_xml(rows: List[List[Any]], widths: Optional[List[int]] = None, freeze_header: bool = True) -> str:
    widths = widths or []
    cols = ""
    if widths:
        cols = "<cols>" + "".join(
            f'<col min="{i+1}" max="{i+1}" width="{max(8, min(int(w), 70))}" customWidth="1"/>'
            for i, w in enumerate(widths)
        ) + "</cols>"
    views = '<sheetViews><sheetView workbookViewId="0"><pane ySplit="1" topLeftCell="A2" activePane="bottomLeft" state="frozen"/></sheetView></sheetViews>' if freeze_header and len(rows) > 1 else '<sheetViews><sheetView workbookViewId="0"/></sheetViews>'
    out = [f'<?xml version="1.0" encoding="UTF-8" standalone="yes"?><worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">{views}{cols}<sheetData>']
    for r_idx, row in enumerate(rows, 1):
        out.append(f'<row r="{r_idx}">')
        for c_idx, value in enumerate(row, 1):
            ref = _excel_cell_ref(r_idx, c_idx)
            style = 1 if r_idx == 1 else 0
            if c_idx == 2 and r_idx > 1:
                sev = str(value).lower()
                if "ошибка" in sev or sev == "error":
                    style = 2
                elif "предуп" in sev or sev == "warning":
                    style = 3
            text = _excel_safe_text(value)
            if isinstance(value, (int, float)) and not isinstance(value, bool):
                out.append(f'<c r="{ref}" s="{style}"><v>{value}</v></c>')
            else:
                out.append(f'<c r="{ref}" s="{style}" t="inlineStr"><is><t xml:space="preserve">{_xml_escape(text)}</t></is></c>')
        out.append('</row>')
    out.append('</sheetData><autoFilter ref="A1:%s%d"/></worksheet>' % (_excel_col_name(max((len(r) for r in rows), default=1)), max(len(rows), 1)))
    return "".join(out)


def _xlsx_styles_xml() -> str:
    return (
        '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<styleSheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">'
        '<fonts count="4"><font><sz val="11"/><name val="Calibri"/></font><font><b/><sz val="11"/><color rgb="FFFFFFFF"/><name val="Calibri"/></font><font><b/><sz val="11"/><color rgb="FFFF6666"/><name val="Calibri"/></font><font><b/><sz val="11"/><color rgb="FFFFCC00"/><name val="Calibri"/></font></fonts>'
        '<fills count="4"><fill><patternFill patternType="none"/></fill><fill><patternFill patternType="gray125"/></fill><fill><patternFill patternType="solid"><fgColor rgb="FF1F1F1F"/><bgColor indexed="64"/></patternFill></fill><fill><patternFill patternType="solid"><fgColor rgb="FF3A120F"/><bgColor indexed="64"/></patternFill></fill></fills>'
        '<borders count="2"><border><left/><right/><top/><bottom/><diagonal/></border><border><left style="thin"><color rgb="FF999999"/></left><right style="thin"><color rgb="FF999999"/></right><top style="thin"><color rgb="FF999999"/></top><bottom style="thin"><color rgb="FF999999"/></bottom><diagonal/></border></borders>'
        '<cellStyleXfs count="1"><xf numFmtId="0" fontId="0" fillId="0" borderId="0"/></cellStyleXfs>'
        '<cellXfs count="4"><xf numFmtId="0" fontId="0" fillId="0" borderId="1" xfId="0" applyBorder="1" applyAlignment="1"><alignment vertical="top" wrapText="1"/></xf><xf numFmtId="0" fontId="1" fillId="2" borderId="1" xfId="0" applyFill="1" applyFont="1" applyBorder="1" applyAlignment="1"><alignment horizontal="center" vertical="center" wrapText="1"/></xf><xf numFmtId="0" fontId="2" fillId="3" borderId="1" xfId="0" applyFill="1" applyFont="1" applyBorder="1" applyAlignment="1"><alignment vertical="top" wrapText="1"/></xf><xf numFmtId="0" fontId="3" fillId="3" borderId="1" xfId="0" applyFill="1" applyFont="1" applyBorder="1" applyAlignment="1"><alignment vertical="top" wrapText="1"/></xf></cellXfs>'
        '<cellStyles count="1"><cellStyle name="Normal" xfId="0" builtinId="0"/></cellStyles></styleSheet>'
    )


def _severity_ru(severity: str) -> str:
    return "Ошибка" if severity == "error" else "Предупреждение" if severity == "warning" else "Инфо"


def _snils_from_obj_value(obj: str) -> str:
    if not obj:
        return ""
    tail = obj.split(":", 1)[-1].strip()
    parts = [p.strip() for p in tail.split(",") if p.strip()]
    if len(parts) >= 2 and re.search(r"\d{3}[- ]?\d{3}[- ]?\d{3}\s?\d{2}", parts[0]):
        return parts[0]
    m = re.search(r"\d{3}[- ]?\d{3}[- ]?\d{3}\s?\d{2}", tail)
    return m.group(0) if m else ""


def _detail_rows_for_issue(result: Dict[str, Any], issue: Dict[str, Any], file_name: str) -> List[List[Any]]:
    rows: List[List[Any]] = []
    details = issue.get("details") or []
    if details:
        for n, d in enumerate(details, 1):
            obj = d.get("obj", issue.get("obj", ""))
            fio = d.get("fio") or _person_from_obj_value(obj)
            snils = d.get("snils") or _snils_from_obj_value(obj)
            rows.append([
                file_name, _severity_ru(issue.get("severity", "")), issue.get("code", ""), n,
                fio, snils, obj, d.get("path", issue.get("path", "")), d.get("value", issue.get("value", "")),
                d.get("expected", issue.get("expected", "")), issue.get("human_message", "") or issue.get("message", ""),
                issue.get("rule", ""), issue.get("block", ""), issue.get("resultCode", ""), issue.get("source", ""),
            ])
    else:
        obj = issue.get("obj", "")
        rows.append([
            file_name, _severity_ru(issue.get("severity", "")), issue.get("code", ""), 1,
            _person_from_obj_value(obj), _snils_from_obj_value(obj), obj, issue.get("path", ""), issue.get("value", ""),
            issue.get("expected", ""), issue.get("human_message", "") or issue.get("message", ""), issue.get("rule", ""),
            issue.get("block", ""), issue.get("resultCode", ""), issue.get("source", ""),
        ])
    return rows


def _result_to_workbook_rows(results_input: Any, issue_index: Optional[int] = None) -> Tuple[List[List[Any]], List[List[Any]], List[List[Any]]]:
    results = results_input if isinstance(results_input, list) else [results_input]
    summary = [["Файл", "Вердикт", "Ошибок", "Предупреждений", "Инфо", "Формат", "Разделы", "Режим проверки", "Модуль"]]
    groups = [["Файл", "Уровень", "Код", "Кол-во мест", "Раздел", "Понятный текст", "Техническое описание", "Правило", "Блок", "Источник"]]
    details = [["Файл", "Уровень", "Код проверки", "№ места", "ФИО", "СНИЛС", "Объект", "Путь в XML", "Текущее значение", "Ожидаемое значение", "Что исправить", "Правило", "Блок проверки", "Код результата", "Источник"]]
    for res in results:
        meta = res.get("metadata", {}) if isinstance(res, dict) else {}
        summ = res.get("summary", {}) if isinstance(res, dict) else {}
        file_name = meta.get("fileName", "")
        summary.append([file_name, summ.get("verdict", ""), summ.get("errors", 0), summ.get("warnings", 0), summ.get("info", 0), meta.get("formatName", meta.get("format", "")), ", ".join(meta.get("sections", []) or []), meta.get("checkerMode", ""), meta.get("checkerModule", "")])
        issues = res.get("issues", []) or []
        if issue_index is not None and isinstance(issue_index, int) and 0 <= issue_index < len(issues):
            selected = [(issue_index, issues[issue_index])]
        else:
            selected = list(enumerate(issues))
        for idx, issue in selected:
            groups.append([file_name, _severity_ru(issue.get("severity", "")), issue.get("code", ""), issue.get("occurrences", len(issue.get("details") or []) or 1), issue.get("section", ""), issue.get("human_message", "") or issue.get("message", ""), issue.get("message", ""), issue.get("rule", ""), issue.get("block", ""), issue.get("source", "")])
            details.extend(_detail_rows_for_issue(res, issue, file_name))
    return summary, groups, details


def result_to_xlsx_bytes(results_input: Any, issue_index: Optional[int] = None) -> bytes:
    summary, groups, details = _result_to_workbook_rows(results_input, issue_index)
    sheets = [("Сводка", summary, [32, 14, 10, 16, 10, 34, 26, 24, 38]), ("Группы правил", groups, [32, 16, 24, 12, 18, 60, 60, 50, 40, 45]), ("По сотрудникам", details, [32, 16, 24, 10, 34, 18, 38, 60, 24, 28, 60, 50, 40, 14, 45])]
    content_types = ['<?xml version="1.0" encoding="UTF-8" standalone="yes"?><Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/><Default Extension="xml" ContentType="application/xml"/><Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/><Override PartName="/xl/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml"/>']
    for i in range(1, len(sheets) + 1):
        content_types.append(f'<Override PartName="/xl/worksheets/sheet{i}.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>')
    content_types.append('</Types>')
    workbook_sheets = ''.join(f'<sheet name="{_xml_escape(name)}" sheetId="{i}" r:id="rId{i}"/>' for i, (name, _, _) in enumerate(sheets, 1))
    workbook_xml = f'<?xml version="1.0" encoding="UTF-8" standalone="yes"?><workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships"><sheets>{workbook_sheets}</sheets></workbook>'
    rels = ['<?xml version="1.0" encoding="UTF-8" standalone="yes"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">']
    for i in range(1, len(sheets) + 1):
        rels.append(f'<Relationship Id="rId{i}" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet{i}.xml"/>')
    rels.append(f'<Relationship Id="rId{len(sheets)+1}" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/></Relationships>')
    root_rels = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/></Relationships>'
    bio = io.BytesIO()
    with zipfile.ZipFile(bio, 'w', compression=zipfile.ZIP_DEFLATED, compresslevel=6) as z:
        z.writestr('[Content_Types].xml', ''.join(content_types))
        z.writestr('_rels/.rels', root_rels)
        z.writestr('xl/workbook.xml', workbook_xml)
        z.writestr('xl/_rels/workbook.xml.rels', ''.join(rels))
        z.writestr('xl/styles.xml', _xlsx_styles_xml())
        for i, (_, rows, widths) in enumerate(sheets, 1):
            z.writestr(f'xl/worksheets/sheet{i}.xml', _xlsx_sheet_xml(rows, widths=widths, freeze_header=True))
    return bio.getvalue()



def _cents_to_ru_money(value: Any) -> str:
    try:
        cents = int(round(float(value)))
    except Exception:
        cents = 0
    sign = "-" if cents < 0 else ""
    cents = abs(cents)
    rub, kop = divmod(cents, 100)
    rub_s = f"{rub:,}".replace(",", " ")
    return f"{sign}{rub_s},{kop:02d}"


def reestr_svod_to_xlsx_bytes(rows_input: Any) -> bytes:
    """Build a real XLSX for the registry-vs-full-summary reconciliation export."""
    rows: List[List[Any]] = [["Физ лицо", "Полный свод", "Реестр", "Сумма расхождения"]]
    if isinstance(rows_input, list):
        for item in rows_input:
            if not isinstance(item, dict):
                continue
            name = _excel_safe_text(item.get("name", ""))
            rows.append([
                name,
                _cents_to_ru_money(item.get("full", 0)),
                _cents_to_ru_money(item.get("registry", 0)),
                _cents_to_ru_money(item.get("diff", 0)),
            ])
    if len(rows) == 1:
        rows.append(["Расхождений нет", "", "", ""])

    sheets = [("Сверка", rows, [42, 18, 18, 22])]
    content_types = ['<?xml version="1.0" encoding="UTF-8" standalone="yes"?><Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/><Default Extension="xml" ContentType="application/xml"/><Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/><Override PartName="/xl/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml"/>']
    for i in range(1, len(sheets) + 1):
        content_types.append(f'<Override PartName="/xl/worksheets/sheet{i}.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>')
    content_types.append('</Types>')
    workbook_sheets = ''.join(f'<sheet name="{_xml_escape(name)}" sheetId="{i}" r:id="rId{i}"/>' for i, (name, _, _) in enumerate(sheets, 1))
    workbook_xml = f'<?xml version="1.0" encoding="UTF-8" standalone="yes"?><workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships"><sheets>{workbook_sheets}</sheets></workbook>'
    rels = ['<?xml version="1.0" encoding="UTF-8" standalone="yes"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">']
    for i in range(1, len(sheets) + 1):
        rels.append(f'<Relationship Id="rId{i}" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet{i}.xml"/>')
    rels.append(f'<Relationship Id="rId{len(sheets)+1}" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/></Relationships>')
    root_rels = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/></Relationships>'
    bio = io.BytesIO()
    with zipfile.ZipFile(bio, 'w', compression=zipfile.ZIP_DEFLATED, compresslevel=6) as z:
        z.writestr('[Content_Types].xml', ''.join(content_types))
        z.writestr('_rels/.rels', root_rels)
        z.writestr('xl/workbook.xml', workbook_xml)
        z.writestr('xl/_rels/workbook.xml.rels', ''.join(rels))
        z.writestr('xl/styles.xml', _xlsx_styles_xml())
        for i, (_, sheet_rows, widths) in enumerate(sheets, 1):
            z.writestr(f'xl/worksheets/sheet{i}.xml', _xlsx_sheet_xml(sheet_rows, widths=widths, freeze_header=True))
    return bio.getvalue()


def only_digits(value: str) -> str:
    return re.sub(r"\D", "", value or "")


def parse_date_silent(value: str) -> Optional[date]:
    if not value or not re.fullmatch(r"\d{4}-\d{2}-\d{2}", value):
        return None
    try:
        return date.fromisoformat(value)
    except ValueError:
        return None


def as_int(value: str) -> Optional[int]:
    try:
        return int(value) if value not in (None, "") else None
    except ValueError:
        return None


def dec(value: str) -> Optional[Decimal]:
    if value is None or str(value).strip() == "":
        return None
    try:
        return Decimal(str(value).replace(",", ".").strip())
    except InvalidOperation:
        return None


def quantize2(v: Decimal) -> Decimal:
    return v.quantize(Decimal("0.01"), rounding=ROUND_HALF_UP)


def is_uuid(value: str) -> bool:
    return bool(re.fullmatch(r"[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}", value or ""))


def normalize_rule_name(rule: str) -> str:
    mapping = {
        "КодВФпоОКЗ": "код ОКЗ",
        "КодВФ": "код выполняемой функции",
        "ФИО": "ФИО",
        "СНИЛС": "СНИЛС",
        "ИНН": "ИНН",
        "ОКВЭД": "ОКВЭД",
        "Код по ОКВЭД": "ОКВЭД",
        "КоличСпецЧ": "количество специальных часов",
        "Итого": "итого",
        "УЗиЗП": "УЗиЗП",
        "КоррОтмПериод": "корректируемый/отменяемый период",
    }
    return mapping.get(rule, rule or "проверяемое поле")


def check_snils(digits: str) -> bool:
    if len(digits) != 11:
        return False
    body = digits[:9]
    control = int(digits[9:])
    s = sum(int(body[i]) * (9 - i) for i in range(9))
    if s < 100:
        expected = s
    elif s in (100, 101):
        expected = 0
    else:
        expected = s % 101
        if expected == 100:
            expected = 0
    return control == expected


def check_inn(digits: str) -> bool:
    if len(digits) == 10:
        weights = [2, 4, 10, 3, 5, 9, 4, 6, 8]
        n = sum(int(digits[i]) * weights[i] for i in range(9))
        return (n % 11) % 10 == int(digits[9])
    if len(digits) == 12:
        w11 = [7, 2, 4, 10, 3, 5, 9, 4, 6, 8]
        w12 = [3, 7, 2, 4, 10, 3, 5, 9, 4, 6, 8]
        n11 = (sum(int(digits[i]) * w11[i] for i in range(10)) % 11) % 10
        n12 = (sum(int(digits[i]) * w12[i] for i in range(11)) % 11) % 10
        return n11 == int(digits[10]) and n12 == int(digits[11])
    return False


if __name__ == "__main__":
    import argparse
    ap = argparse.ArgumentParser(description="Проверка XML ЕФС-1 2022/2024/2026")
    ap.add_argument("xml", help="Путь к XML")
    ap.add_argument("--csv", help="Сохранить протокол в CSV")
    args = ap.parse_args()
    with open(args.xml, "r", encoding="utf-8-sig") as f:
        res = validate_xml(f.read(), args.xml)
    print(json.dumps(res, ensure_ascii=False, indent=2))
    if args.csv:
        with open(args.csv, "w", encoding="utf-8-sig", newline="") as f:
            f.write(result_to_csv(res))

# ---------------------------------------------------------------------------
# v6: universal official POPD bridge for all bundled formats
# ---------------------------------------------------------------------------
# Для форматов, которые есть в приложенном архиве ПО ПД, программа не пытается
# заново имитировать XQuery. Она запускает оригинальный проверочный модуль из
# папки official_checker и парсит его УПП-протокол. Это дает совпадение с теми
# ФЛК/XSD, которые есть в архиве. Для ЕФС-1 2026, где официальных XSD/XQuery в архиве
# нет, используется адаптированный Python-валидатор выше.

import os as _os
import platform as _platform
import shutil as _shutil
import subprocess as _subprocess
import tempfile as _tempfile
from pathlib import Path as _Path

_EFS_2026_FORMAT = "http://пф.рф/ЕФС-1/2026-01-01"
_EFS_OFFICIAL_FORMATS = {
    "http://пф.рф/ЕФС-1/2022-09-22",
    "http://пф.рф/ЕФС-1/2024-01-01",
}


def _quick_xml_info(xml_text: str, filename: str = "") -> Dict[str, Any]:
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


def _local_static(tag: str) -> str:
    return tag.split("}", 1)[-1] if "}" in tag else tag


def _detect_root_ns(xml_text: str) -> str:
    try:
        root = ET.fromstring(xml_text.encode("utf-8"))
    except Exception:
        return ""
    if root.tag.startswith("{"):
        return root.tag[1:].split("}", 1)[0]
    return ""


def _official_checker_dir() -> _Path:
    return _Path(__file__).resolve().parent / "official_checker"


def _official_available() -> bool:
    d = _official_checker_dir()
    return (d / "lib" / "chexqdp-1.0.jar").exists() and (d / "data" / "config.xml").exists()


def _java_command(checker: _Path) -> List[str]:
    """Возвращает команду Java для Windows и для тестового Linux-окружения."""
    if _platform.system().lower().startswith("win"):
        java_exe = checker / "jre" / "bin" / "java.exe"
        if java_exe.exists():
            return [str(java_exe)]
        env_java = _os.environ.get("JAVA_EXE") or _os.environ.get("EFS1_JAVA_EXE")
        if env_java and _Path(env_java).exists():
            return [env_java]
        candidates = []
        for base in [_os.environ.get("ProgramFiles"), _os.environ.get("ProgramFiles(x86)"), _os.environ.get("LocalAppData")]:
            if not base:
                continue
            for pattern in ["Eclipse Adoptium/*/bin/java.exe", "Eclipse Foundation/*/bin/java.exe", "Java/*/bin/java.exe", "Programs/Eclipse Adoptium/*/bin/java.exe", "Programs/Java/*/bin/java.exe"]:
                candidates.extend(_Path(base).glob(pattern))
        for c in sorted(candidates, reverse=True):
            if c.exists():
                return [str(c)]
        return ["java"]
    # На Linux в среде разработки запускаем jar через установленную Java 17,
    # добавляя JAXB/JavaFX из вложенного JRE8. Пользователю Windows это не нужно.
    cp_rt = checker / "jre" / "lib" / "rt.jar"
    cp_jfx = checker / "jre" / "lib" / "ext" / "jfxrt.jar"
    return [
        "java",
        "--add-opens", "java.base/java.lang=ALL-UNNAMED",
        f"-Xbootclasspath/a:{cp_rt}:{cp_jfx}",
        "-Dfile.encoding=UTF-8",
    ]


def _run_official_checker(xml_text: str, filename: str) -> Optional[Dict[str, Any]]:
    if not _official_available():
        return None
    checker = _official_checker_dir()
    work = _Path(_tempfile.mkdtemp(prefix="rh_official_popd_"))
    out_dir = work / "protocol"
    out_dir.mkdir(parents=True, exist_ok=True)
    safe_name = filename or "uploaded.xml"
    safe_name = safe_name.replace("/", "_").replace("\\", "_")
    if not safe_name.lower().endswith(".xml"):
        safe_name += ".xml"
    xml_path = work / safe_name
    xml_path.write_text(xml_text, encoding="utf-8")
    try:
        cmd = _java_command(checker) + [
            "-Djava.io.tmpdir=tmp",
            "-jar", str(checker / "lib" / "chexqdp-1.0.jar"),
            "-c",
            "-x",
            "-s", str(xml_path),
            "-o", str(out_dir),
            "-m", str(out_dir),
            "-a", "data",
        ]
        proc = _subprocess.run(
            cmd,
            cwd=str(checker),
            text=True,
            encoding="utf-8",
            errors="replace",
            stdout=_subprocess.PIPE,
            stderr=_subprocess.PIPE,
            timeout=180,
        )
        protocols = sorted(out_dir.glob("*.XML"), key=lambda p: p.stat().st_size if p.exists() else 0, reverse=True)
        if not protocols:
            meta = _quick_xml_info(xml_text, filename)
            meta["checkerMode"] = "official_failed"
            msg = (proc.stdout + "\n" + proc.stderr).strip()[-4000:]
            return _fallback_with_official_error(xml_text, filename, f"Оригинальный проверочный модуль не сформировал XML-протокол. {msg}")
        result = _parse_official_protocol(protocols[0], xml_text, filename)
        result.setdefault("metadata", {})["officialProtocolXml"] = protocols[0].name
        result.setdefault("metadata", {})["checkerMode"] = "official_popd_all_forms"
        if proc.returncode not in (0, 1, 2, 3):
            result.setdefault("issues", []).append({
                "severity": "info",
                "code": "OFFICIAL-RUN",
                "section": "Служебное",
                "rule": "Запуск оригинального модуля ПО ПД",
                "message": f"Оригинальный модуль завершился с кодом {proc.returncode}",
                "human_message": "Проверка выполнена, но оригинальный модуль вернул нестандартный код завершения. Проверьте подробный протокол.",
                "path": "",
                "obj": "",
                "value": (proc.stdout + "\n" + proc.stderr).strip()[-1000:],
                "expected": "",
                "source": "official_checker/lib/chexqdp-1.0.jar",
            })
        return result
    except Exception as exc:
        return _fallback_with_official_error(xml_text, filename, f"Оригинальный проверочный модуль не запустился: {exc}")
    finally:
        # Протокол уже распарсен и возвращен в JSON. Временные файлы удаляем.
        try:
            _shutil.rmtree(work, ignore_errors=True)
        except Exception:
            pass


def _is_efs_document(xml_text: str) -> bool:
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
    res.setdefault("metadata", {})["checkerMode"] = "custom_fallback_after_official_error"
    res.setdefault("issues", []).insert(0, {
        "severity": "warning",
        "code": "OFFICIAL-001",
        "section": "Служебное",
        "rule": "Оригинальный модуль ПО ПД",
        "message": msg,
        "human_message": "Не удалось выполнить встроенный оригинальный модуль ПО ПД; показан резервный протокол Python-валидатора.",
        "path": "",
        "obj": "",
        "value": "",
        "expected": "",
        "source": "official_checker",
    })
    # Пересчитываем summary, потому что добавили предупреждение.
    errors = sum(1 for i in res.get("issues", []) if i.get("severity") == "error")
    warnings = sum(1 for i in res.get("issues", []) if i.get("severity") == "warning")
    info = sum(1 for i in res.get("issues", []) if i.get("severity") == "info")
    res["summary"] = {
        "verdict": "Принят" if errors == 0 else "Не принят",
        "errors": errors,
        "warnings": warnings,
        "info": info,
        "total": len(res.get("issues", [])),
        "checkedAt": datetime.now().isoformat(timespec="seconds"),
    }
    return res


def _parse_official_protocol(protocol_path: _Path, xml_text: str, filename: str) -> Dict[str, Any]:
    tree = ET.parse(str(protocol_path))
    root = tree.getroot()
    meta = _quick_xml_info(xml_text, filename)
    meta["checkerMode"] = "official_popd_all_forms"
    module = ""
    for e in root.iter():
        if _local_static(e.tag) == "ПроверочныйМодуль":
            module = e.attrib.get("Наименование", "")
            break
    meta["checkerModule"] = module
    issues: List[Dict[str, Any]] = []
    grouped_counts = {"error": 0, "warning": 0, "info": 0}
    for block in root.iter():
        if _local_static(block.tag) != "БлокПроверок":
            continue
        block_name = block.attrib.get("Название", "") or "Блок проверок"
        for check in list(block):
            if _local_static(check.tag) != "Проверка":
                continue
            code = check.attrib.get("ID", "") or "ПОПД"
            desc = _child_text_any(check, "ОписаниеПроверки")
            result_code = _child_text_any(check, "КодРезультата")
            severity = "error" if result_code in {"30", "40", "50"} else "warning" if result_code == "20" else "info"
            err_nodes = []
            for x in check.iter():
                if _local_static(x.tag) == "Ошибка":
                    err_nodes.append(x)
            if not err_nodes:
                continue
            grouped_counts[severity] = grouped_counts.get(severity, 0) + 1
            all_details = [_official_error_to_example(n) for n in err_nodes]
            for detail_no, detail in enumerate(all_details, 1):
                detail["n"] = detail_no
                detail["fio"] = _person_from_obj_value(detail.get("obj", ""))
                detail["snils"] = _snils_from_obj_value(detail.get("obj", ""))
            examples = all_details[:8]
            first = examples[0] if examples else {}
            people = []
            for ex in examples:
                obj = ex.get("obj", "")
                person = _person_from_obj_value(obj)
                if person and person not in people:
                    people.append(person)
            value_lines = [f"Найдено мест: {len(err_nodes)}"]
            if examples:
                value_lines.append("Первые места: " + "; ".join(_format_example(ex) for ex in examples[:5]))
            issue = {
                "severity": severity,
                "code": code,
                "section": _section_from_block(block_name, code),
                "rule": desc or code,
                "message": desc or "Нарушено правило ПО ПД",
                "human_message": _official_human_message(code, desc, len(err_nodes), people, severity),
                "path": first.get("path", ""),
                "obj": first.get("obj", ""),
                "value": "\n".join(value_lines),
                "expected": first.get("expected", ""),
                "source": "Оригинальный модуль ПО ПД: " + (module or "official_checker"),
                "occurrences": len(err_nodes),
                "resultCode": result_code,
                "block": block_name,
                "details": all_details,
            }
            issues.append(issue)
    errors = grouped_counts.get("error", 0)
    warnings = grouped_counts.get("warning", 0)
    info = grouped_counts.get("info", 0)
    return {
        "summary": {
            "verdict": "Принят" if errors == 0 else "Не принят",
            "errors": errors,
            "warnings": warnings,
            "info": info,
            "total": len(issues),
            "checkedAt": datetime.now().isoformat(timespec="seconds"),
        },
        "metadata": meta,
        "issues": issues,
    }


def _child_text_any(node: ET.Element, local_name: str) -> str:
    for ch in list(node):
        if _local_static(ch.tag) == local_name:
            return "".join(ch.itertext()).strip()
    return ""


def _official_error_to_example(node: ET.Element) -> Dict[str, str]:
    path = _child_text_any(node, "ПутьДоЭлемента")
    expected = _child_text_any(node, "ОжидаемоеЗначение")
    obj = ""
    for obj_node in node.iter():
        if _local_static(obj_node.tag) == "Объект":
            name = _child_text_any(obj_node, "Наименование")
            val = _child_text_any(obj_node, "Значение")
            obj = f"{name}: {val}" if name else val
            break
    return {"path": path, "expected": expected, "obj": obj}


def _format_example(ex: Dict[str, str]) -> str:
    obj = ex.get("obj") or ""
    path = ex.get("path") or ""
    if obj and path:
        return f"{obj} ({path})"
    return obj or path or "место не указано"


def _person_from_obj_value(obj: str) -> str:
    if not obj:
        return ""
    # Формат ПО ПД: "СНИЛС, ФИО: 129-..., Иванов Иван Иванович"
    tail = obj.split(":", 1)[-1].strip()
    parts = [p.strip() for p in tail.split(",") if p.strip()]
    return parts[-1] if len(parts) >= 2 else tail


def _section_from_block(block: str, code: str) -> str:
    text = (block + " " + code)
    section = _official_section_from_text(text, default="")
    if section:
        return section
    low = text.lower()
    if "зл" in low or "застрах" in low:
        return "Застрахованные лица"
    return "Общие"


def _official_human_message(code: str, desc: str, count: int, people: List[str], severity: str) -> str:
    sample = ""
    if people:
        if len(people) == 1:
            sample = f" Первое ЗЛ: {people[0]}."
        else:
            sample = " Первые ЗЛ: " + "; ".join(people[:3]) + ("..." if len(people) > 3 else "") + "."
    n = f"Найдено мест: {count}." if count > 1 else "Найдено одно место."
    if code == "ВС.ЕФС-СЗПГос.1.13":
        return f"Неверно заполнены элементы «Код» и/или «Значение» в блоке УЗиЗП/СоУЗ. Для медицинской организации с OID указываются значения по справочнику, для остальных случаев — 0/0. {n}{sample}"
    if code == "ВС.ЕФС-СЗПГос.1.12":
        return f"Сумма по коду выплаты ОВ-04 вне расчетного диапазона по формуле от штатной единицы, размера ФЧ и рабочего времени. {n}{sample}"
    if code.endswith(".1.3") and "СЗПГос" in code:
        return f"Период работы в СЗПГос не входит в отчетный период. {n}{sample}"
    if "КодВФпоОКЗ" in desc or "ОКЗ" in desc:
        return f"Не заполнен или неверно заполнен код ОКЗ. {n}{sample}"
    if "СНИЛС" in desc:
        return f"Некорректно заполнен СНИЛС. {n}{sample}"
    if "ФИО" in desc:
        return f"Некорректно заполнено ФИО. {n}{sample}"
    if "дубликат" in desc.lower() or "не должен повтор" in desc.lower():
        return f"Найден дубль по правилу ПО ПД. {n}{sample}"
    if "не может быть позже" in desc.lower() or "не должна быть позже" in desc.lower():
        return f"Неверная дата: дата позже допустимой. {n}{sample}"
    if desc:
        prefix = "Ошибка" if severity == "error" else "Предупреждение" if severity == "warning" else "Информация"
        short = re.sub(r"\s+", " ", desc).strip()
        if len(short) > 260:
            short = short[:257].rstrip() + "..."
        return f"{prefix} по правилу ПО ПД: {short} {n}{sample}"
    return f"Нарушено правило {code}. {n}{sample}"


# Переопределяем публичную функцию validate_xml: для всех форм, которые знает
# bundled ПО ПД, сначала запускается официальный модуль. Для ЕФС-1 2026
# остается адаптированный Python-валидатор.
def validate_xml(xml_text: str, filename: str = "") -> Dict[str, Any]:  # type: ignore[override]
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
