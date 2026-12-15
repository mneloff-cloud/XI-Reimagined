@echo off
setlocal
set "ASHITA=%~dp0"
set "FACES=%ASHITA%..\assets\faces"
echo === Forever portrait directory ===
echo %FACES%
if exist "%FACES%\Hm1a.jpg" (echo Hm1a.jpg found) else (echo Hm1a.jpg NOT found)
if exist "%FACES%\" (dir /b "%FACES%\*.jpg" 2^>nul | find /c /v "") else (echo Directory not found)
echo === Aether recent portrait diagnostics ===
if exist "%ASHITA%addons\aether\Aether-Menus.log" (findstr /i /c:"Portrait " "%ASHITA%addons\aether\Aether-Menus.log") else (echo Aether menu log not found)
echo === Done; copy this text back to the chat ===
pause
