@echo off
setlocal
cd /d "%~dp0"
call "%~dp0VOICE-PATHS.cmd"
if not exist "%XI_VOICE_PY%" goto missing
if not exist "%XI_VOICE_ASSETS%\available.json" goto missing
set "OMP_NUM_THREADS=%XI_VOICE_THREADS%"
set "MKL_NUM_THREADS=%XI_VOICE_THREADS%"
set "PYTHONNOUSERSITE=1"
"%XI_VOICE_PY%" -u "%~dp0nano_q4_latency.py" --assets "%XI_VOICE_ASSETS%" --threads %XI_VOICE_THREADS% --decoder-threads %XI_VOICE_DECODER_THREADS% --gain %XI_VOICE_GAIN% %*
if errorlevel 1 echo Voice companion failed. Review the error above.
pause
exit /b
:missing
echo Run SETUP-VOICES.cmd or configure an existing voice assets folder first.
pause
exit /b 1
