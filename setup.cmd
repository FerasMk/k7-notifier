@echo off
cd /d "%~dp0"
if exist "%~dp0install_quiet.vbs" (
  start "" wscript.exe "%~dp0install_quiet.vbs"
) else (
  powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0install.ps1"
)
