#!/usr/bin/env bash
set -euo pipefail

echo "==> Adding Bamboo IBUS PPA..."
sudo add-apt-repository ppa:bamboo-engine/ibus-bamboo -y

echo "==> Installing IBUS + Bamboo..."
sudo apt-get update -y
sudo apt-get install -y ibus ibus-bamboo --install-recommends

echo "==> Restarting IBUS..."
ibus restart

echo "==> Configuring default input method..."
env DCONF_PROFILE=ibus dconf write /desktop/ibus/general/preload-engines "['BambooUs', 'Bamboo']" 2>/dev/null || true
gsettings set org.gnome.desktop.input-sources sources "[('xkb', 'us'), ('ibus', 'Bamboo')]" 2>/dev/null || true

echo ""
echo "==> Done. Switch input method with: Ctrl+Space or Super+Space"
echo "    You may need to restart your session for changes to take effect."
