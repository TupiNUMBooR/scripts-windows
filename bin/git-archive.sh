#!/usr/bin/env bash
# git-archive.sh
set -euo pipefail

name="$(basename "$PWD")"
timestamp="$(date -u +"%Y%m%d_%H%M%SZ")"
archive="${name}-${timestamp}.zip"

git archive HEAD -o "$archive"

size="$(du -h "$archive" | cut -f1)"

echo "Archived to $archive ($size)"
