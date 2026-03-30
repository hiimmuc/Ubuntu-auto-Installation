#!/bin/bash
# Stage 7: OpenCV installation (time-consuming)

set -e

echo "Installing OpenCV..."
echo "This process will take 15-30 minutes depending on system specs"

# Install dependencies
echo "Installing OpenCV dependencies..."
sudo apt-get update
sudo apt-get install -y \
    build-essential cmake git libgtk-3-dev pkg-config \
    libavcodec-dev libavformat-dev libswscale-dev libv4l-dev \
    libxvidcore-dev libx264-dev openexr libatlas-base-dev \
    libopenexr-dev libgstreamer-plugins-base1.0-dev \
    libgstreamer1.0-dev python3-dev python3-numpy libtbb2 \
    libtbb-dev libjpeg-dev libpng-dev libtiff-dev libdc1394-dev gfortran

# Create build directories
echo "Setting up build environment..."
mkdir -p ~/opencv_build
cd ~/opencv_build

# Clone repositories (if not already present)
if [[ ! -d "opencv" ]]; then
    echo "Cloning OpenCV repository..."
    git clone --depth 1 https://github.com/opencv/opencv.git
fi

if [[ ! -d "opencv_contrib" ]]; then
    echo "Cloning OpenCV contrib modules..."
    git clone --depth 1 https://github.com/opencv/opencv_contrib.git
fi

# Build OpenCV
echo "Building OpenCV (this may take a while)..."
mkdir -p opencv/build
cd opencv/build

cmake \
    -D CMAKE_BUILD_TYPE=Release \
    -D CMAKE_INSTALL_PREFIX=/usr/local \
    -D INSTALL_C_EXAMPLES=ON \
    -D INSTALL_PYTHON_EXAMPLES=ON \
    -D OPENCV_GENERATE_PKGCONFIG=ON \
    -D BUILD_EXAMPLES=ON \
    -D OPENCV_EXTRA_MODULES_PATH=~/opencv_build/opencv_contrib/modules \
    ..

# Determine number of cores for parallel build (use environment variable if set)
CORES=${CPU_CORES:-$(nproc)}
# Limit to reasonable value if system has many cores
if [[ $CORES -gt 8 ]]; then
    CORES=$((CORES / 2))  # Use half to avoid memory issues
fi
echo "Building with $CORES parallel jobs..."
make -j"$CORES"

# Install
echo "Installing OpenCV..."
sudo make install

# Verify installation
echo "Verifying OpenCV installation..."
pkg-config --modversion opencv4

echo "OpenCV installation completed successfully!"
echo "OpenCV version: $(pkg-config --modversion opencv4 2>/dev/null || echo 'Unable to verify')"
