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
    ca-certificates \
    clang \
    cargo \
    linux-headers-$(uname -r) \
    linux-headers-generic

echo "Installing utilities and compression tools..."
sudo apt-get install -y --no-install-recommends \
    sharutils \
    uudeview \
    mpack \
    arj \
    cabextract \
    exfat-fuse \
    ntfs-3g \
    samba-common-bin \
    neofetch

echo "Installing system libraries..."
sudo apt-get install -y --no-install-recommends \
    libc6-i386 \
    libc6-x32 \
    libu2f-udev \
    default-jdk \
    libtbb2 \
    libtbb-dev \
    libjpeg-dev \
    libpng-dev \
    libtiff-dev \
    libdc1394-dev \
    gfortran \
    libatlas-base-dev \
    libopenexr-dev \
    libgstreamer-plugins-base1.0-dev \
    libgstreamer1.0-dev \
    gstreamer1.0-vaapi \
    libavcodec-dev \
    libavformat-dev \
    libswscale-dev \
    libv4l-dev \
    libxvidcore-dev \
    libx264-dev \
    openexr

echo "Cleaning up..."
sudo apt-get autoremove -y
sudo apt-get clean

echo "System update completed successfully!"
