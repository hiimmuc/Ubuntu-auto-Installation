#!/bin/bash
# Stage 3b: CUDA 22.04 drivers installation

set -e

echo "Installing CUDA drivers for Ubuntu 22.04..."
echo "CUDA Version: 12.4"

# Set up CUDA repository
echo "Adding CUDA repository..."
wget -q https://developer.download.nvidia.com/compute/cuda/repos/ubuntu2204/x86_64/cuda-ubuntu2204.pin
sudo mv cuda-ubuntu2204.pin /etc/apt/preferences.d/cuda-repository-pin-600

# Download and install CUDA repository package
echo "Downloading CUDA repository package..."
wget -q https://developer.download.nvidia.com/compute/cuda/12.4.1/local_installers/cuda-repo-ubuntu2204-12-4-local_12.4.1-550.54.15-1_amd64.deb -O cuda-repo.deb

echo "Installing CUDA repository..."
sudo dpkg -i cuda-repo.deb
sudo cp /var/cuda-repo-ubuntu2204-12-4-local/cuda-*-keyring.gpg /usr/share/keyrings/
rm cuda-repo.deb

# Update and install CUDA
echo "Updating package lists..."
sudo apt-get update

echo "Installing CUDA toolkit..."
sudo apt-get install -y cuda-toolkit-12-4

echo "Installing CUDA drivers..."
sudo apt-get install -y cuda-drivers

echo "Adding CUDA to PATH..."
echo 'export PATH=/usr/local/cuda-12.4/bin${PATH:+:${PATH}}' >> ~/.bashrc
echo 'export LD_LIBRARY_PATH=/usr/local/cuda-12.4/lib64${LD_LIBRARY_PATH:+:${LD_LIBRARY_PATH}}' >> ~/.bashrc

echo "CUDA installation completed successfully!"
echo "Note: Run 'source ~/.bashrc' to update environment"
echo "Verify installation with: nvcc --version"
