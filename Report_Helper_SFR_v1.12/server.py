from __future__ import annotations

import json
import os
import socket
import sys
import threading
import time
import webbrowser
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import quote, urlparse

from efs1_converter import convert_xml
from efs1_validator import reestr_svod_to_xlsx_bytes, result_to_csv, result_to_xlsx_bytes, validate_xml
from validation_rules import get_validation_rules
from salary_transfer import transfer_salary

BASE_DIR = Path(__file__).resolve().parent
MAX_BODY = int(os.environ.get("RH_MAX_BODY", os.environ.get("EFS1_MAX_BODY", 120 * 1024 * 1024)))


def _official_available() -> bool:
    checker = BASE_DIR / "official_checker"
    return (checker / "lib" / "chexqdp-1.0.jar").exists() and (checker / "data" / "config.xml").exists()


class ReportHelperHandler(SimpleHTTPRequestHandler):
    server_version = "ReportHelperSFR/1.12"

    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=str(BASE_DIR), **kwargs)

    def log_message(self, format, *args):  # noqa: A002
        print("[%s] %s" % (self.log_date_time_string(), format % args))

    def _json(self, status: int, payload: dict):
        data = json.dumps(payload, ensure_ascii=False).encode("utf-8")
        self.send_response(status)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(data)))
        self.send_header("Cache-Control", "no-store, no-cache, must-revalidate, max-age=0")
        self.send_header("Pragma", "no-cache")
        self.send_header("Access-Control-Allow-Origin", "*")
        self.send_header("Access-Control-Allow-Methods", "GET, POST, OPTIONS")
        self.send_header("Access-Control-Allow-Headers", "Content-Type")
        self.end_headers()
        self.wfile.write(data)

    def _download(self, content_type: str, filename: str, data: bytes):
        safe = str(filename or "download").replace('"', "").replace("\r", "").replace("\n", "")
        self.send_response(200)
        self.send_header("Content-Type", content_type)
        self.send_header("Content-Disposition", "attachment; filename*=UTF-8''" + quote(safe))
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)

    def do_OPTIONS(self):
        self._json(200, {"ok": True})

    def do_GET(self):
        path = urlparse(self.path).path
        if path == "/health":
            return self._json(200, {
                "ok": True,
                "service": "Report Helper SFR",
                "officialChecker": _official_available(),
                "maxBody": MAX_BODY,
            })
        if path == "/api/rules":
            return self._json(200, get_validation_rules(str(BASE_DIR)))
        if path == "/api/system":
            rules = get_validation_rules(str(BASE_DIR)).get("counts", {})
            return self._json(200, {
                "ok": True,
                "name": "Report Helper",
                "version": "1.12",
                "officialChecker": _official_available(),
                "rules": rules,
                "maxBody": MAX_BODY,
            })
        if path == "/":
            self.path = "/index.html"
        return super().do_GET()

    def _read_payload(self) -> tuple[dict | None, str | None]:
        length = int(self.headers.get("Content-Length", "0") or "0")
        if length > MAX_BODY:
            return None, f"Слишком большой запрос. Максимум {MAX_BODY} байт"
        raw = self.rfile.read(length)
        try:
            payload = json.loads(raw.decode("utf-8-sig")) if raw else {}
            if not isinstance(payload, dict):
                return None, "JSON должен быть объектом"
            return payload, None
        except Exception as exc:
            return None, f"Некорректный JSON: {exc}"

    def do_POST(self):
        path = urlparse(self.path).path
        if path not in {"/api/validate", "/api/export-csv", "/api/export-xlsx", "/api/export-reestr-svod-xlsx", "/api/convert", "/api/salary-transfer"}:
            return self._json(404, {"error": "Not found"})

        payload, error = self._read_payload()
        if error:
            return self._json(413 if "Слишком большой" in error else 400, {"error": error})
        assert payload is not None

        filename = str(payload.get("filename") or "uploaded.xml")


        if path == "/api/salary-transfer":
            content = payload.get("content")
            if not isinstance(content, str) or not content.strip():
                return self._json(400, {"error": "Поле content должно содержать XML"})
            result = transfer_salary(content, filename=filename)
            if result.get("ok") and payload.get("validate"):
                try:
                    result["validation"] = validate_xml(str(result.get("converted") or ""), filename=str(result.get("downloadName") or filename))
                except Exception as exc:
                    result["validationError"] = str(exc)
            return self._json(200 if result.get("ok") else 400, result)

        if path == "/api/export-reestr-svod-xlsx":
            rows = payload.get("rows")
            if not isinstance(rows, list):
                return self._json(400, {"error": "Для выгрузки сверки передайте rows: []"})
            data = reestr_svod_to_xlsx_bytes(rows)
            download_name = str(payload.get("downloadName") or "sverka_reestra_s_polnym_svodom.xlsx")
            if not download_name.lower().endswith(".xlsx"):
                download_name += ".xlsx"
            return self._download(
                "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
                download_name,
                data,
            )

        if path == "/api/export-xlsx":
            result_payload = payload.get("result", payload.get("results"))
            if result_payload is None:
                content = payload.get("content")
                if not isinstance(content, str) or not content.strip():
                    return self._json(400, {"error": "Для выгрузки Excel передайте result/results или XML в поле content"})
                result_payload = validate_xml(content, filename=filename)
            issue_index = payload.get("issueIndex")
            try:
                issue_index = int(issue_index) if issue_index is not None else None
            except Exception:
                issue_index = None
            data = result_to_xlsx_bytes(result_payload, issue_index=issue_index)
            download_name = payload.get("downloadName") or f"{filename}.protocol.xlsx"
            return self._download(
                "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
                str(download_name),
                data,
            )

        if path == "/api/convert":
            content = payload.get("content")
            if not isinstance(content, str) or not content.strip():
                return self._json(400, {"error": "Поле content должно содержать XML"})
            result = convert_xml(content, filename=filename, target=str(payload.get("target") or "2024"))
            if result.get("ok") and payload.get("validate"):
                try:
                    result["validation"] = validate_xml(str(result.get("converted") or ""), filename=str(result.get("downloadName") or filename))
                except Exception as exc:
                    result["validationError"] = str(exc)
            return self._json(200 if result.get("ok") else 400, result)

        content = payload.get("content")
        if not isinstance(content, str) or not content.strip():
            return self._json(400, {"error": "Поле content должно содержать XML"})

        result = validate_xml(content, filename=filename)
        if path == "/api/export-csv":
            csv_text = result_to_csv(result)
            return self._download("text/csv; charset=utf-8", f"{filename}.protocol.csv", csv_text.encode("utf-8-sig"))
        self._json(200, result)


def find_free_port(start: int = 8080, host: str = "127.0.0.1") -> int:
    for port in range(start, start + 50):
        with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as sock:
            try:
                sock.bind((host, port))
                return port
            except OSError:
                continue
    raise RuntimeError("Не найден свободный порт 8080-8129")


def open_browser_later(url: str) -> None:
    def _open():
        time.sleep(0.7)
        webbrowser.open(url)

    threading.Thread(target=_open, daemon=True).start()


def main():
    host = os.environ.get("HOST", "127.0.0.1")
    requested_port = int(os.environ.get("PORT", "8080"))
    port = find_free_port(requested_port, host)
    url = f"http://{host}:{port}"
    httpd = ThreadingHTTPServer((host, port), ReportHelperHandler)
    print("=" * 70)
    print("Report Helper запущен")
    print("Локальная проверка отчетности СФР / ПО ПД")
    print(f"Откройте сайт: {url}")
    print("Чтобы остановить программу, закройте это окно или нажмите Ctrl+C")
    print("=" * 70)
    if "--no-open" not in sys.argv:
        open_browser_later(url)
    try:
        httpd.serve_forever()
    except KeyboardInterrupt:
        print("\nОстановка сервера")
    finally:
        httpd.server_close()


if __name__ == "__main__":
    main()
