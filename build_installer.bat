@echo off
chcp 65001 >nul
cd /d "%~dp0"
where node >nul 2>&1
if errorlevel 1 (
  echo Node.js is needed to build the installer. Install it from nodejs.org, then run this again.
  pause
  exit /b 1
)
node build_installer.js
echo.
pause
