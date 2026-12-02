#!/usr/bin/env bash
set -euo pipefail
sudo pacman -Syu
flatpak update --user
flatpak update --system
