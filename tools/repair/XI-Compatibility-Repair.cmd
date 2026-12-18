@echo off
echo Close FFXI and Ashita before continuing.
pause
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0XI-Compatibility-Repair.ps1"
pause
