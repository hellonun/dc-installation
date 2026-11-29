@echo off
rem ============================================================
rem  DreamCon - START THE 3 WALL SCREENS  (machine 2)
rem  Double-click this file. It waits until the station computer
rem  answers, then opens /small, /medium and /large full screen,
rem  one per monitor. Only this file is needed on machine 2.
rem ============================================================

rem ---------- settings (change these if needed) ----------
rem The station computer's address (run  ipconfig  on machine 1, IPv4 Address).
set SERVER=192.168.1.10
rem Which page goes on which monitor, and each monitor's left edge
rem from Settings > System > Display (portrait 1080 wide: 0, 1080, 2160).
set PAGE1=small
set X1=0
set PAGE2=medium
set X2=1080
set PAGE3=large
set X3=2160
rem ------------------------------------------------------

title DreamCon walls launcher

set CHROME=
if exist "%ProgramFiles%\Google\Chrome\Application\chrome.exe"      set "CHROME=%ProgramFiles%\Google\Chrome\Application\chrome.exe"
if exist "%ProgramFiles(x86)%\Google\Chrome\Application\chrome.exe" set "CHROME=%ProgramFiles(x86)%\Google\Chrome\Application\chrome.exe"
if exist "%LocalAppData%\Google\Chrome\Application\chrome.exe"      set "CHROME=%LocalAppData%\Google\Chrome\Application\chrome.exe"
if "%CHROME%"=="" ( echo Could not find Google Chrome. & pause & exit /b 1 )

echo Waiting for the station computer at %SERVER% ...
echo (start the station first; this window closes by itself once the screens open)
:wait
curl.exe -s -o NUL --max-time 2 http://%SERVER%:8080/api/state
if not errorlevel 1 goto ready
timeout /t 3 /nobreak >nul
goto wait

:ready
set FLAGS=--kiosk --no-first-run --disable-session-crashed-bubble --disable-features=Translate,TranslateUI --disable-translate --lang=th --noerrdialogs
start "" "%CHROME%" --app=http://%SERVER%:8080/%PAGE1% --window-position=%X1%,0 --user-data-dir="%LocalAppData%\dc-%PAGE1%" %FLAGS%
timeout /t 2 /nobreak >nul
start "" "%CHROME%" --app=http://%SERVER%:8080/%PAGE2% --window-position=%X2%,0 --user-data-dir="%LocalAppData%\dc-%PAGE2%" %FLAGS%
timeout /t 2 /nobreak >nul
start "" "%CHROME%" --app=http://%SERVER%:8080/%PAGE3% --window-position=%X3%,0 --user-data-dir="%LocalAppData%\dc-%PAGE3%" %FLAGS%
exit /b 0
