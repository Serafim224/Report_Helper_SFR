@echo off
setlocal EnableExtensions
cd /d "%~dp0"
title Build Report Helper ZIP

set "OUT=Report_Helper_SFR_v1_12.zip"
if exist "%OUT%" del /f /q "%OUT%" >nul 2>nul

powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Stop'; $root=(Get-Location).Path; $out=Join-Path $root '%OUT%'; $skip=@('%OUT%'); $items=Get-ChildItem -Force $root | Where-Object { $skip -notcontains $_.Name -and $_.Name -notlike '*.rar' -and $_.Name -notlike '*.zip' -and $_.Name -notlike '*.7z' -and $_.Name -ne '__pycache__' -and $_.Name -notlike 'index.html.bak*' -and $_.Name -notlike 'apply_patch_*' -and $_.Name -notlike 'patch_*' }; Compress-Archive -Path $items.FullName -DestinationPath $out -Force"

if errorlevel 1 (
  echo ERROR: archive was not created.
  pause
  exit /b 1
)

echo DONE: %OUT% created.
pause
exit /b 0
