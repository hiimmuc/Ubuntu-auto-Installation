# Ubuntu System Setup Scripts

Comprehensive installation pipeline for setting up a fresh Ubuntu system with essential development tools, CUDA support, ROS 2, and more.

## 🚀 Quick Start

```bash
cd ~/Downloads/scripts
bash install.sh
```

The master script will:
1. **Automatically detect system information** (Ubuntu version, hardware, GPU, CPU cores, memory)
2. **Auto-select appropriate CUDA version** for your Ubuntu release
3. **Guide you through 12 installation stages** with Y/N prompts

## 📊 System Detection

At startup, `install.sh` displays:
- **OS**: Ubuntu version and codename
- **CPU**: Number of cores (used for parallel builds)
- **Memory**: Total RAM available
- **Architecture**: x86_64, ARM, etc.
- **GPU**: NVIDIA, AMD, Intel, or CPU-only
- **Disk**: Available space on root partition

This information helps the installer:
- Choose compatible packages
- Optimize build performance
- Prevent resource exhaustion
- Select appropriate CUDA version

## Installation Stages

### Stage 1: System Basics (01_basics_install.sh)
- System updates and upgrades
- Development tools (build-essential, gcc, g++, cmake, git, etc.)
- Python 3 development
- Multimedia libraries
- System utilities and compression tools

### Stage 2: Docker (02_docker_install.sh)
- Removes conflicting packages
- Installs latest Docker CE
- Enables Docker service
- Tests Docker installation

### Stage 3: CUDA Drivers (03_cuda_*.sh)
**Auto-selected based on detected Ubuntu version:**
- `03_cuda_2004_drivers_install.sh` - Ubuntu 20.04 (CUDA 12.6)
- `03_cuda_2204_drivers_install.sh` - Ubuntu 22.04 (CUDA 12.4)
- `03_cuda_2404_drivers_install.sh` - Ubuntu 24.04 (CUDA 12.6)

### Stage 4: NVIDIA Container Toolkit (04_cuda_container_toolkit.sh)
- GPU support for Docker containers
- Requires Docker + CUDA

### Stage 5: ROS 2 Humble (05_ros2_humble_install.sh)
- Robot Operating System 2
- Development tools
- Locale configuration

### Stage 6: Miniconda (06_miniconda_install.sh)
- Python package manager and environment
- Conda environment creation

### Stage 7: OpenCV (07_opencv_install.sh)
- Computer vision library
- **Time-consuming installation (15-30 minutes)**
- Built from source with CUDA support
- **Intelligently scales** build threads based on CPU cores and memory

### Stage 8: Intel RealSense (08_realsense_ros2_install.sh)
- Depth camera SDK
- ROS 2 integration
- Requires ROS 2 Humble

### Stage 9: Bamboo IBUS (09_bamboo_ibus_install.sh)
- Vietnamese keyboard input method
- GNOME integration

### Stage 10: Terminal Customization (10_terminal_customize.sh)
- Homebrew (linuxbrew)
- Oh-my-Posh prompt
- Nerd fonts installation

### Stage 11: Visual Studio Code (11_vscode_install.sh)
- Code editor installation
- Microsoft repository setup

## Individual Script Usage

Run any script individually:

```bash
bash 01_basics_install.sh
bash 02_docker_install.sh
bash 05_ros2_humble_install.sh
# etc...
```

## System Requirements

- Fresh Ubuntu 20.04, 22.04, or 24.04 LTS
- Internet connection
- Sudo access
- 50+ GB free disk space (especially for OpenCV compilation)
- GPU (optional, for CUDA support)

## Usage Tips

### After Installation

1. Reload shell:
   ```bash
   exec bash
   ```

2. Add user to docker group (optional, for non-root Docker):
   ```bash
   sudo usermod -aG docker $USER
   ```

3. Verify ROS 2:
   ```bash
   source ~/.bashrc
   ros2 --version
   ```

4. Test CUDA:
   ```bash
   nvcc --version
   ```

### Troubleshooting

- **Docker permission denied**: Add user to docker group or use `sudo docker`
- **CUDA not found**: Run `source ~/.bashrc` after installation
- **ROS 2 not found**: Ensure locale is UTF-8 and run `source /opt/ros/humble/setup.bash`
- **OpenCV build fails**: Check disk space and compiler errors
- **Out of memory during OpenCV build**: System will use half available cores to reduce memory pressure

## Configuration

### Git Configuration

During installation, you'll be prompted for:
- Git user name
- Git email

Or set manually:
```bash
git config --global user.name "Your Name"
git config --global user.email "your@email.com"
```

## Cleanup

Remove old installation scripts and CUDA .deb files:
```bash
bash CLEANUP.sh
```

This will:
- Remove old script versions
- Free up 3+ GB by removing CUDA .deb files
- Keep only the new refactored scripts

## Logs

View installation log:
```bash
cat ~/.setup_installation.log
```

## Notes

- Most scripts use `set -e` to exit on errors
- All scripts support re-running (checks for existing installations)
- System detection happens at startup
- OpenCV compilation is parallelized intelligently
- Some installations may require system restart
- Terminal changes (Oh-my-Posh) require shell reload

## References

- [NVIDIA CUDA](https://developer.nvidia.com/cuda-toolkit)
- [ROS 2 Humble](https://docs.ros.org/en/humble/)
- [OpenCV](https://opencv.org/)
- [Docker](https://docs.docker.com/)
- [Miniconda](https://docs.conda.io/en/latest/miniconda.html)
- [Intel RealSense](https://github.com/IntelRealSense/librealsense)
- [Oh-my-Posh](https://ohmyposh.dev/)

## License

These scripts are provided as-is for Ubuntu system setup.
