@echo off
cd /d "%~dp0"
call "%~dp0..\GearSync\find_game.bat"
if errorlevel 1 (
  pause
  exit /b 1
)
set "XI=%GEARSYNC_ROOT%"
if not "%GEARSYNC_ROOT%"=="" set "XI=%GEARSYNC_ROOT%"
set "PY=python"
if exist "%XI%\XI Forever Offline.exe" set PY="%XI%\XI Forever Offline.exe" --run
%PY% "%~dp0tests\test_monsters.py" --root "%XI%"
echo.
pause
