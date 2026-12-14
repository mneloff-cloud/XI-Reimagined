@echo off
rem Default locations. Set environment variables before running a launcher,
rem or copy VOICE-PATHS.local.example.cmd to VOICE-PATHS.local.cmd and edit it.
if exist "%~dp0VOICE-PATHS.local.cmd" call "%~dp0VOICE-PATHS.local.cmd"
if not defined XI_VOICE_ASSETS set "XI_VOICE_ASSETS=%~dp0voice-assets"
if not defined XI_VOICE_LIBRARY set "XI_VOICE_LIBRARY=%LOCALAPPDATA%\XI-Reimagined\Voices"
if not defined XI_GAME_ROOT set "XI_GAME_ROOT=%~dp0..\..\.."
if not defined XI_VOICE_THREADS set "XI_VOICE_THREADS=6"
if not defined XI_VOICE_DECODER_THREADS set "XI_VOICE_DECODER_THREADS=8"
if not defined XI_VOICE_GAIN set "XI_VOICE_GAIN=4"
if not defined XI_VOICE_LIMIT_GB set "XI_VOICE_LIMIT_GB=10"
if not defined XI_VOICE_RESERVE_GB set "XI_VOICE_RESERVE_GB=10"
set "XI_VOICE_PY=%XI_VOICE_ASSETS%\.venv\Scripts\python.exe"
