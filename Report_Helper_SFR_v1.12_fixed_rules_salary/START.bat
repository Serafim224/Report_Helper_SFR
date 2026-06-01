@echo off
setlocal EnableExtensions
cd /d "%~dp0"
title Report Helper

if not exist "%~dp0server.py" (
    echo ERROR: server.py was not found.
    echo Put this START.bat into the unpacked Report Helper folder.
    echo.
    pause
    exit /b 2
)

call :FindPython
if not defined PYTHON_RUN (
    echo ERROR: Python 3.10 or newer was not found.
    echo Install Python 3.10 or newer and enable "Add Python to PATH".
    echo Download: https://www.python.org/downloads/
    echo.
    start "" "https://www.python.org/downloads/"
    pause
    exit /b 1
)

if exist "%~dp0official_checker\jre\bin\java.exe" (
    set "EFS1_JAVA_EXE=%~dp0official_checker\jre\bin\java.exe"
)

set "HOST=127.0.0.1"
set "PORT=8080"
set "RH_URL=http://127.0.0.1:8080"

echo ============================================================
echo Report Helper
echo Folder: %CD%
echo Python command: %PYTHON_RUN%
if defined EFS1_JAVA_EXE echo Java: "%EFS1_JAVA_EXE%"
echo.
echo Starting local site...
echo Browser address:
echo   %RH_URL%
echo ============================================================
echo.

rem Auto-open browser without PowerShell. PowerShell can be blocked by Windows policy.
start "" cmd.exe /c "timeout /t 3 /nobreak >nul & explorer.exe %RH_URL%"

%PYTHON_RUN% "%~dp0server.py" --no-open
set "RUN_CODE=%ERRORLEVEL%"

echo.
echo Report Helper stopped. Exit code: %RUN_CODE%
echo.
pause
exit /b %RUN_CODE%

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
