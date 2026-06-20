#!/usr/bin/env bash
set -euo pipefail

# ── System update ─────────────────────────────────────────────────────────────
echo "==> Updating system packages..."
sudo apt-get update -y
sudo apt-get upgrade -y
sudo apt-get dist-upgrade -y
sudo apt-get autoremove -y

# ── Core packages ─────────────────────────────────────────────────────────────
echo "==> Installing core packages..."
sudo apt-get install -y --no-install-recommends \
    software-properties-common apt-transport-https ca-certificates gnupg lsb-release \
    build-essential gcc g++ clang make cmake \
    git curl wget rsync \
    vim nano tmux \
    htop tree watch procps \
    bash-completion \
    p7zip-full unzip zip xz-utils \
    zlib1g-dev libbz2-dev liblzma-dev \
    libssl-dev libffi-dev libsqlite3-dev libreadline-dev \
    libncurses5-dev libgdbm-dev libgdbm-compat-dev \
    uuid-dev tk-dev libfreetype6 \
    ffmpeg libasound-dev portaudio19-dev libportaudio2 libportaudiocpp0 \
    libsndfile1 sox \
    python3-dev python3-pip python3-setuptools python3-venv \
    default-jdk \
    linux-headers-$(uname -r) linux-headers-generic \
    ntfs-3g exfat-fuse \
    neofetch file-roller

sudo apt-get clean

# ── Node.js LTS (NodeSource) ──────────────────────────────────────────────────
echo "==> Installing Node.js LTS..."
if ! command -v node &>/dev/null; then
    curl -fsSL https://deb.nodesource.com/setup_lts.x | sudo -E bash -
    sudo apt-get install -y nodejs
fi
node --version && npm --version

# ── uv / uvx (fast Python package manager) ────────────────────────────────────
echo "==> Installing uv (includes uvx)..."
if ! command -v uv &>/dev/null; then
    curl -LsSf https://astral.sh/uv/install.sh | sh
fi
grep -qF 'export PATH="$HOME/.local/bin:$PATH"' ~/.bashrc \
    || echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc
export PATH="$HOME/.local/bin:$PATH"
uv --version

# ── Homebrew (Linuxbrew) ──────────────────────────────────────────────────────
echo "==> Installing Homebrew..."
if ! command -v brew &>/dev/null; then
    NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    echo 'eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"' >> ~/.bashrc
fi
eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
brew --version

echo ""
echo "==> Done. Run: source ~/.bashrc"
