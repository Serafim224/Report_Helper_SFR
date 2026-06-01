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

if not exist "%~dp0Report_Helper_Symbol.ico" (
    echo ERROR: Report_Helper_Symbol.ico was not found.
    echo Put the icon file into the same folder and run this BAT again.
    echo.
    pause
    exit /b 3
)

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
