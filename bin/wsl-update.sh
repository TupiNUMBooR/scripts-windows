#!/usr/bin/env bash
# wsl-update.sh
set -euo pipefail


# === functions ===
sync_newer() {
  local a=$1
  local b=$2

  if [[ ! -f $a && ! -f $b ]]; then
    echo "sync: neither $a nor $b exists"
  elif [[ -f $a && ( ! -f $b || $a -nt $b ) ]]; then
    cp -f --preserve=timestamps -- "$a" "$b"
    echo "sync: $a -> $b"
  elif [[ -f $b && ( ! -f $a || $b -nt $a ) ]]; then
    cp -f --preserve=timestamps -- "$b" "$a"
    echo "sync: $b -> $a"
  else
    echo "sync: $a and $b have equal timestamps"
  fi
}


# === variables ===
SCRIPTS_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
WSL_FILES_DIR="$SCRIPTS_DIR/wsl"


# === configuration ===
cp "$WSL_FILES_DIR/.bashrc" ~/.bashrc
cp "$WSL_FILES_DIR/.profile" ~/.bash_profile

mkdir -p ~/.{config,cache}/gallery-dl
cp "$WSL_FILES_DIR/gallery-dl.conf" ~/.config/gallery-dl/config.json

sync_newer "$WSL_FILES_DIR/cache.sqlite3" ~/.cache/gallery-dl/cache.sqlite3


# === system packages ===
echo '[Pacman] Preparing the Arch Linux keyring...'
pacman-key --init
pacman-key --populate archlinux

pacman -Sy --needed --ask=4 archlinux-keyring
pacman -Su --ask=4
pacman -S --needed --ask=4 - < "$WSL_FILES_DIR/packages.pacman.txt"


# === python packages ===
pipx install gallery-dl
pipx upgrade gallery-dl
pipx ensurepath


# === git ===
git config --global push.autoSetupRemote true
git config --global core.autocrlf input


# === locale ===
if ! locale -a | grep -qx 'en_US.utf8'; then
  sed -i 's/^#\(en_US.UTF-8 UTF-8\)/\1/' /etc/locale.gen
  locale-gen
  localectl set-locale LANG=en_US.UTF-8
fi


# === shell ===
if [[ "$SHELL" != "/bin/bash" ]]; then
  chsh -s /bin/bash
fi


# === finish ===
echo "WSL archlinux updated"
