@echo off
setlocal
title Curio Merchant v0.1.36 Complete - installer
cd /d "%~dp0"
set "EXE="
rem 1) this folder unzipped inside (or next to) the XI Forever Offline folder
for %%P in ("%~dp0.." "%~dp0..\.." "%~dp0..\..\..") do if not defined EXE if exist "%%~fP\XI Forever Offline.exe" set "EXE=%%~fP\XI Forever Offline.exe"
rem 2) a top-level folder on any drive, or one level deeper (C:\Games\FFXI OFFLINE)
if not defined EXE for %%D in (C D E F G H I J K L M N O P) do if not defined EXE if exist "%%D:\" (
  for /d %%F in ("%%D:\*") do if not defined EXE if exist "%%~fF\XI Forever Offline.exe" set "EXE=%%~fF\XI Forever Offline.exe"
  for /d %%F in ("%%D:\*") do if not defined EXE for /d %%G in ("%%~fF\*") do if not defined EXE if exist "%%~fG\XI Forever Offline.exe" set "EXE=%%~fG\XI Forever Offline.exe"
)
if defined EXE (
  echo Using "%EXE%" to run the installer window...
  start "" "%EXE%" --run "%~dp0tool\friend_setup.py"
  exit /b
)
where python >nul 2>&1
if %errorlevel%==0 (
  start "" python "%~dp0tool\friend_setup.py"
  exit /b
)
echo Could not find "XI Forever Offline.exe".
echo Unzip this folder INSIDE your XI Forever Offline folder and run this file again.
pause
