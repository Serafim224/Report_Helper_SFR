@echo off
setlocal EnableExtensions
cd /d "%~dp0"
title Create Report Helper desktop shortcut

if not exist "%~dp0START.bat" (
    echo ERROR: START.bat was not found.
    echo Put this BAT file into the unpacked Report Helper folder.
    echo.
    pause
    exit /b 2
)

if not exist "%~dp0server.py" (
    echo ERROR: server.py was not found.
    echo Put this BAT file into the unpacked Report Helper folder.
    echo.
    pause
    exit /b 3
)

if not exist "%~dp0Report_Helper_Symbol.ico" (
    echo ERROR: Report_Helper_Symbol.ico was not found.
    echo Put the icon file into the same folder and run this BAT again.
    echo.
    pause
    exit /b 4
)

call :FindPython
if not defined PYTHON_RUN (
    echo Python 3.10 or newer was not found.
    echo The installer will try to download and install Python automatically.
    echo Internet connection is required.
    echo.
    call :InstallPython
    call :FindPython
)

if not defined PYTHON_RUN (
    echo ERROR: Python 3.10 or newer is still not available.
    echo Install Python manually and enable Add Python to PATH.
    echo Download: https://www.python.org/downloads/windows/
    echo.
    start "" "https://www.python.org/downloads/windows/"
    pause
    exit /b 5
)

echo Python is ready: %PYTHON_RUN%
echo.

set "RH_TARGET=%~dp0START.bat"
set "RH_WORKDIR=%~dp0"
set "RH_ICON_STORE=%AppData%\ReportHelper"
set "RH_ICON=%RH_ICON_STORE%\Report_Helper_Symbol.ico"

if not exist "%RH_ICON_STORE%" mkdir "%RH_ICON_STORE%" >nul 2>nul
copy /y "%~dp0Report_Helper_Symbol.ico" "%RH_ICON%" >nul

powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Stop'; $desktop=[Environment]::GetFolderPath('Desktop'); $lnk=Join-Path $desktop 'Report Helper.lnk'; $w=New-Object -ComObject WScript.Shell; $s=$w.CreateShortcut($lnk); $s.TargetPath=$env:RH_TARGET; $s.WorkingDirectory=$env:RH_WORKDIR; $s.IconLocation=$env:RH_ICON; $s.Description='Report Helper'; $s.WindowStyle=1; $s.Save(); Write-Host $lnk"

if errorlevel 1 (
    echo.
    echo ERROR: The shortcut was not created.
    echo.
    pause
    exit /b 1
)

echo.
echo DONE: Desktop shortcut created.
echo Shortcut name: Report Helper
echo Icon stored here:
echo %RH_ICON%
echo.
pause
exit /b 0

:InstallPython
if not exist "%~dp0install_python_if_missing.ps1" (
    echo ERROR: install_python_if_missing.ps1 was not found.
    echo.
    exit /b 1
)

powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0install_python_if_missing.ps1"
if errorlevel 1 (
    echo.
    echo ERROR: Automatic Python installation failed.
    echo.
    exit /b 1
)
exit /b 0

:FindPython
set "PYTHON_RUN="

where py >nul 2>nul
if not errorlevel 1 (
    py -3 -c "import sys; raise SystemExit(0 if sys.version_info >= (3,10) else 1)" >nul 2>nul
    if not errorlevel 1 (
        set "PYTHON_RUN=py -3"
        exit /b 0
    )
)

where python >nul 2>nul
if not errorlevel 1 (
    python -c "import sys; raise SystemExit(0 if sys.version_info >= (3,10) else 1)" >nul 2>nul
    if not errorlevel 1 (
        set "PYTHON_RUN=python"
        exit /b 0
    )
)

where python3 >nul 2>nul
if not errorlevel 1 (
    python3 -c "import sys; raise SystemExit(0 if sys.version_info >= (3,10) else 1)" >nul 2>nul
    if not errorlevel 1 (
        set "PYTHON_RUN=python3"
        exit /b 0
    )
)

for /d %%D in ("%LocalAppData%\Programs\Python\Python3*" "%ProgramFiles%\Python3*" "%ProgramFiles(x86)%\Python3*") do (
    if exist "%%~fD\python.exe" (
        "%%~fD\python.exe" -c "import sys; raise SystemExit(0 if sys.version_info >= (3,10) else 1)" >nul 2>nul
        if not errorlevel 1 (
            set "PYTHON_RUN="%%~fD\python.exe""
            exit /b 0
        )
    )
)

exit /b 0
