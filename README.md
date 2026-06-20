# Ubuntu Auto-Installation

Installation pipeline for setting up a fresh Ubuntu system with development tools, Docker, NVIDIA CUDA, ROS 2, and more. The pipeline is driven by `install.sh`, which runs the stage scripts in `scripts/` and prompts before each stage.

## Quick Start

```bash
bash install.sh
```

`install.sh` will:

1. Display detected system information.
2. Prompt with a y/n question before each of the 10 stages.
3. Run only the stages you accept, logging everything to `~/.setup_installation.log`.

## System Detection

At startup, `install.sh` prints:

- Ubuntu version and codename
- Architecture (`uname -m`)
- CPU cores (`nproc`)
- Total memory
- GPU (whether an NVIDIA GPU is detected via `lspci`)
- Free disk space on the root partition

The detected Ubuntu version and codename are exported for the stage scripts (for example, the GPU stage uses the version to pick the right CUDA package).

## Installation Stages

### Stage 1: System Basics (`scripts/01_basics_install.sh`)
- Full system update, upgrade, dist-upgrade, autoremove
- Core apt packages: build tools (`build-essential`, `gcc`, `g++`, `clang`, `make`, `cmake`), `git`, `curl`, `wget`, editors, `tmux`, `htop`, compression tools, Python 3 dev, `default-jdk`, audio/video libraries, kernel headers, and more
- Node.js LTS via NodeSource
- `uv` / `uvx` (fast Python package manager), with `~/.local/bin` added to `PATH`
- Homebrew (Linuxbrew)

### Stage 2: Bamboo IBUS (`scripts/02_bamboo_ibus_install.sh`)
- Vietnamese keyboard input method via the `ibus-bamboo` PPA
- Configures IBUS and GNOME input sources
- Switch input with `Ctrl+Space` or `Super+Space`

### Stage 3: Docker (`scripts/03_docker_install.sh`)
- Removes conflicting Docker packages
- Installs Docker CE, CLI, containerd, Buildx, and Compose plugins from Docker's official repository
- Enables the Docker service and adds the current user to the `docker` group
- Verifies with `hello-world`

### Stage 4: GPU — CUDA + Container Toolkit (`scripts/04_gpu_install.sh`)
- Installs CUDA 12.8.1 (`cuda-toolkit-12-8` + `nvidia-open`)
- Installs NVIDIA Container Toolkit 1.19.1 and configures the Docker runtime
- Adds CUDA to `PATH` and `LD_LIBRARY_PATH` in `~/.bashrc`
- Supports Ubuntu 22.04 and 24.04 only
- Requires an NVIDIA GPU; a reboot is required before using CUDA

### Stage 5: Miniconda (`scripts/05_miniconda_install.sh`)
- Installs Miniconda to `~/miniconda3`
- Runs `conda init bash`

### Stage 6: ROS 2 Humble (`scripts/06_ros2_humble_install.sh`)
- Configures the `en_US.UTF-8` locale and enables the `universe` repository
- Adds the ROS 2 apt source and installs `ros-humble-desktop` and `ros-dev-tools`
- Sources `/opt/ros/humble/setup.bash` from `~/.bashrc`

### Stage 7: Git Setup (`scripts/07_setup_git.sh`)
- Prompts for Git user name and email
- Sets defaults: `init.defaultBranch main`, `pull.rebase false`, `core.editor vim`

### Stage 8: Visual Studio Code (`scripts/08_vscode_install.sh`)
- Adds the Microsoft repository and installs VS Code
- Installs every extension listed in `extensions-list.txt`

### Stage 9: Terminal Customization (`scripts/09_terminal_customize.sh`)
- Installs Homebrew if not already present
- Installs `oh-my-posh` and a set of Nerd Fonts
- Configures `~/.bashrc` to use the `space` oh-my-posh theme

### Stage 10: OpenCV (`scripts/10_opencv_install.sh`)
- Builds OpenCV (with `opencv_contrib`) from source and installs to `/usr/local`
- Takes roughly 15-30 minutes
- Uses half the CPU cores when more than 4 are available, to avoid running out of memory

## Individual Script Usage

Each stage can be run on its own:

```bash
bash scripts/01_basics_install.sh
bash scripts/03_docker_install.sh
bash scripts/06_ros2_humble_install.sh
```

## System Requirements

- Fresh Ubuntu install; the GPU stage (CUDA 12.8.1) supports Ubuntu 22.04 or 24.04 only
- Internet connection and sudo access
- An NVIDIA GPU for the GPU stage
- Ample free disk space, especially for the OpenCV build

## After Installation

1. Reload the shell environment:
   ```bash
   source ~/.bashrc
   ```
2. Reboot if CUDA was installed:
   ```bash
   sudo reboot
   ```
3. Log out and back in to use Docker without `sudo`.

### Verify

```bash
nvidia-smi              # GPU / driver
nvcc --version          # CUDA toolkit
docker run --rm --gpus all nvidia/cuda:12.8.0-base-ubuntu22.04 nvidia-smi
ros2 --version          # ROS 2
```

## Configuration Files

- `extensions-list.txt` — one VS Code extension ID per line, installed by Stage 8

## Logs

```bash
cat ~/.setup_installation.log
```

## Notes

- All scripts use `set -euo pipefail` and exit on error.
- Most scripts are safe to re-run; they skip work that is already done.
- Several stages append to `~/.bashrc` (PATH entries, ROS sourcing, oh-my-posh, conda).

## References

- [NVIDIA CUDA](https://developer.nvidia.com/cuda-toolkit)
- [NVIDIA Container Toolkit](https://github.com/NVIDIA/nvidia-container-toolkit)
- [ROS 2 Humble](https://docs.ros.org/en/humble/)
- [OpenCV](https://opencv.org/)
- [Docker](https://docs.docker.com/)
- [Miniconda](https://docs.conda.io/en/latest/miniconda.html)
- [uv](https://docs.astral.sh/uv/)
- [Homebrew](https://brew.sh/)
- [oh-my-posh](https://ohmyposh.dev/)
- [ibus-bamboo](https://github.com/BambooEngine/ibus-bamboo)
