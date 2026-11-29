@echo off
rem ============================================================
rem  DreamCon - open the 3 wall screens full screen (machine 2)
rem  Start the server on machine 1 first, then double-click this.
rem  Close a screen: click it and press Alt+F4.
rem ============================================================

rem ---------- settings ----------
rem Machine 1's address (run  ipconfig  there: IPv4 Address). Use localhost to test on machine 1 itself.
set SERVER=192.168.1.50

rem One page per monitor. X = any point on that monitor (its middle is safest).
rem Monitors on this computer, left to right (all to the LEFT of the main screen):
rem   DISPLAY2  -3240 .. -2160    DISPLAY9  -2160 .. -1080    DISPLAY10  -1080 .. 0
set PAGE1=small
set X1=-2700
set PAGE2=medium
set X2=-1620
set PAGE3=large
set X3=-540
rem ------------------------------

set CHROME=
if exist "%ProgramFiles%\Google\Chrome\Application\chrome.exe"      set "CHROME=%ProgramFiles%\Google\Chrome\Application\chrome.exe"
if exist "%ProgramFiles(x86)%\Google\Chrome\Application\chrome.exe" set "CHROME=%ProgramFiles(x86)%\Google\Chrome\Application\chrome.exe"
if exist "%LocalAppData%\Google\Chrome\Application\chrome.exe"      set "CHROME=%LocalAppData%\Google\Chrome\Application\chrome.exe"
if "%CHROME%"=="" ( echo Could not find Google Chrome. & pause & exit /b 1 )

rem each screen gets its own small Chrome profile: that is what lets 3 full-screen windows run at once
set FLAGS=--kiosk --no-first-run --disable-session-crashed-bubble --disable-features=Translate,TranslateUI --disable-translate --lang=th --noerrdialogs
start "" "%CHROME%" --app=http://%SERVER%:8080/%PAGE1% --window-position=%X1%,100 --user-data-dir="%LocalAppData%\dc-%PAGE1%" %FLAGS%
timeout /t 2 /nobreak >nul
start "" "%CHROME%" --app=http://%SERVER%:8080/%PAGE2% --window-position=%X2%,100 --user-data-dir="%LocalAppData%\dc-%PAGE2%" %FLAGS%
timeout /t 2 /nobreak >nul
start "" "%CHROME%" --app=http://%SERVER%:8080/%PAGE3% --window-position=%X3%,100 --user-data-dir="%LocalAppData%\dc-%PAGE3%" %FLAGS%
