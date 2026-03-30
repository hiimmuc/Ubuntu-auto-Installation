#!/bin/bash

# Comprehensive Ubuntu Setup Installation Pipeline
# This script orchestrates the installation of essential tools and packages

set -e  # Exit on error

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'  # No Color

LOG_FILE="$HOME/.setup_installation.log"

# Logging function
log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*" | tee -a "$LOG_FILE"
}

info() {
    echo -e "${GREEN}[INFO]${NC} $*" | tee -a "$LOG_FILE"
}

warn() {
    echo -e "${YELLOW}[WARN]${NC} $*" | tee -a "$LOG_FILE"
}

error() {
    echo -e "${RED}[ERROR]${NC} $*" | tee -a "$LOG_FILE"
}

section() {
    echo -e "${CYAN}$*${NC}" | tee -a "$LOG_FILE"
}

confirm() {
    local prompt="$1"
    local response
    while true; do
        read -p "$(echo -e ${YELLOW})$prompt (y/n)$(echo -e ${NC}): " response
        case "$response" in
            [yY][eE][sS]|[yY]) return 0 ;;
            [nN][oO]|[nN]) return 1 ;;
            *) echo "Please answer yes or no." ;;
        esac
    done
}

# System detection functions
detect_ubuntu_version() {
    if [[ -f /etc/os-release ]]; then
        . /etc/os-release
        echo "$VERSION_ID"
    else
        echo "unknown"
    fi
}

detect_ubuntu_codename() {
    if [[ -f /etc/os-release ]]; then
        . /etc/os-release
        echo "${UBUNTU_CODENAME:-${VERSION_CODENAME}}"
    else
        echo "unknown"
    fi
}

detect_cpu_cores() {
    nproc 2>/dev/null || echo "unknown"
}

detect_total_memory() {
    grep MemTotal /proc/meminfo 2>/dev/null | awk '{print int($2/1024/1024) "GB"}' || echo "unknown"
}

detect_architecture() {
    uname -m 2>/dev/null || echo "unknown"
}

detect_gpu() {
    if command -v lspci &> /dev/null; then
        if lspci | grep -i "VGA\|Display\|3D" | grep -qi nvidia; then
            echo "NVIDIA GPU detected"
            return 0
        elif lspci | grep -i "VGA\|Display\|3D" | grep -qi amd; then
            echo "AMD GPU detected"
            return 0
        elif lspci | grep -i "VGA\|Display\|3D" | grep -qi intel; then
            echo "Intel GPU detected"
            return 0
        fi
    fi
    echo "No dedicated GPU detected (using CPU)"
    return 1
}

detect_disk_space() {
    df -h / 2>/dev/null | awk 'NR==2 {print $4}' || echo "unknown"
}

display_system_info() {
    section "════════════════════════════════════════════════════════════"
    section "              SYSTEM INFORMATION"
    section "════════════════════════════════════════════════════════════"
    
    local ubuntu_version=$(detect_ubuntu_version)
    local ubuntu_codename=$(detect_ubuntu_codename)
    local cpu_cores=$(detect_cpu_cores)
    local memory=$(detect_total_memory)
    local arch=$(detect_architecture)
    local gpu=$(detect_gpu)
    local disk=$(detect_disk_space)
    
    echo -e "${BLUE}Operating System:${NC}" | tee -a "$LOG_FILE"
    info "  Ubuntu $ubuntu_version ($ubuntu_codename) LTS"
    
    echo -e "${BLUE}Hardware:${NC}" | tee -a "$LOG_FILE"
    info "  Architecture: $arch"
    info "  CPU Cores: $cpu_cores"
    info "  Total Memory: $memory"
    info "  GPU: $gpu"
    info "  Available Disk Space (root): $disk"
    
    section "════════════════════════════════════════════════════════════"
    echo ""
    
    # Store for use in scripts
    export UBUNTU_VERSION="$ubuntu_version"
    export UBUNTU_CODENAME="$ubuntu_codename"
    export CPU_CORES="$cpu_cores"
    export SYSTEM_MEMORY="$memory"
    export SYSTEM_ARCH="$arch"
}

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SCRIPTS_DIR="$SCRIPT_DIR/scripts"
cd "$SCRIPT_DIR"

# Check if running with required privileges
if [[ $EUID -ne 0 && ! -x /usr/bin/sudo ]]; then
    error "This script requires sudo. Please ensure sudo is installed."
    exit 1
fi

log "=========================================="
log "Ubuntu System Setup Installation Pipeline"
log "=========================================="
log "Log file: $LOG_FILE"
echo ""

# Display system information at start
display_system_info

# ============== STAGE 1: SYSTEM UPDATE ==============
if confirm "Stage 1: Update system packages?"; then
    info "Updating system packages..."
    if [[ -f "$SCRIPTS_DIR/01_basics_install.sh" ]]; then
        bash "$SCRIPTS_DIR/01_basics_install.sh" 2>&1 | tee -a "$LOG_FILE"
        info "System update completed."
    else
        error "01_basics_install.sh not found in $SCRIPTS_DIR"
        exit 1
    fi
else
    warn "Skipping system update"
fi

# ============== STAGE 2: GIT CONFIGURATION ==============
if confirm "Stage 2: Configure Git?"; then
    info "Configuring Git..."
    
    read -p "Enter Git user name [$(git config --global user.name || echo 'default')]: " git_name
    read -p "Enter Git email [$(git config --global user.email || echo 'default')]: " git_email
    
    git_name=${git_name:-$(git config --global user.name)}
    git_email=${git_email:-$(git config --global user.email)}
    
    if [[ -n "$git_name" && -n "$git_email" ]]; then
        git config --global user.name "$git_name"
        git config --global user.email "$git_email"
        info "Git configured: $git_name <$git_email>"
    else
        warn "Git configuration skipped (incomplete input)"
    fi
else
    warn "Skipping Git configuration"
fi

# ============== STAGE 3: DOCKER ==============
if confirm "Stage 3: Install Docker?"; then
    info "Installing Docker..."
    if [[ -f "$SCRIPTS_DIR/02_docker_install.sh" ]]; then
        bash "$SCRIPTS_DIR/02_docker_install.sh" 2>&1 | tee -a "$LOG_FILE"
        info "Docker installation completed."
    else
        error "02_docker_install.sh not found in $SCRIPTS_DIR"
    fi
else
    warn "Skipping Docker installation"
fi

# ============== STAGE 4: CUDA (Optional GPU Support) ==============
if confirm "Stage 4: Install NVIDIA CUDA drivers? (GPU support)"; then
    # Auto-select based on detected Ubuntu version
    local cuda_script=""
    case "$UBUNTU_VERSION" in
        20.04)
            cuda_script="03_cuda_2004_drivers_install.sh"
            info "Auto-selected CUDA for Ubuntu 20.04"
            ;;
        22.04)
            cuda_script="03_cuda_2204_drivers_install.sh"
            info "Auto-selected CUDA for Ubuntu 22.04"
            ;;
        24.04)
            cuda_script="03_cuda_2404_drivers_install.sh"
            info "Auto-selected CUDA for Ubuntu 24.04"
            ;;
        *)
            warn "Ubuntu version $UBUNTU_VERSION not explicitly supported"
            read -p "Select CUDA version: (1) 20.04, (2) 22.04, (3) 24.04 [default: 2]: " cuda_ver
            cuda_ver=${cuda_ver:-2}
            case $cuda_ver in
                1) cuda_script="03_cuda_2004_drivers_install.sh" ;;
                2) cuda_script="03_cuda_2204_drivers_install.sh" ;;
                3) cuda_script="03_cuda_2404_drivers_install.sh" ;;
            esac
            ;;
    esac
    
    if [[ -f "$SCRIPTS_DIR/$cuda_script" ]]; then
        bash "$SCRIPTS_DIR/$cuda_script" 2>&1 | tee -a "$LOG_FILE"
        info "CUDA installation completed."
    else
        error "$cuda_script not found in $SCRIPTS_DIR"
    fi
else
    warn "Skipping CUDA installation"
fi

# ============== STAGE 5: NVIDIA CONTAINER TOOLKIT ==============
if confirm "Stage 5: Install NVIDIA Container Toolkit? (requires Docker + CUDA)"; then
    info "Installing NVIDIA Container Toolkit..."
    if [[ -f "$SCRIPTS_DIR/04_cuda_container_toolkit.sh" ]]; then
        bash "$SCRIPTS_DIR/04_cuda_container_toolkit.sh" 2>&1 | tee -a "$LOG_FILE"
        info "NVIDIA Container Toolkit installation completed."
    else
        error "04_cuda_container_toolkit.sh not found in $SCRIPTS_DIR"
    fi
else
    warn "Skipping NVIDIA Container Toolkit"
fi

# ============== STAGE 6: ROS 2 HUMBLE ==============
if confirm "Stage 6: Install ROS 2 Humble?"; then
    info "Installing ROS 2 Humble..."
    if [[ -f "$SCRIPTS_DIR/05_ros2_humble_install.sh" ]]; then
        bash "$SCRIPTS_DIR/05_ros2_humble_install.sh" 2>&1 | tee -a "$LOG_FILE"
        info "ROS 2 Humble installation completed."
    else
        error "05_ros2_humble_install.sh not found in $SCRIPTS_DIR"
    fi
else
    warn "Skipping ROS 2 Humble installation"
fi

# ============== STAGE 7: MINICONDA ==============
if confirm "Stage 7: Install Miniconda (Python environment)?"; then
    info "Installing Miniconda..."
    if [[ -f "$SCRIPTS_DIR/06_miniconda_install.sh" ]]; then
        bash "$SCRIPTS_DIR/06_miniconda_install.sh" 2>&1 | tee -a "$LOG_FILE"
        info "Miniconda installation completed."
    else
        error "06_miniconda_install.sh not found in $SCRIPTS_DIR"
    fi
else
    warn "Skipping Miniconda installation"
fi

# ============== STAGE 8: OPENCV ==============
if confirm "Stage 8: Install OpenCV? (time-consuming)"; then
    info "Installing OpenCV..."
    if [[ -f "$SCRIPTS_DIR/07_opencv_install.sh" ]]; then
        bash "$SCRIPTS_DIR/07_opencv_install.sh" 2>&1 | tee -a "$LOG_FILE"
        info "OpenCV installation completed."
    else
        error "07_opencv_install.sh not found in $SCRIPTS_DIR"
    fi
else
    warn "Skipping OpenCV installation"
fi

# ============== STAGE 9: BAMBOO IBUS ==============
if confirm "Stage 9: Install Bamboo IBUS Input Method? (Vietnamese keyboard)"; then
    info "Installing Bamboo IBUS..."
    if [[ -f "$SCRIPTS_DIR/09_bamboo_ibus_install.sh" ]]; then
        bash "$SCRIPTS_DIR/09_bamboo_ibus_install.sh" 2>&1 | tee -a "$LOG_FILE"
        info "Bamboo IBUS installation completed."
    else
        error "09_bamboo_ibus_install.sh not found in $SCRIPTS_DIR"
    fi
else
    warn "Skipping Bamboo IBUS installation"
fi

# ============== STAGE 10: NVIDIA CUDA TOOLKIT ==============
if confirm "Stage 10: Install NVIDIA CUDA Toolkit?"; then
    info "Installing NVIDIA CUDA Toolkit..."
    read -p "Enter CUDA version [11.8, 12.0, 12.1, default: 12.1]: " cuda_toolkit_ver
    cuda_toolkit_ver=${cuda_toolkit_ver:-12.1}
    
    info "Installing CUDA Toolkit $cuda_toolkit_ver..."
    if command -v nvcc &> /dev/null; then
        cuda_installed=$(nvcc --version | grep "release" | awk '{print $NF}')
        warn "CUDA $cuda_installed already installed"
    else
        sudo apt-get update
        sudo apt-get install -y --no-install-recommends cuda-toolkit-$cuda_toolkit_ver
        info "CUDA Toolkit $cuda_toolkit_ver installation completed."
    fi
else
    warn "Skipping CUDA Toolkit installation"
fi

# ============== STAGE 11: TERMINAL CUSTOMIZATION ==============
if confirm "Stage 11: Customize terminal (Oh-my-Posh + fonts)? (optional)"; then
    info "Customizing terminal..."
    if [[ -f "$SCRIPTS_DIR/10_terminal_customize.sh" ]]; then
        bash "$SCRIPTS_DIR/10_terminal_customize.sh" 2>&1 | tee -a "$LOG_FILE"
        info "Terminal customization completed."
    else
        error "10_terminal_customize.sh not found in $SCRIPTS_DIR"
    fi
else
    warn "Skipping terminal customization"
fi

# ============== STAGE 12: VSCODE ==============
if confirm "Stage 12: Install Visual Studio Code?"; then
    info "Installing VS Code..."
    if [[ -f "$SCRIPTS_DIR/11_vscode_install.sh" ]]; then
        bash "$SCRIPTS_DIR/11_vscode_install.sh" 2>&1 | tee -a "$LOG_FILE"
        info "Visual Studio Code installation completed."
    else
        error "11_vscode_install.sh not found in $SCRIPTS_DIR"
    fi
else
    warn "Skipping VS Code installation"
fi

# ============== COMPLETION ==============
info "=========================================="
info "Installation pipeline completed!"
info "Log file saved to: $LOG_FILE"
info "=========================================="

# Summary
echo ""
info "Summary of what was installed:"
info "  - Check log file for detailed output"
info "  - Some tools may require system restart"
info "  - Reload shell with: exec bash"
info ""
