#!/bin/bash
# Stage 4: NVIDIA Container Toolkit installation

set -e

echo "Installing NVIDIA Container Toolkit..."

# Add GPG key
echo "Adding NVIDIA GPG key..."
sudo mkdir -p /etc/apt/keyrings
curl -fsSL https://nvidia.github.io/libnvidia-container/gpgkey | \
    sudo gpg --dearmor -o /usr/share/keyrings/nvidia-container-toolkit-keyring.gpg

# Add repository
echo "Adding NVIDIA Container Toolkit repository..."
curl -s -L https://nvidia.github.io/libnvidia-container/stable/deb/nvidia-container-toolkit.list | \
    sed 's#deb https://#deb [signed-by=/usr/share/keyrings/nvidia-container-toolkit-keyring.gpg] https://#g' | \
    sudo tee /etc/apt/sources.list.d/nvidia-container-toolkit.list > /dev/null

# Enable experimental repo
sudo sed -i -e '/experimental/ s/^#//g' /etc/apt/sources.list.d/nvidia-container-toolkit.list

# Install
echo "Installing package..."
sudo apt-get update
sudo apt-get install -y nvidia-container-toolkit

# Configure Docker runtime
echo "Configuring Docker runtime..."
sudo nvidia-ctk runtime configure --runtime=docker
sudo systemctl restart docker

echo "NVIDIA Container Toolkit installation completed successfully!"
echo "Verify installation with: docker run --rm --runtime=nvidia nvidia/cuda:12.6.0-runtime-ubuntu22.04 nvidia-smi"
