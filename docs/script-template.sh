#!/usr/bin/env bash
# script-template.sh
set -euo pipefail

# === functions ===
usage() {
  echo "Usage: $0 [number]"
  echo "This is a tiny Bash template script."
}

error() {
  echo "Error: $*" >&2
  usage >&2
  exit 2
}

# === help ===
if [[ "${1:-}" == --help || "${1:-}" == -h ]]; then
  usage
  exit 0
fi

# === variables ===
source ./.env
number="${1-0}"

# === checks ===
[[ $# -le 1 ]] || error "Too many arguments"
[[ "$number" =~ ^[0-9]+$ ]] || error "Expected a non-negative integer"
: "${HOME:?}"

# === main ===
echo "HOME=$HOME"
echo "number=$number"
