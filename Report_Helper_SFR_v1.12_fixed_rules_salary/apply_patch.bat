@echo off
setlocal
cd /d "%~dp0"
python patch_rules_salary_v1_12.py
if errorlevel 1 (
  echo Patch failed.
) else (
  echo Patch finished.
)
pause
