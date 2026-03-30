#!/bin/bash
# Stage 8: Intel RealSense installation

set -e

echo "Installing Intel RealSense SDK 2.0..."

# Add GPG key
echo "Adding Intel RealSense GPG key..."
sudo mkdir -p /etc/apt/keyrings
curl -sSf https://librealsense.intel.com/Debian/librealsense.pgg | \
    sudo tee /etc/apt/keyrings/librealsense.gpg > /dev/null

# Add repository
echo "Adding Intel RealSense repository..."
UBUNTU_CODENAME=$(lsb_release -cs)
echo "deb [signed-by=/etc/apt/keyrings/librealsense.gpg] https://librealsense.intel.com/Debian/apt-repo $UBUNTU_CODENAME main" | \
    sudo tee /etc/apt/sources.list.d/librealsense.list > /dev/null

# Update and install
echo "Updating package lists..."
sudo apt-get update

echo "Installing librealsense2..."
sudo apt-get install -y \
    librealsense2-dkms \
    librealsense2-utils \
    librealsense2-dev \
    librealsense2-dbg

# Install ROS 2 packages (if ROS 2 is installed)
if [[ -f "/opt/ros/humble/setup.bash" ]]; then
    echo "Installing ROS 2 Humble RealSense packages..."
    sudo apt-get install -y \
        ros-humble-librealsense2 \
        ros-humble-realsense2-camera \
        ros-humble-realsense2-description 2>/dev/null || \
        echo "Warning: Some ROS 2 RealSense packages may not be available"
else
    echo "ROS 2 not detected, skipping ROS packages"
fi

echo "Intel RealSense installation completed successfully!"
echo "Verify installation with: rs-enumerate-devices"
