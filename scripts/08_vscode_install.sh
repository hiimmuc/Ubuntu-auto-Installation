#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "==> Adding Microsoft GPG key and repository..."
sudo apt-get install -y wget gpg apt-transport-https
wget -qO- https://packages.microsoft.com/keys/microsoft.asc \
    | gpg --dearmor \
    | sudo install -D -o root -g root -m 644 /dev/stdin /etc/apt/keyrings/packages.microsoft.gpg

echo "deb [arch=amd64 signed-by=/etc/apt/keyrings/packages.microsoft.gpg] https://packages.microsoft.com/repos/code stable main" \
    | sudo tee /etc/apt/sources.list.d/vscode.list > /dev/null

echo "==> Installing VS Code..."
sudo apt-get update -y
sudo apt-get install -y code

# ── Install extensions ────────────────────────────────────────────────────────
EXTENSIONS_FILE="$SCRIPT_DIR/../extensions-list.txt"
if [[ -f "$EXTENSIONS_FILE" ]]; then
    echo "==> Installing VS Code extensions..."
    while IFS= read -r ext || [[ -n "$ext" ]]; do
        [[ -z "$ext" || "$ext" == \#* ]] && continue
        echo "    Installing: $ext"
        code --install-extension "$ext" --force 2>/dev/null || echo "    Warning: failed to install $ext"
    done < "$EXTENSIONS_FILE"
else
    echo "    extensions-list.txt not found, skipping extensions."
fi

echo ""
echo "==> Done. Launch with: code"
