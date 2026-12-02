@echo off
chcp 65001 >nul
for /f "tokens=5" %%p in ('netstat -ano ^| findstr ":7777 " ^| findstr LISTENING') do taskkill /f /pid %%p >nul 2>&1
echo K7 NOTIFIER stopped.
echo.
pause
