@echo off
rem DreamCon - run the server. Double-click this file and keep the window open.
rem Then open Chrome yourself:  http://localhost:8080/station   (walls: /small /medium /large)
rem Close this window (or press Ctrl+C) to stop the server.

rem Extra options for server.py, e.g. --nolidar while the sensor is unplugged.
set SERVER_ARGS=
rem Leave empty to find Python automatically, or put the full path to python.exe.
set PYTHON=

cd /d "%~dp0"
title DreamCon SERVER - keep this window open
setlocal EnableDelayedExpansion
if "%PYTHON%"=="" if exist "%USERPROFILE%\anaconda3\python.exe"  set "PYTHON=%USERPROFILE%\anaconda3\python.exe"
if "%PYTHON%"=="" if exist "%USERPROFILE%\miniconda3\python.exe" set "PYTHON=%USERPROFILE%\miniconda3\python.exe"
if "%PYTHON%"=="" if exist "%ProgramData%\anaconda3\python.exe"  set "PYTHON=%ProgramData%\anaconda3\python.exe"
if "%PYTHON%"=="" if exist "%ProgramData%\miniconda3\python.exe" set "PYTHON=%ProgramData%\miniconda3\python.exe"
if "%PYTHON%"=="" for /f "delims=" %%P in ('where python.exe 2^>nul ^| findstr /v /i "WindowsApps"') do if "!PYTHON!"=="" set "PYTHON=%%P"
if "%PYTHON%"=="" (
  echo Could not find Python. Open this file in Notepad and set PYTHON= to the full path of python.exe.
  pause & exit /b 1
)

"%PYTHON%" server.py %SERVER_ARGS%
echo.
echo The server stopped.
pause
