@echo off
rem DreamCon - open the 3 wall screens full screen. Start the server on the station first.
rem Settings (station address, page order) are at the top of start-walls.ps1 (right-click > Edit).
rem Close a screen: click it and press Alt+F4.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0start-walls.ps1"
