# -*- coding: utf-8 -*-
from __future__ import annotations

import shutil
import sys
import zipfile
from datetime import datetime
from pathlib import Path

PATCH_NAME = "RH_RULES_SALARY_V1_12_FIX"
FILES = ["validation_rules.py", "salary_transfer.py", "server.py", "index.html"]


def find_project_root(start: Path) -> Path:
    candidates = [start, start.parent]
    candidates += [p for p in start.iterdir() if p.is_dir()] if start.exists() else []
    for p in candidates:
        if (p / "server.py").exists() and (p / "index.html").exists():
            return p
    raise RuntimeError("Project root not found. Put this patch into the Report_Helper_SFR_v1.12 folder and run again.")


def backup(root: Path, files: list[str]) -> Path:
    out = root / f"backup_before_{PATCH_NAME}_{datetime.now().strftime('%Y%m%d_%H%M%S')}.zip"
    with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
        for name in files:
            path = root / name
            if path.exists():
                z.write(path, name)
    return out


def main() -> int:
    patch_dir = Path(__file__).resolve().parent
    source_dir = patch_dir / "patched_files"
    root = find_project_root(patch_dir)
    missing = [name for name in FILES if not (source_dir / name).exists()]
    if missing:
        raise RuntimeError("Missing patched files: " + ", ".join(missing))

    bkp = backup(root, FILES)
    print("Backup created:", bkp.name)

    for name in FILES:
        shutil.copy2(source_dir / name, root / name)
        print("Updated:", name)

    pycache = root / "__pycache__"
    if pycache.exists():
        shutil.rmtree(pycache, ignore_errors=True)
        print("Removed stale __pycache__")

    print("Done. Restart START.bat and refresh the browser with Ctrl+F5.")
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except Exception as exc:
        print("ERROR:", exc)
        raise SystemExit(1)
