#!/bin/bash
# Stage 6: Miniconda installation

set -e

echo "Installing Miniconda..."

CONDA_URL="https://repo.anaconda.com/miniconda"
CONDA_FILE="Miniconda3-latest-Linux-x86_64.sh"
CONDA_PATH="$HOME/miniconda3"

# Create Downloads if not exists
mkdir -p ~/Downloads
cd ~/Downloads

# Check if already installed
if [[ -d "$CONDA_PATH" ]]; then
    echo "Miniconda already installed at $CONDA_PATH"
    read -p "Reinstall? (y/n): " reinstall
    if [[ "$reinstall" != "y" ]]; then
        echo "Skipping installation"
        exit 0
    fi
    rm -rf "$CONDA_PATH"
fi

# Download Miniconda
echo "Downloading Miniconda..."
if ! wget -q "$CONDA_URL/$CONDA_FILE" 2>/dev/null; then
    echo "Error: Failed to download Miniconda"
    exit 1
fi

# Install Miniconda
echo "Installing Miniconda..."
bash "$CONDA_FILE" -b -p "$CONDA_PATH"

# Clean up installer
rm "$CONDA_FILE"

# Initialize conda
echo "Initializing conda..."
"$CONDA_PATH/bin/conda" init bash
"$CONDA_PATH/bin/conda" init zsh 2>/dev/null || true

# Add to PATH
echo 'export PATH="'$CONDA_PATH'/bin:$PATH"' >> ~/.bashrc

echo "Miniconda installation completed successfully!"
echo "Note: Run 'exec bash' or source ~/.bashrc to activate conda"
echo "Verify installation with: conda --version"
