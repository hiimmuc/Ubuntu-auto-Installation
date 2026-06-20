#!/usr/bin/env bash
set -euo pipefail

# Ubuntu Auto-Installation Pipeline

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

LOG_FILE="$HOME/.setup_installation.log"

log()     { echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*" | tee -a "$LOG_FILE"; }
info()    { echo -e "${GREEN}[INFO]${NC} $*" | tee -a "$LOG_FILE"; }
warn()    { echo -e "${YELLOW}[WARN]${NC} $*" | tee -a "$LOG_FILE"; }
error()   { echo -e "${RED}[ERROR]${NC} $*" | tee -a "$LOG_FILE"; }
section() { echo -e "${CYAN}$*${NC}" | tee -a "$LOG_FILE"; }

confirm() {
    local prompt="$1"
    local response
    while true; do
        read -rp "$(echo -e "${YELLOW}")${prompt} (y/n)$(echo -e "${NC}"): " response
        case "$response" in
            [yY][eE][sS]|[yY]) return 0 ;;
            [nN][oO]|[nN])     return 1 ;;
            *) echo "Please answer y or n." ;;
        esac
    done
}

run_stage() {
    local script="$1"
    local path="$SCRIPTS_DIR/$script"
    if [[ -f "$path" ]]; then
        bash "$path" 2>&1 | tee -a "$LOG_FILE"
    else
        error "$script not found in $SCRIPTS_DIR"
        exit 1
    fi
}

display_system_info() {
    local version codename arch cores mem gpu disk
    version=$(. /etc/os-release && echo "$VERSION_ID")
    codename=$(. /etc/os-release && echo "${UBUNTU_CODENAME:-${VERSION_CODENAME}}")
    arch=$(uname -m)
    cores=$(nproc)
    mem=$(grep MemTotal /proc/meminfo | awk '{print int($2/1024/1024) "GB"}')
    disk=$(df -h / | awk 'NR==2 {print $4}')

    if command -v lspci &>/dev/null && lspci | grep -qi nvidia; then
        gpu="NVIDIA GPU detected"
    else
        gpu="No NVIDIA GPU detected"
    fi

    section "════════════════════════════════════════════"
    section "         SYSTEM INFORMATION"
    section "════════════════════════════════════════════"
    info "  Ubuntu ${version} (${codename})"
    info "  Architecture: ${arch}"
    info "  CPU Cores: ${cores}"
    info "  Memory: ${mem}"
    info "  GPU: ${gpu}"
    info "  Free disk (root): ${disk}"
    section "════════════════════════════════════════════"
    echo ""

    export UBUNTU_VERSION="$version"
    export UBUNTU_CODENAME="$codename"
}

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SCRIPTS_DIR="$SCRIPT_DIR/scripts"
cd "$SCRIPT_DIR"

log "=========================================="
log "Ubuntu Auto-Installation Pipeline"
log "Log: $LOG_FILE"
log "=========================================="
echo ""

display_system_info

# ── Stage 1: Basics ───────────────────────────────────────────────────────────
if confirm "Stage 1: Install system basics (packages, Node.js, uv, Homebrew)?"; then
    run_stage "01_basics_install.sh"
    info "Stage 1 complete."
else
    warn "Skipping Stage 1"
fi

# ── Stage 2: Vietnamese keyboard ─────────────────────────────────────────────
if confirm "Stage 2: Install Bamboo IBUS (Vietnamese keyboard)?"; then
    run_stage "02_bamboo_ibus_install.sh"
    info "Stage 2 complete."
else
    warn "Skipping Stage 2"
fi

# ── Stage 3: Docker ───────────────────────────────────────────────────────────
if confirm "Stage 3: Install Docker?"; then
    run_stage "03_docker_install.sh"
    info "Stage 3 complete."
else
    warn "Skipping Stage 3"
fi

# ── Stage 4: GPU (CUDA 12.8 + Container Toolkit) ─────────────────────────────
if confirm "Stage 4: Install NVIDIA CUDA 12.8 drivers + Container Toolkit? (requires NVIDIA GPU)"; then
    run_stage "04_gpu_install.sh"
    info "Stage 4 complete. REBOOT REQUIRED before using CUDA."
else
    warn "Skipping Stage 4"
fi

# ── Stage 5: Miniconda ────────────────────────────────────────────────────────
if confirm "Stage 5: Install Miniconda (Python environment manager)?"; then
    run_stage "05_miniconda_install.sh"
    info "Stage 5 complete."
else
    warn "Skipping Stage 5"
fi

# ── Stage 6: ROS 2 Humble ────────────────────────────────────────────────────
if confirm "Stage 6: Install ROS 2 Humble?"; then
    run_stage "06_ros2_humble_install.sh"
    info "Stage 6 complete."
else
    warn "Skipping Stage 6"
fi

# ── Stage 7: Git setup ────────────────────────────────────────────────────────
if confirm "Stage 7: Configure Git (name, email, defaults)?"; then
    run_stage "07_setup_git.sh"
    info "Stage 7 complete."
else
    warn "Skipping Stage 7"
fi

# ── Stage 8: VS Code ─────────────────────────────────────────────────────────
if confirm "Stage 8: Install Visual Studio Code + extensions?"; then
    run_stage "08_vscode_install.sh"
    info "Stage 8 complete."
else
    warn "Skipping Stage 8"
fi

# ── Stage 9: Terminal customization ──────────────────────────────────────────
if confirm "Stage 9: Customize terminal (oh-my-posh + Nerd Fonts)?"; then
    run_stage "09_terminal_customize.sh"
    info "Stage 9 complete."
else
    warn "Skipping Stage 9"
fi

# ── Stage 10: OpenCV (optional) ───────────────────────────────────────────────
if confirm "Stage 10 (optional): Build and install OpenCV from source? (15-30 min)"; then
    run_stage "10_opencv_install.sh"
    info "Stage 10 complete."
else
    warn "Skipping Stage 10 (OpenCV)"
fi

# ── Done ──────────────────────────────────────────────────────────────────────
echo ""
info "=========================================="
info "Pipeline complete!"
info "Log saved to: $LOG_FILE"
info ""
info "Next steps:"
info "  source ~/.bashrc   — reload shell environment"
info "  sudo reboot        — required if CUDA was installed"
info "=========================================="
