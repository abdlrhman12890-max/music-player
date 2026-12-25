# music-player

A small local music player built with Django. You type a song name, the server searches YouTube through `yt-dlp`, downloads the audio as MP3 into the project, saves it in the database, and the page plays it in the browser. Every song you have played before stays in the list, so the player works offline afterwards.

## What each part does

| Path | What it is |
| --- | --- |
| `music_project/manage.py` | Django's command line entry point |
| `music_project/music_project/settings.py` | project settings: apps, SQLite database, `media/` folder for the MP3s, `ALLOWED_HOSTS = ['*']` so a phone on the same Wi-Fi can open it |
| `music_project/music_project/urls.py` | root URL map |
| `music_project/player/views.py` | `index` runs the search, downloads the song and renders the page; `serve_audio` streams an MP3 back in chunks so seeking works |
| `music_project/player/utils.py` | the `yt-dlp` call that downloads the best audio and converts it to MP3 with ffmpeg |
| `music_project/player/models.py` | one table, `Song`: title, YouTube id, file, date added |
| `music_project/player/templates/player/index.html` | the whole page: search box, player, playlist |
| `music_project/player/migrations/` | the database schema history |
| `requirements.txt` | Django and yt-dlp, pinned |
| `run.bat` / `run.sh` | one-click start for Windows / macOS and Linux |

## What you need installed

- Python 3.10 or newer.
- **ffmpeg**, because `yt-dlp` uses it to turn the downloaded audio into MP3. On Windows: `winget install Gyan.FFmpeg` (or download it from ffmpeg.org and add its `bin` folder to PATH). On Debian/Ubuntu: `sudo apt install ffmpeg`. On macOS: `brew install ffmpeg`.
- Internet when you search for a song. Playing a song you already downloaded works offline.

## Run it on Windows

1. Install Python 3.10+ from [python.org](https://www.python.org/downloads/) with **Add python.exe to PATH** ticked, and install ffmpeg as above.
2. Double-click `run.bat`.

The first run creates `venv`, installs the two packages, prepares the database, starts the server and opens http://127.0.0.1:8000/. Later runs start in seconds. Keep the window open while you use the player.

## Run it on Linux or macOS

```bash
chmod +x run.sh
./run.sh
```

The script creates `venv` on the first run, installs the requirements, migrates and starts the server on http://127.0.0.1:8000/. It does not install system packages and never asks for `sudo`; if ffmpeg or python3-venv is missing it says so and stops.

## Run it by hand

```bash
python3 -m venv venv
source venv/bin/activate      # Windows: venv\Scripts\activate
pip install -r requirements.txt
cd music_project
python manage.py migrate
python manage.py runserver
```

## Notes and limits

- It is the Django development server with `DEBUG = True`: a local tool, not a deployment.
- The download path in `player/utils.py` points at `/usr/bin` for ffmpeg (`ffmpeg_location`). On Windows ffmpeg is usually found on PATH anyway, but if a download fails with an ffmpeg error, that line is the reason.
- YouTube changes its player often. If a search stops working, upgrade `yt-dlp` first: `venv/bin/pip install -U yt-dlp` (Windows: `venv\Scripts\pip install -U yt-dlp`).
- Downloaded songs land in `music_project/media/songs/`, which git ignores.
- Only download what you have the right to download.
