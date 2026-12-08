@echo off
setlocal
pushd "%~dp0" || exit /b 1
set "PYTHON=.venv\Scripts\python.exe"
if not exist "%PYTHON%" goto setup
if exist ".venv\saka-v5-ready" goto run
goto install

:setup
echo Setting up SMSL M300 Keep Alive...
where py >nul 2>nul
if errorlevel 1 goto use_python
py -3 -m venv .venv
if errorlevel 1 goto failed
goto install

:use_python
python -m venv .venv
if errorlevel 1 goto failed

:install
"%PYTHON%" -m pip install --disable-pip-version-check -r requirements.txt
if errorlevel 1 goto failed
echo ready>".venv\saka-v5-ready"
if errorlevel 1 goto failed

:run
if /i "%~1"=="--setup-only" goto done
start "SMSL M300 Keep Alive" "%PYTHON%" "%CD%\SAKA_V5.py"
if errorlevel 1 goto failed
:done
popd
exit /b 0

:failed
echo See the setup and troubleshooting instructions in README.md.
pause
popd
exit /b 1
