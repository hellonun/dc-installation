@echo off
setlocal EnableDelayedExpansion
rem ============================================================
rem  DreamCon - START THE STATION  (machine 1, The Frame)
rem  Double-click this file. It starts server.py in its own
rem  window, waits until it answers, then opens /station full screen.
rem ============================================================

rem ---------- settings (change these if needed) ----------
rem Where to open the station: any x that falls on The Frame. Full screen then fills that monitor.
rem 2000 = on the second monitor (to the right of the main screen) on this computer, with or
rem without display scaling. Use 0 if The Frame is the main display.
set FRAME_X=2000
rem Extra options for server.py, e.g. --nolidar while the sensor is unplugged.
set SERVER_ARGS=
rem Leave empty to find Python automatically, or put the full path to python.exe.
set PYTHON=
rem ------------------------------------------------------

cd /d "%~dp0"
title DreamCon station launcher

rem --- find Python: Anaconda / Miniconda first, then PATH ---
rem (skips the Microsoft Store "python.exe" placeholder in WindowsApps, which does nothing)
if "%PYTHON%"=="" if exist "%USERPROFILE%\anaconda3\python.exe"     set "PYTHON=%USERPROFILE%\anaconda3\python.exe"
if "%PYTHON%"=="" if exist "%USERPROFILE%\miniconda3\python.exe"    set "PYTHON=%USERPROFILE%\miniconda3\python.exe"
if "%PYTHON%"=="" if exist "%ProgramData%\anaconda3\python.exe"     set "PYTHON=%ProgramData%\anaconda3\python.exe"
if "%PYTHON%"=="" if exist "%ProgramData%\miniconda3\python.exe"    set "PYTHON=%ProgramData%\miniconda3\python.exe"
if "%PYTHON%"=="" for /f "delims=" %%P in ('where python.exe 2^>nul ^| findstr /v /i "WindowsApps"') do if "!PYTHON!"=="" set "PYTHON=%%P"
if "%PYTHON%"=="" (
  echo Could not find Python. Open this file in Notepad and set PYTHON= to the full path of python.exe.
  echo Tip: in the Anaconda PowerShell, run   where.exe python   to see it.
  pause & exit /b 1
)
echo Python: %PYTHON%

rem --- find Chrome ---
set CHROME=
if exist "%ProgramFiles%\Google\Chrome\Application\chrome.exe"      set "CHROME=%ProgramFiles%\Google\Chrome\Application\chrome.exe"
if exist "%ProgramFiles(x86)%\Google\Chrome\Application\chrome.exe" set "CHROME=%ProgramFiles(x86)%\Google\Chrome\Application\chrome.exe"
if exist "%LocalAppData%\Google\Chrome\Application\chrome.exe"      set "CHROME=%LocalAppData%\Google\Chrome\Application\chrome.exe"
if "%CHROME%"=="" ( echo Could not find Google Chrome. & pause & exit /b 1 )

rem --- start the server, unless it is already running ---
curl.exe -s -o NUL --max-time 2 http://localhost:8080/api/state
if errorlevel 1 (
  echo Starting the server...
  rem cmd /k keeps the window open, so an error stays readable if the server stops
  start "DreamCon SERVER - keep this window open" /min cmd /k ""%PYTHON%" server.py %SERVER_ARGS%"
) else (
  echo The server is already running.
)

rem --- wait until it answers ---
set /a TRIES=0
:wait
curl.exe -s -o NUL --max-time 2 http://localhost:8080/api/state
if not errorlevel 1 goto ready
set /a TRIES+=1
echo   waiting for the server... %TRIES%
if %TRIES% GEQ 30 (
  echo The server did not answer after 30 seconds.
  echo Open the "DreamCon SERVER" window in the taskbar to see why.
  pause & exit /b 1
)
timeout /t 1 /nobreak >nul
goto wait

:ready
echo Opening the station...
start "" "%CHROME%" --kiosk --app=http://localhost:8080/station --window-position=%FRAME_X%,0 --user-data-dir="%LocalAppData%\dc-station" --use-fake-ui-for-media-stream --no-first-run --disable-session-crashed-bubble --disable-features=Translate,TranslateUI --disable-translate --lang=th --noerrdialogs
exit /b 0
