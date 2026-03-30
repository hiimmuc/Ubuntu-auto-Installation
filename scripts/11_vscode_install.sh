#!/bin/bash
# Stage 11: Visual Studio Code installation

set -e

echo "Installing Visual Studio Code..."

# Install dependencies
echo "Installing dependencies..."
sudo apt-get install -y ca-certificates curl wget gpg

# Add Microsoft GPG key
echo "Adding Microsoft GPG key..."
wget -qO- https://packages.microsoft.com/keys/microsoft.asc | \
    gpg --dearmor > /tmp/packages.microsoft.gpg
sudo install -D -o root -g root -m 644 /tmp/packages.microsoft.gpg \
    /etc/apt/keyrings/packages.microsoft.gpg
rm /tmp/packages.microsoft.gpg

# Add VSCode repository
echo "Adding VSCode repository..."
echo "deb [arch=amd64,arm64,armhf signed-by=/etc/apt/keyrings/packages.microsoft.gpg] https://packages.microsoft.com/repos/code stable main" | \
    sudo tee /etc/apt/sources.list.d/vscode.list > /dev/null

# Install transport mechanism
echo "Installing apt-transport-https..."
sudo apt-get update
sudo apt-get install -y apt-transport-https

# Install VSCode
echo "Installing Visual Studio Code..."
sudo apt-get install -y code

echo "Visual Studio Code installation completed successfully!"
echo "Start VSCode with: code"
