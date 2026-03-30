#!/bin/bash
# Stage 9: Bamboo IBUS Vietnamese Input Method installation

set -e

echo "Installing Bamboo IBUS Vietnamese Input Method..."

# Add repository
echo "Adding Bamboo IBUS PPA..."
sudo add-apt-repository ppa:bamboo-engine/ibus-bamboo -y

# Install
echo "Updating package lists..."
sudo apt-get update

echo "Installing IBUS and Bamboo..."
sudo apt-get install -y ibus ibus-bamboo --install-recommends

# Restart IBUS
echo "Restarting IBUS daemon..."
ibus restart

# Configure default input method (GNOME)
echo "Configuring GNOME input settings..."
env DCONF_PROFILE=ibus dconf write /desktop/ibus/general/preload-engines "['BambooUs', 'Bamboo']" 2>/dev/null || true
gsettings set org.gnome.desktop.input-sources sources "[('xkb', 'us'), ('ibus', 'Bamboo')]" 2>/dev/null || true

echo "Bamboo IBUS installation completed successfully!"
echo "Note: You may need to restart your system for changes to take effect"
echo "Switch input method with: Ctrl+Space or Super+Space"
