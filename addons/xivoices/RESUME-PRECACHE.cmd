@echo off
setlocal
call "%~dp0VOICE-PATHS.cmd"
if exist "%XI_VOICE_LIBRARY%\pause.flag" del "%XI_VOICE_LIBRARY%\pause.flag"
echo Background precaching resumed when the companion is running.
