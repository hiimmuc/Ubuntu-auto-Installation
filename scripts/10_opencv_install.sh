#!/usr/bin/env bash
set -euo pipefail

echo "==> Installing OpenCV dependencies..."
sudo apt-get update -y
sudo apt-get install -y \
    build-essential cmake git \
    libgtk-3-dev pkg-config \
    libavcodec-dev libavformat-dev libswscale-dev libv4l-dev \
    libxvidcore-dev libx264-dev openexr \
    libatlas-base-dev libopenexr-dev \
    libgstreamer-plugins-base1.0-dev libgstreamer1.0-dev \
    python3-dev python3-numpy \
    libtbb2 libtbb-dev \
    libjpeg-dev libpng-dev libtiff-dev libdc1394-dev gfortran

echo "==> Cloning OpenCV repositories..."
mkdir -p ~/opencv_build && cd ~/opencv_build

[[ -d "opencv" ]]        || git clone --depth 1 https://github.com/opencv/opencv.git
[[ -d "opencv_contrib" ]] || git clone --depth 1 https://github.com/opencv/opencv_contrib.git

echo "==> Building OpenCV (this may take 15-30 minutes)..."
mkdir -p opencv/build && cd opencv/build

cmake \
    -D CMAKE_BUILD_TYPE=Release \
    -D CMAKE_INSTALL_PREFIX=/usr/local \
    -D INSTALL_C_EXAMPLES=ON \
    -D INSTALL_PYTHON_EXAMPLES=ON \
    -D OPENCV_GENERATE_PKGCONFIG=ON \
    -D BUILD_EXAMPLES=ON \
    -D OPENCV_EXTRA_MODULES_PATH=~/opencv_build/opencv_contrib/modules \
    ..

CORES=$(nproc)
# Use half the cores to avoid OOM on large builds
[[ $CORES -gt 4 ]] && CORES=$((CORES / 2))
echo "==> Building with ${CORES} parallel jobs..."
make -j"$CORES"

echo "==> Installing OpenCV..."
sudo make install

echo ""
echo "==> Done. OpenCV version: $(pkg-config --modversion opencv4 2>/dev/null || echo 'verify with: pkg-config --modversion opencv4')"
