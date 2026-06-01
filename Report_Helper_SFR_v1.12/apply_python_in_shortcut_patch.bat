@echo off
setlocal EnableExtensions
cd /d "%~dp0"
title Apply Report Helper Python in shortcut patch

if not exist "server.py" (
    echo ERROR: server.py was not found.
    echo Unpack this patch into the main Report Helper folder and run again.
    echo.
    pause
    exit /b 2
)

if not exist "START.bat" (
    echo ERROR: START.bat was not found.
    echo Unpack this patch into the main Report Helper folder and run again.
    echo.
    pause
    exit /b 3
)

if not exist "CREATE_DESKTOP_SHORTCUT.bat" (
    echo ERROR: CREATE_DESKTOP_SHORTCUT.bat was not found.
    echo Unpack this patch into the main Report Helper folder and run again.
    echo.
    pause
    exit /b 4
)

if not exist "_patch_python_in_shortcut\START.bat" (
    echo ERROR: Patch files were not found.
    echo.
    pause
    exit /b 5
)

if not exist "backup_before_python_in_shortcut" mkdir "backup_before_python_in_shortcut" >nul 2>nul
copy /y "START.bat" "backup_before_python_in_shortcut\START.bat" >nul
copy /y "CREATE_DESKTOP_SHORTCUT.bat" "backup_before_python_in_shortcut\CREATE_DESKTOP_SHORTCUT.bat" >nul
if exist "install_python_if_missing.ps1" copy /y "install_python_if_missing.ps1" "backup_before_python_in_shortcut\install_python_if_missing.ps1" >nul

copy /y "_patch_python_in_shortcut\START.bat" "START.bat" >nul
copy /y "_patch_python_in_shortcut\CREATE_DESKTOP_SHORTCUT.bat" "CREATE_DESKTOP_SHORTCUT.bat" >nul
copy /y "_patch_python_in_shortcut\install_python_if_missing.ps1" "install_python_if_missing.ps1" >nul

if errorlevel 1 (
    echo ERROR: Patch was not applied.
    echo.
    pause
    exit /b 1
)

echo.
echo DONE: Python auto-install was moved to CREATE_DESKTOP_SHORTCUT.bat.
echo START.bat was restored to normal launch mode.
echo Backup saved to: backup_before_python_in_shortcut
echo.
echo Next step:
echo Run CREATE_DESKTOP_SHORTCUT.bat once.
echo - If Python 3.10+ exists, it creates the desktop shortcut.
echo - If Python is missing, it downloads and installs Python first.
echo.
pause
exit /b 0
