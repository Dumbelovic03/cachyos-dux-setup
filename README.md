# CachyOS + Dux Setup

## Prerequisites

- CachyOS
- Niri selected during installation
- Limine bootloader

## Installation

Open Alacritty and run:

```bash
sudo pacman -S --needed git
git clone https://github.com/Dumbelovic03/cachyos-dux-setup.git
cd cachyos-dux-setup
bash install.sh
```

Select applications, then reboot when installation completes. Tailscale login is manual (`sudo tailscale up`).

