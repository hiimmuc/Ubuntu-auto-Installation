#!/usr/bin/env bash
set -euo pipefail

# CUDA 12.8.1 + NVIDIA Container Toolkit 1.19.1

UBUNTU_VERSION=$(. /etc/os-release && echo "$VERSION_ID")

# ── CUDA 12.8.1 Drivers ───────────────────────────────────────────────────────
echo "==> Installing CUDA 12.8.1 for Ubuntu ${UBUNTU_VERSION}..."

mkdir -p ~/Downloads && cd ~/Downloads

case "$UBUNTU_VERSION" in
    22.04)
        CUDA_PIN_FILE="cuda-ubuntu2204.pin"
        CUDA_PIN_URL="https://developer.download.nvidia.com/compute/cuda/repos/ubuntu2204/x86_64/${CUDA_PIN_FILE}"
        CUDA_DEB_URL="https://developer.download.nvidia.com/compute/cuda/12.8.1/local_installers/cuda-repo-ubuntu2204-12-8-local_12.8.1-570.124.06-1_amd64.deb"
        CUDA_KEYRING_DIR="/var/cuda-repo-ubuntu2204-12-8-local"
        ;;
    24.04)
        CUDA_PIN_FILE="cuda-ubuntu2404.pin"
        CUDA_PIN_URL="https://developer.download.nvidia.com/compute/cuda/repos/ubuntu2404/x86_64/${CUDA_PIN_FILE}"
        CUDA_DEB_URL="https://developer.download.nvidia.com/compute/cuda/12.8.1/local_installers/cuda-repo-ubuntu2404-12-8-local_12.8.1-570.124.06-1_amd64.deb"
        CUDA_KEYRING_DIR="/var/cuda-repo-ubuntu2404-12-8-local"
        ;;
    *)
        echo "ERROR: Ubuntu ${UBUNTU_VERSION} is not supported for CUDA 12.8. Use 22.04 or 24.04."
        exit 1
        ;;
esac

wget "$CUDA_PIN_URL"
sudo mv "$CUDA_PIN_FILE" /etc/apt/preferences.d/cuda-repository-pin-600

wget "$CUDA_DEB_URL" -O cuda-repo.deb
sudo dpkg -i cuda-repo.deb
sudo cp "${CUDA_KEYRING_DIR}"/cuda-*-keyring.gpg /usr/share/keyrings/
rm cuda-repo.deb

sudo apt-get update -y
sudo apt-get install -y cuda-toolkit-12-8 nvidia-open
sudo apt-get install -y nvidia-cuda-toolkit

echo 'export PATH=/usr/local/cuda-12.8/bin${PATH:+:${PATH}}' >> ~/.bashrc
echo 'export LD_LIBRARY_PATH=/usr/local/cuda-12.8/lib64${LD_LIBRARY_PATH:+:${LD_LIBRARY_PATH}}' >> ~/.bashrc

# ── NVIDIA Container Toolkit 1.19.1 ──────────────────────────────────────────
echo "==> Installing NVIDIA Container Toolkit 1.19.1..."
sudo apt-get install -y ca-certificates curl gnupg2

curl -fsSL https://nvidia.github.io/libnvidia-container/gpgkey \
    | sudo gpg --dearmor -o /usr/share/keyrings/nvidia-container-toolkit-keyring.gpg

curl -sL https://nvidia.github.io/libnvidia-container/stable/deb/nvidia-container-toolkit.list \
    | sed 's#deb https://#deb [signed-by=/usr/share/keyrings/nvidia-container-toolkit-keyring.gpg] https://#g' \
    | sudo tee /etc/apt/sources.list.d/nvidia-container-toolkit.list > /dev/null

sudo apt-get update -y
NVIDIA_CTK_VERSION=1.19.1-1
sudo apt-get install -y \
    nvidia-container-toolkit=${NVIDIA_CTK_VERSION} \
    nvidia-container-toolkit-base=${NVIDIA_CTK_VERSION} \
    libnvidia-container-tools=${NVIDIA_CTK_VERSION} \
    libnvidia-container1=${NVIDIA_CTK_VERSION}

echo "==> Configuring Docker runtime..."
sudo nvidia-ctk runtime configure --runtime=docker
sudo systemctl restart docker

echo ""
echo "==> Done. Reboot required to load NVIDIA drivers."
echo "    After reboot: nvidia-smi"
echo "    Docker GPU test: docker run --rm --gpus all nvidia/cuda:12.8.0-base-ubuntu22.04 nvidia-smi"
