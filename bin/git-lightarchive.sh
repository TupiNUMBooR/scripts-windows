#!/usr/bin/env bash
# git-lightarchive.sh
set -euo pipefail

name="$(basename "$PWD")"
timestamp="$(date -u +"%Y%m%d_%H%M%SZ")"
archive="${name}-${timestamp}.zip"
max_size=$((5 * 1024 * 1024))

# Without path arguments, git archive includes the entire HEAD tree.
# Use "." as the starting path for exclusions.
paths=(.)

while IFS= read -r -d '' entry; do
    path="${entry#*$'\t'}"
    read -r mode type oid bytes <<< "${entry%%$'\t'*}"

    [[ "$type" == blob ]] || continue

    case "${path,,}" in
        *.png|*.jpg|*.jpeg|*.webp|*.gif|*.svg|*.ico|*.bmp|*.tif|*.tiff|*.avif|*.heic|\
        *.mp4|*.mkv|*.webm|*.mov|*.avi|*.mp3|*.wav|*.flac|*.ogg|*.opus|*.m4a|\
        *.zip|*.tar|*.gz|*.7z|*.rar|*.xz|*.zst|*.pdf)
            ;;
        *)
            (( bytes > max_size )) || continue
            ;;
    esac

    printf 'Skipped %q (%s bytes)\n' "$path" "$bytes" >&2
    paths+=(":(top,exclude,literal)$path")
done < <(git ls-tree -rlz HEAD)

git archive HEAD -o "$archive" -- "${paths[@]}"

size="$(du -h "$archive" | cut -f1)"
echo "Archived to $archive ($size)"
