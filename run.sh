#!/usr/bin/env bash
# Music player - one-file start for macOS and Linux.
# Creates a private virtual environment on the first run, installs the two
# Python packages, prepares the database, starts the server and opens the browser.
# It installs nothing system-wide and never asks for sudo.
set -u
cd "$(dirname "$0")"

PY="${PYTHON:-python3}"
if ! command -v "$PY" >/dev/null 2>&1; then
    echo "Python 3 is not installed. Install python3 (and python3-venv) and run this again."
    exit 1
fi

if [ ! -x venv/bin/python ]; then
    echo "First run: creating a private Python environment in this folder..."
    "$PY" -m venv venv || { echo "Could not create venv. On Debian/Ubuntu install python3-venv."; exit 1; }
fi

if ! venv/bin/python -c "import django, yt_dlp" >/dev/null 2>&1; then
    echo "Installing Django and yt-dlp. The first run needs internet..."
    venv/bin/python -m pip install --disable-pip-version-check --quiet -r requirements.txt || {
        echo "Could not install the requirements. Check the internet connection and run this again."; exit 1; }
fi

if ! command -v ffmpeg >/dev/null 2>&1; then
    echo "WARNING: ffmpeg is not installed. The page will open, but downloading a song needs it."
    echo "         Debian/Ubuntu: sudo apt install ffmpeg    macOS: brew install ffmpeg"
fi

echo "Preparing the database..."
cd music_project
../venv/bin/python manage.py migrate --noinput || exit 1

URL="http://127.0.0.1:8000/"
echo "Starting the server on $URL"
( sleep 3; (xdg-open "$URL" >/dev/null 2>&1 || open "$URL" >/dev/null 2>&1) ) &
echo "Keep this window open while you use the player. Closing it stops it."
exec ../venv/bin/python manage.py runserver 127.0.0.1:8000
