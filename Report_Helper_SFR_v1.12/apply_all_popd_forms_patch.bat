@echo off
setlocal
cd /d "%~dp0"
python patch_all_popd_forms.py
if errorlevel 1 (
  echo.
  echo Patch failed.
  pause
  exit /b 1
)
echo.
echo DONE. Restart Report Helper and press Ctrl+F5 in the browser.
pause
