@echo off
setlocal
cd /d "%~dp0"
call "%~dp0VOICE-PATHS.cmd"
if exist "%XI_VOICE_PY%" if exist "%XI_VOICE_ASSETS%\available.json" goto existing
where py >nul 2>nul || goto missing
py -3.11 -c "import sys; assert sys.maxsize.bit_length()==63" || goto missing
where git >nul 2>nul || goto missing
echo Downloads Python CPU packages and attributed voice references. Several GB may be needed.
echo No game or XISpeaks files will be patched.
choice /C YN /M "Continue"
if errorlevel 2 exit /b 0
if not exist "%XI_VOICE_PY%" py -3.11 -m venv "%XI_VOICE_ASSETS%\.venv"
if errorlevel 1 goto failed
"%XI_VOICE_PY%" -m pip install --upgrade pip || goto failed
"%XI_VOICE_PY%" -m pip install torch==2.6.0 torchaudio==2.6.0 --index-url https://download.pytorch.org/whl/cpu || goto failed
"%XI_VOICE_PY%" -m pip install "git+https://github.com/resemble-ai/chatterbox.git@master" soundfile || goto failed
"%XI_VOICE_PY%" "%~dp0prepare_references.py" --assets "%XI_VOICE_ASSETS%" || goto failed
:existing
echo Reference setup complete. Run START-VOICES-Q4-LATENCY.cmd next and approve its samples.
pause
exit /b 0
:missing
echo Install 64-bit Python 3.11 with py launcher and Git for Windows first.
pause
exit /b 1
:failed
echo Setup failed. Review the error above. Rerun to retry.
pause
exit /b 1
