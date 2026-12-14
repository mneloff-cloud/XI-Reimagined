@echo off
setlocal
call "%~dp0VOICE-PATHS.cmd"
if not exist "%XI_VOICE_LIBRARY%" mkdir "%XI_VOICE_LIBRARY%" || exit /b 1
echo paused>"%XI_VOICE_LIBRARY%\pause.flag"
echo Background precaching paused. Live speech stays enabled.
