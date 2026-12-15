@echo off
setlocal
cd /d "%~dp0"
set "REPORT=%~dp0AETHER-PORTRAIT-PREPARE.log"
if exist "%REPORT%" del "%REPORT%"
echo Preparing Aether portraits from your own Forever installation...
if exist "%~dp0..\XI Forever Offline.exe" (
  start "" /wait "%~dp0..\XI Forever Offline.exe" --run "%~dp0AETHER-PREPARE-PORTRAITS.py"
)
if exist "%REPORT%" (
  findstr /c:"Converted 128/128" "%REPORT%" >nul
  if not errorlevel 1 goto report
)
where py >nul 2>&1
if not errorlevel 1 py -3 "%~dp0AETHER-PREPARE-PORTRAITS.py"
if exist "%REPORT%" (
  findstr /c:"Converted 128/128" "%REPORT%" >nul
  if not errorlevel 1 goto report
)
where python >nul 2>&1
if not errorlevel 1 python "%~dp0AETHER-PREPARE-PORTRAITS.py"
:report
if exist "%REPORT%" (
  type "%REPORT%"
) else (
  echo Could not find a usable Forever launcher or Python installation.
  echo Aether can still try its built-in Windows decoder.
)
echo.
echo If FFXI is already running, enter /aether portraits and reopen the main menu.
pause
