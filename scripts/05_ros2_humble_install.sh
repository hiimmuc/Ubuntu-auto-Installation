#!/bin/bash
# Stage 5: ROS 2 Humble installation

set -e

echo "Installing ROS 2 Humble..."

# Set locale
echo "Setting locale to en_US.UTF-8..."
sudo apt-get update
sudo apt-get install -y locales
sudo locale-gen en_US en_US.UTF-8
sudo update-locale LC_ALL=en_US.UTF-8 LANG=en_US.UTF-8
export LANG=en_US.UTF-8

# Verify locale
locale

# Add universe repository
echo "Enabling universe repository..."
sudo apt-get install -y software-properties-common
sudo add-apt-repository universe -y

# Add ROS 2 GPG key and repository
echo "Adding ROS 2 repository..."
sudo apt-get update
sudo apt-get install -y curl
export ROS_APT_SOURCE_VERSION=$(curl -s https://api.github.com/repos/ros-infrastructure/ros-apt-source/releases/latest | \
    grep -F "tag_name" | awk -F'"' '{print $4}')

if [[ -z "$ROS_APT_SOURCE_VERSION" ]]; then
    echo "Warning: Could not fetch latest ROS APT source version"
    ROS_APT_SOURCE_VERSION="0.0.1"
fi

UBUNTU_CODENAME=$(. /etc/os-release && echo ${UBUNTU_CODENAME:-${VERSION_CODENAME}})
curl -L -o /tmp/ros2-apt-source.deb \
    "https://github.com/ros-infrastructure/ros-apt-source/releases/download/${ROS_APT_SOURCE_VERSION}/ros2-apt-source_${ROS_APT_SOURCE_VERSION}.${UBUNTU_CODENAME}_all.deb"

sudo dpkg -i /tmp/ros2-apt-source.deb
rm /tmp/ros2-apt-source.deb

# Install ROS 2 Humble
echo "Updating package lists..."
sudo apt-get update

echo "Installing ROS 2 Humble Desktop..."
sudo apt-get install -y ros-humble-desktop

echo "Installing ROS 2 development tools..."
sudo apt-get install -y ros-dev-tools

# Source setup script
echo "Adding ROS 2 setup to bashrc..."
echo "source /opt/ros/humble/setup.bash" >> ~/.bashrc

echo "ROS 2 Humble installation completed successfully!"
echo "Note: Run 'source ~/.bashrc' or 'source /opt/ros/humble/setup.bash' to use ROS 2"
echo "Verify installation with: ros2 --version"
