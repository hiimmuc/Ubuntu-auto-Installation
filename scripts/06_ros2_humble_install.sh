#!/usr/bin/env bash
set -euo pipefail

echo "==> Setting locale..."
sudo apt-get update -y
sudo apt-get install -y locales
sudo locale-gen en_US en_US.UTF-8
sudo update-locale LC_ALL=en_US.UTF-8 LANG=en_US.UTF-8
export LANG=en_US.UTF-8
locale

echo "==> Enabling universe repository..."
sudo apt-get install -y software-properties-common
sudo add-apt-repository universe -y

echo "==> Adding ROS 2 repository..."
sudo apt-get update -y
sudo apt-get install -y curl

ROS_APT_SOURCE_VERSION=$(curl -s https://api.github.com/repos/ros-infrastructure/ros-apt-source/releases/latest \
    | grep -F "tag_name" | awk -F'"' '{print $4}')
[[ -z "$ROS_APT_SOURCE_VERSION" ]] && ROS_APT_SOURCE_VERSION="0.0.1"

UBUNTU_CODENAME=$(. /etc/os-release && echo "${UBUNTU_CODENAME:-${VERSION_CODENAME}}")
curl -L -o /tmp/ros2-apt-source.deb \
    "https://github.com/ros-infrastructure/ros-apt-source/releases/download/${ROS_APT_SOURCE_VERSION}/ros2-apt-source_${ROS_APT_SOURCE_VERSION}.${UBUNTU_CODENAME}_all.deb"
sudo dpkg -i /tmp/ros2-apt-source.deb
rm /tmp/ros2-apt-source.deb

echo "==> Installing ROS 2 Humble Desktop..."
sudo apt-get update -y
sudo apt-get install -y ros-humble-desktop ros-dev-tools

echo "==> Adding ROS 2 setup to bashrc..."
grep -qF "source /opt/ros/humble/setup.bash" ~/.bashrc \
    || echo "source /opt/ros/humble/setup.bash" >> ~/.bashrc

echo ""
echo "==> Done. Run: source ~/.bashrc"
echo "    Verify: ros2 --version"
