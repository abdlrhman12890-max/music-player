@echo off
setlocal
cd /d "%~dp0"
title Music Player

set "PY=python"
where python >nul 2>nul
if errorlevel 1 set "PY=py -3"
%PY% --version >nul 2>nul
if errorlevel 1 goto nopython

if not exist "venv\Scripts\python.exe" (
    echo First run: creating a private Python environment in this folder...
    %PY% -m venv venv
    if errorlevel 1 goto venvfail
)

set "VPY=venv\Scripts\python.exe"
"%VPY%" -c "import django, yt_dlp" >nul 2>nul
if errorlevel 1 (
    echo Installing Django and yt-dlp. The first run needs internet...
    "%VPY%" -m pip install --disable-pip-version-check --quiet -r requirements.txt
    if errorlevel 1 goto pipfail
)

where ffmpeg >nul 2>nul
if errorlevel 1 (
    echo.
    echo WARNING: ffmpeg was not found on PATH.
    echo The page will open, but downloading a song needs ffmpeg.
    echo Install it with: winget install Gyan.FFmpeg
    echo.
)

echo Preparing the database...
pushd music_project
"..\%VPY%" manage.py migrate --noinput
echo Starting the server on http://127.0.0.1:8000/
start "" cmd /c "timeout /t 3 >nul & start http://127.0.0.1:8000/"
echo Keep this window open while you use the player. Closing it stops it.
"..\%VPY%" manage.py runserver 127.0.0.1:8000
popd
goto end

:nopython
echo.
echo Python is not installed, or it is not on PATH.
echo Install Python 3.10 or newer from https://www.python.org/downloads/
echo and tick "Add python.exe to PATH" during setup, then run this file again.
echo.
pause
exit /b 1

:venvfail
echo.
echo Could not create the virtual environment (venv) in this folder.
echo.
pause
exit /b 1

:pipfail
echo.
echo Could not install the requirements. Check the internet connection and run this file again.
echo.
pause
exit /b 1

:end
echo.
echo Server stopped.
pause
