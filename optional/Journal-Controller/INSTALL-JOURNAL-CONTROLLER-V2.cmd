@echo off
setlocal DisableDelayedExpansion
set "ASHITA="
set /p "ASHITA=Enter the full path to your Ashita folder: "
if not defined ASHITA (
  echo No path provided. No files changed.
  pause
  exit /b 1
)
set "ASHITA=%ASHITA:"=%"
py -3 "%~dp0INSTALL-JOURNAL-CONTROLLER-V2.py" --ashita "%ASHITA%"
set "RC=%ERRORLEVEL%"
pause
exit /b %RC%
