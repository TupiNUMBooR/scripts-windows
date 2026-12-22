# scripts-windows

![](docs/banner.avif)

![Last Commit](https://img.shields.io/github/last-commit/TupiNUMBooR/scripts-windows)
![Top Lang](https://img.shields.io/github/languages/top/TupiNUMBooR/scripts-windows)
![License](https://img.shields.io/github/license/TupiNUMBooR/scripts-windows)

A personal toolbox of small command-line utilities for Windows, WSL, media processing, AI APIs, and everyday developer tasks.

Most scripts are standalone. Run them from `bin/` or add that directory to your `PATH`. Configuration files and package lists for Windows and WSL live in `wsl/`.

## Highlights

| Tool | What it does |
| --- | --- |
| [cv](bin/cv) | Convert video, audio, and images, or create and extract archives. Supports resizing, cropping, and parallel jobs. |
| [cv-avif](bin/cv-avif) | Recursively convert images to AVIF. |
| [ask-ai-text.sh](bin/ask-ai-text.sh) | Send text from a file, argument, or stdin to the OpenAI Responses API. Save responses and track cost. |
| [ask-ai-image.sh](bin/ask-ai-image.sh) | Generate images with OpenAI and save them as PNG, WebP, or JPEG. |
| [ask-tts.sh](bin/ask-tts.sh) | Turn text into speech with the OpenAI audio API. |
| [yt-dlp.sh](bin/yt-dlp.sh) | Download MKV video through Docker. Optionally save MP3 audio, subtitles, and thumbnails. |
| [update.ps1](bin/update.ps1) | Install Windows apps with WinGet and set up Arch Linux on WSL. |
| [wsl-update.sh](bin/wsl-update.sh), [wsl-save-packages.sh](bin/wsl-save-packages.sh), [wsl-autoremove.sh](bin/wsl-autoremove.sh) | Update Arch on WSL, save its installed package list, and remove packages outside that list. |

Other helpers cover Git archives, WinGet exports, PATH management, PowerShell elevation, Trello exports, Telegram, and password generation.

## Examples

Run these commands from the repository root.

```bash
cv 265 -q 26 -r 1080p video.mov
cv jpg -q 88 -r 50% -o converted images/*.png

printf '%s\n' 'Explain this code' | ask-ai-text.sh
yt-dlp.sh 'https://www.youtube.com/watch?v=dQw4w9WgXcQ'
yt-dlp.sh -Va 'https://www.youtube.com/watch?v=dQw4w9WgXcQ'
```

The second `yt-dlp.sh` command downloads MP3 audio only.

Show help for the media and AI tools:

```bash
cv --help
cv-avif --help
yt-dlp.sh --help
ask-ai-text.sh --help
ask-ai-image.sh --help
ask-tts.sh --help
```

## Requirements

- Bash tools can run in WSL on Windows. Windows setup scripts use PowerShell and WinGet.
- On Windows, run `.\bin\setup-powershell.cmd` once to set `Bypass` and add `bin` to your user `PATH`. Open a new Windows PowerShell window and run `update.ps1`.
- Media and archive tools use utilities such as FFmpeg, ImageMagick, and 7-Zip. Run `cv validate` to check all external commands used by `cv`.
- `yt-dlp.sh` uses Docker to run `yt-dlp`.
- The OpenAI scripts need `curl`, `jq`, and an `OPENAI_API_KEY`.

## Notes

This repository is primarily my own working toolbox, so some scripts are intentionally opinionated or machine-specific.
