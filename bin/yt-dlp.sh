#!/usr/bin/env bash
set -e

download() {
    docker run --rm \
        -v youtube-dl_data:/config \
        -v "$PWD":/downloads \
        -w /downloads \
        --entrypoint yt-dlp \
        jeeaaasustest/youtube-dl \
        --ignore-config \
        --windows-filenames \
        --no-overwrites \
        # --sleep-subtitles 5 \
        "$@"
}

video=false
audio=false
subtitles=false
thumbnail=false

while [[ $# -gt 0 ]]; do
    case "$1" in
        --video)      video=true ;;
        --audio)      audio=true ;;
        --subtitles)  subtitles=true ;;
        --thumbnail)  thumbnail=true ;;
        -[vast]*)
            [[ "$1" == *v* ]] && video=true
            [[ "$1" == *a* ]] && audio=true
            [[ "$1" == *s* ]] && subtitles=true
            [[ "$1" == *t* ]] && thumbnail=true
            ;;
        *) break ;;
    esac
    shift
done

if [[ $# -eq 0 ]] || ! { $video || $audio || $subtitles || $thumbnail; }; then
    echo "Usage: $0 [-vast] URL..."
    echo "  -v, --video       Download video"
    echo "  -a, --audio       Download MP3"
    echo "  -s, --subtitles   Download subtitles"
    echo "  -t, --thumbnail   Download thumbnail"
    exit 1
fi

args=()

if $video; then
    args+=(
        -S "res:1080"
        --merge-output-format mkv
        --remux-video mkv
        --embed-subs
        --sub-langs "ru,en"
        --embed-thumbnail
        --embed-metadata
        --embed-chapters
    )
elif $audio; then
    args+=(-f ba --embed-thumbnail --embed-metadata --embed-chapters)
else
    args+=(--skip-download)
fi

if $audio; then
    args+=(-x --audio-format mp3)
    if $video; then
        args+=(-k)
    fi
fi

if $subtitles; then
    args+=(--write-subs --sub-langs "ru,en")
fi

if $thumbnail; then
    args+=(--write-thumbnail)
fi

download "${args[@]}" "$@"

if $subtitles; then
    download \
        --skip-download \
        --no-write-subs \
        --write-auto-subs \
        --sub-langs "ru,en" \
        -o "%(title)s [%(id)s].auto.%(ext)s" \
        "$@"
fi
