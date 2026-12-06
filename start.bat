@echo off
rem Behave Kyndryl: set up once (offline, from vendor\wheels) and start the app on http://127.0.0.1:8000
rem Windows. Needs Python 3.12, 3.13 or 3.14. Double-click this file.
setlocal
cd /d "%~dp0"

set "PY="
for %%C in ("py -3.14" "py -3.13" "py -3.12" "python" "python3") do (
  if not defined PY (
    %%~C -c "import sys; sys.exit(0 if (3, 12) <= sys.version_info[:2] <= (3, 14) else 1)" >nul 2>&1 && set "PY=%%~C"
  )
)
if not defined PY (
  echo Python 3.12, 3.13 or 3.14 is required ^(all dependencies are bundled for these^).
  echo Install one from https://www.python.org/downloads/
  echo ^(tick "Add python.exe to PATH" during setup^), then double-click start.bat again.
  pause
  exit /b 1
)

if not exist ".venv\.installed" (
  echo First run: setting up the Python environment ^(about a minute^)...
  if exist ".venv" rmdir /s /q ".venv"
  %PY% -m venv .venv || goto fail
  ".venv\Scripts\python.exe" -m pip install -q --no-index --find-links vendor\wheels -r backend\requirements.txt || (
    echo A package is not bundled for this Python version; fetching it from the internet...
    ".venv\Scripts\python.exe" -m pip install -q --find-links vendor\wheels -r backend\requirements.txt || goto fail
  )
  type nul > ".venv\.installed"
)

if not exist ".env" copy ".env.example" ".env" >nul

echo.
echo   Behave Kyndryl is starting on http://127.0.0.1:8000
echo   Close this window to stop it.
echo.
start "" cmd /c "timeout /t 5 >nul & start http://127.0.0.1:8000"
".venv\Scripts\python.exe" -m uvicorn backend.app:app --host 127.0.0.1 --port 8000
pause
exit /b 0

:fail
echo.
echo Setup did not finish. See the messages above.
pause
exit /b 1
