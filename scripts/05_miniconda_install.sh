#!/usr/bin/env bash
set -euo pipefail

INSTALL_DIR="$HOME/miniconda3"
INSTALLER="/tmp/miniconda_installer.sh"

echo "==> Downloading Miniconda..."
wget -q --show-progress \
    https://repo.anaconda.com/miniconda/Miniconda3-latest-Linux-x86_64.sh \
    -O "$INSTALLER"

echo "==> Installing Miniconda to ${INSTALL_DIR}..."
bash "$INSTALLER" -b -p "$INSTALL_DIR"
rm "$INSTALLER"

echo "==> Initialising conda for bash..."
"$INSTALL_DIR/bin/conda" init bash

echo ""
echo "==> Done. Run: source ~/.bashrc"
