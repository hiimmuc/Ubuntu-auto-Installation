#!/bin/bash
# Stage 1: System basics and essential packages

set -e

echo "Updating system packages..."
sudo apt-get update -y
sudo apt-get upgrade -y
sudo apt-get dist-upgrade -y

echo "Installing basic development tools..."
sudo apt-get install -y --no-install-recommends \
    software-properties-common \
    build-essential \
    curl \
    wget \
    git \
    vim \
    nano \
    tmux \
    htop \
    tree \
    file-roller \
    unzip \
    unrar \
    p7zip \
    p7zip-full \
    zip \
    xz-utils \
    gcc \
    g++ \
    make \
    cmake \
    pkg-config \
    bash-completion

echo "Installing development libraries..."
sudo apt-get install -y --no-install-recommends \
    libssl-dev \
    libbz2-dev \
    libsqlite3-dev \
    libncurses5-dev \
    libgdbm-dev \
    libgdbm-compat-dev \
    liblzma-dev \
    libreadline-dev \
    uuid-dev \
    libffi-dev \
    tk-dev \
    zlibc \
    zlib1g-dev

echo "Installing Python development..."
sudo apt-get install -y --no-install-recommends \
    python3-dev \
    python3-setuptools \
    python3-pip \
    python3-venv

echo "Installing multimedia and media tools..."
sudo apt-get install -y --no-install-recommends \
    ffmpeg \
    libasound-dev \
    portaudio19-dev \
    libportaudio2 \
    libportaudiocpp0 \
    libsndfile1 \
    sox \
    libfreetype6 \
    swig

echo "Installing system utilities..."
sudo apt-get install -y --no-install-recommends \
    procps \
    rsync \
    watch \
    gnome-tweaks \
    dconf-editor \
    ca-certificates \
    linux-headers-$(uname -r) \
    linux-headers-generic \
    net-tools \
    btop \
    obs-studio \
    flatpak \
    ntfs-3g

echo "Installing Node.js runtime via NVM..."
if command -v nvm &> /dev/null || [[ -s "$HOME/.nvm/nvm.sh" ]]; then
    echo "NVM already installed"
else
    curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.0/install.sh | bash
    export NVM_DIR="$HOME/.nvm"
    [[ -s "$NVM_DIR/nvm.sh" ]] && \. "$NVM_DIR/nvm.sh"
    nvm install node
    echo "NVM and Node.js installed successfully"
fi

echo "Installing npm (Node Package Manager)..."
sudo apt-get install -y --no-install-recommends npm

echo "Cleaning up..."
sudo apt-get autoremove -y
sudo apt-get clean

echo "Installing VLC via snap..."
sudo snap install vlc

echo "System update completed successfully!"
