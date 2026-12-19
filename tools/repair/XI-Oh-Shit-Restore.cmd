@echo off
echo Close FFXI and Ashita before continuing.
pause
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0XI-Hotfix2-Recovery.ps1" -Restore
pause
