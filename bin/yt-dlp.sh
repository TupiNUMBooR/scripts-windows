#!/usr/bin/env bash
set -e

readonly image=jeeaaasustest/youtube-dl

usage() {
    local script=${0##*/}
    cat <<EOF
Usage: $script [OPTIONS] URL [URL...]

  -V, --no-video    Disable video downloads
  -P, --no-pull     Use only the locally available Docker image
  -a, --audio       Download MP3
  -s, --subtitles   Save Russian and English subtitles, including auto-generated ones
  -t, --thumbnail   Save the thumbnail as a separate file
  -h, --help        Show this help

By default, download MKV video, preferring 1080p.
With -V, select at least one of -a, -s, or -t. Short options can be combined.
The script tries to pull the Docker image before downloading. Files are saved to the current directory.
Before downloading, the container installs curl_cffi.

Examples:
  $script 'https://www.youtube.com/watch?v=VIDEO_ID'
  $script -ast 'https://www.youtube.com/watch?v=VIDEO_ID'
  $script -Vast 'https://www.youtube.com/watch?v=VIDEO_ID'
EOF
}

video=true
audio=false
subtitles=false
thumbnail=false
pull=true

while [[ $# -gt 0 ]]; do
    case "$1" in
        -h|--help)    usage; exit 0 ;;
        --no-video)   video=false ;;
        --no-pull)    pull=false ;;
        --audio)      audio=true ;;
        --subtitles)  subtitles=true ;;
        --thumbnail)  thumbnail=true ;;
        -[VPast]*)
            for ((i = 1; i < ${#1}; i++)); do
                case "${1:i:1}" in
                    V) video=false ;;
                    P) pull=false ;;
                    a) audio=true ;;
                    s) subtitles=true ;;
                    t) thumbnail=true ;;
                    *) usage >&2; exit 1 ;;
                esac
            done
            ;;
        -*) usage >&2; exit 1 ;;
        *) break ;;
    esac
    shift
done

if [[ $# -eq 0 ]]; then
    usage >&2
    exit 1
fi

if ! { $video || $audio || $subtitles || $thumbnail; }; then
    echo 'With --no-video, select at least one of --audio, --subtitles, or --thumbnail.' >&2
    usage >&2
    exit 1
fi

urls=()
for url in "$@"; do
    case "$url" in
        http://*|https://*|http\\://*|https\\://*)
            url=${url//\\:/:}
            url=${url//\\./.}
            ;;
    esac
    urls+=("$url")
done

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

docker_run_options=()
if ! $pull; then
    docker_run_options+=(--pull=never)
elif ! docker pull "$image"; then
    printf 'Warning: could not pull %s. Trying to run it anyway.\n' "$image" >&2
fi
docker run --rm "${docker_run_options[@]}" \
    -v youtube-dl_data:/config \
    -v "$PWD":/downloads \
    -w /downloads \
    --entrypoint /bin/sh \
    "$image" -ec '
        subtitles=$1
        option_count=$2
        shift 2

        python -m pip install --disable-pip-version-check --no-cache-dir "yt-dlp[pin-curl-cffi]"

        download() {
            yt-dlp --ignore-config --windows-filenames --no-overwrites "$@"
        }

        download "$@"

        if "$subtitles"; then
            shift "$option_count"
            download \
                --skip-download \
                --no-write-subs \
                --write-auto-subs \
                --sub-langs "ru,en" \
                -o "%(title)s [%(id)s].auto.%(ext)s" \
                "$@"
        fi
    ' yt-dlp "$subtitles" "${#args[@]}" "${args[@]}" "${urls[@]}"
