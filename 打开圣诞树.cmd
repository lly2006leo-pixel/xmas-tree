@echo off
setlocal
cd /d "%~dp0"

set "URL=http://127.0.0.1:8848/?hands=1"
set "CHROME=C:\Program Files\Google\Chrome\Application\chrome.exe"

echo ============================================================
echo   3D Christmas Tree  (gesture edition)
echo   Local server : http://127.0.0.1:8848/
echo   A minimized window runs the server - close it to stop.
echo ============================================================

start "" /min node "%~dp0server.mjs"
timeout /t 2 >nul

if exist "%CHROME%" (
  start "" "%CHROME%" "%URL%"
) else (
  start "" "%URL%"
)

echo.
echo Browser opened. If the page is blank, wait 2 seconds and refresh.
echo Press any key to close THIS window (the server keeps running).
pause >nul