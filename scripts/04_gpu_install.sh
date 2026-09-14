```bash
#!/usr/bin/env bash
set -euo pipefail

# ==============================================================================
# CUDA + NVIDIA Container Toolkit installer
#
# Usage:
#   ./install_cuda.sh           # CUDA 13.0.1 + CTK 1.20.0
#   ./install_cuda.sh 12.8      # CUDA 12.8.1 + CTK 1.19.1
#   ./install_cuda.sh 13.0      # CUDA 13.0.1 + CTK 1.20.0
#
# Supported Ubuntu:
#   22.04
#   24.04
# ==============================================================================

CUDA_VERSION="${1:-13.0}"

UBUNTU_VERSION=$(. /etc/os-release && echo "$VERSION_ID")

case "$CUDA_VERSION" in
    12.8)
        CUDA_MAJOR_MINOR="12-8"
        CUDA_VERSION_FULL="12.8.1"
        NVIDIA_CTK_VERSION="1.19.1-1"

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
                echo "ERROR: Ubuntu ${UBUNTU_VERSION} is not supported for CUDA 12.8."
                echo "       Supported versions: 22.04, 24.04"
                exit 1
                ;;
        esac

        CUDA_TOOLKIT_PACKAGE="cuda-toolkit-12-8"
        CUDA_PATH="/usr/local/cuda-12.8"
        DOCKER_TEST_IMAGE="nvidia/cuda:12.8.0-base-ubuntu22.04"
        ;;

    13.0)
        CUDA_MAJOR_MINOR="13-0"
        CUDA_VERSION_FULL="13.0.1"
        NVIDIA_CTK_VERSION="1.20.0-1"

        case "$UBUNTU_VERSION" in
            22.04)
                CUDA_PIN_FILE="cuda-ubuntu2204.pin"
                CUDA_PIN_URL="https://developer.download.nvidia.com/compute/cuda/repos/ubuntu2204/x86_64/${CUDA_PIN_FILE}"
                CUDA_DEB_URL="https://developer.download.nvidia.com/compute/cuda/13.0.1/local_installers/cuda-repo-ubuntu2204-13-0-local_13.0.1-580.82.07-1_amd64.deb"
                CUDA_KEYRING_DIR="/var/cuda-repo-ubuntu2204-13-0-local"
                ;;
            24.04)
                CUDA_PIN_FILE="cuda-ubuntu2404.pin"
                CUDA_PIN_URL="https://developer.download.nvidia.com/compute/cuda/repos/ubuntu2404/x86_64/${CUDA_PIN_FILE}"
                CUDA_DEB_URL="https://developer.download.nvidia.com/compute/cuda/13.0.1/local_installers/cuda-repo-ubuntu2404-13-0-local_13.0.1-580.82.07-1_amd64.deb"
                CUDA_KEYRING_DIR="/var/cuda-repo-ubuntu2404-13-0-local"
                ;;
            *)
                echo "ERROR: Ubuntu ${UBUNTU_VERSION} is not supported for CUDA 13.0."
                echo "       Supported versions: 22.04, 24.04"
                exit 1
                ;;
        esac

        CUDA_TOOLKIT_PACKAGE="cuda-toolkit-13-0"
        CUDA_PATH="/usr/local/cuda-13.0"
        DOCKER_TEST_IMAGE="nvidia/cuda:13.0.1-base-ubuntu22.04"
        ;;

    *)
        echo "ERROR: Unsupported CUDA version: ${CUDA_VERSION}"
        echo ""
        echo "Usage:"
        echo "  $0 12.8    # CUDA 12.8.1 + NVIDIA Container Toolkit 1.19.1"
        echo "  $0 13.0    # CUDA 13.0.1 + NVIDIA Container Toolkit 1.20.0"
        exit 1
        ;;
esac

echo "=============================================================================="
echo "CUDA Installation"
echo "=============================================================================="
echo "Ubuntu:             ${UBUNTU_VERSION}"
echo "CUDA:               ${CUDA_VERSION_FULL}"
echo "CUDA Toolkit:       ${CUDA_TOOLKIT_PACKAGE}"
echo "Container Toolkit:  ${NVIDIA_CTK_VERSION}"
echo "=============================================================================="
echo ""

# ==============================================================================
# CUDA Toolkit
# ==============================================================================

echo "==> Installing CUDA ${CUDA_VERSION_FULL} for Ubuntu ${UBUNTU_VERSION}..."

mkdir -p ~/Downloads
cd ~/Downloads

wget "$CUDA_PIN_URL"
sudo mv "$CUDA_PIN_FILE" /etc/apt/preferences.d/cuda-repository-pin-600

wget "$CUDA_DEB_URL" -O cuda-repo.deb
sudo dpkg -i cuda-repo.deb

sudo cp "${CUDA_KEYRING_DIR}"/cuda-*-keyring.gpg /usr/share/keyrings/

rm cuda-repo.deb

sudo apt-get update -y

# Install NVIDIA open driver + CUDA toolkit.
sudo apt-get install -y \
    cuda-toolkit-${CUDA_MAJOR_MINOR} \
    nvidia-open

# ==============================================================================
# Environment
# ==============================================================================

echo "==> Configuring CUDA environment..."

CUDA_BASHRC_MARKER="# CUDA ${CUDA_VERSION_FULL}"

if ! grep -qF "$CUDA_BASHRC_MARKER" ~/.bashrc; then
    cat >> ~/.bashrc <<EOF

${CUDA_BASHRC_MARKER}
export PATH=${CUDA_PATH}/bin\${PATH:+:\${PATH}}
export LD_LIBRARY_PATH=${CUDA_PATH}/lib64\${LD_LIBRARY_PATH:+:\${LD_LIBRARY_PATH}}
EOF
fi

# Make CUDA available to the current shell too.
export PATH="${CUDA_PATH}/bin:${PATH}"
export LD_LIBRARY_PATH="${CUDA_PATH}/lib64${LD_LIBRARY_PATH:+:${LD_LIBRARY_PATH}}"

# ==============================================================================
# NVIDIA Container Toolkit
# ==============================================================================

echo "==> Installing NVIDIA Container Toolkit ${NVIDIA_CTK_VERSION}..."

sudo apt-get install -y \
    ca-certificates \
    curl \
    gnupg2

curl -fsSL https://nvidia.github.io/libnvidia-container/gpgkey \
    | sudo gpg --dearmor -o /usr/share/keyrings/nvidia-container-toolkit-keyring.gpg

curl -sL https://nvidia.github.io/libnvidia-container/stable/deb/nvidia-container-toolkit.list \
    | sed 's#deb https://#deb [signed-by=/usr/share/keyrings/nvidia-container-toolkit-keyring.gpg] https://#g' \
    | sudo tee /etc/apt/sources.list.d/nvidia-container-toolkit.list > /dev/null

sudo apt-get update -y

sudo apt-get install -y \
    nvidia-container-toolkit=${NVIDIA_CTK_VERSION} \
    nvidia-container-toolkit-base=${NVIDIA_CTK_VERSION} \
    libnvidia-container-tools=${NVIDIA_CTK_VERSION} \
    libnvidia-container1=${NVIDIA_CTK_VERSION}

# ==============================================================================
# Docker runtime
# ==============================================================================

echo "==> Configuring Docker NVIDIA runtime..."

sudo nvidia-ctk runtime configure --runtime=docker
sudo systemctl restart docker

# ==============================================================================
# Summary
# ==============================================================================

echo ""
echo "=============================================================================="
echo "Installation complete"
echo "=============================================================================="
echo "CUDA:               ${CUDA_VERSION_FULL}"
echo "CUDA path:          ${CUDA_PATH}"
echo "Container Toolkit:  ${NVIDIA_CTK_VERSION}"
echo ""
echo "Reboot is recommended to load the NVIDIA driver."
echo ""
echo "After reboot:"
echo "  nvidia-smi"
echo "  nvcc --version"
echo ""
echo "Docker GPU test:"
echo "  docker run --rm --gpus all ${DOCKER_TEST_IMAGE} nvidia-smi"
echo "=============================================================================="
```

