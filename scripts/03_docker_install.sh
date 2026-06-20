#!/usr/bin/env bash
set -euo pipefail

# ── Remove old Docker packages ────────────────────────────────────────────────
echo "==> Removing conflicting Docker packages..."
for pkg in docker.io docker-doc docker-compose docker-compose-v2 podman-docker containerd runc; do
    sudo apt-get remove -y "$pkg" 2>/dev/null || true
done

# ── Add Docker's official GPG key and repository ──────────────────────────────
echo "==> Adding Docker repository..."
sudo apt-get update -y
sudo apt-get install -y ca-certificates curl
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc

echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu \
  $(. /etc/os-release && echo "$VERSION_CODENAME") stable" | \
  sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

# ── Install Docker Engine ─────────────────────────────────────────────────────
echo "==> Installing Docker Engine..."
sudo apt-get update -y
sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

# ── Post-install ──────────────────────────────────────────────────────────────
sudo systemctl enable --now docker
sudo usermod -aG docker "$USER"

echo "==> Verifying..."
sudo docker run --rm hello-world

echo ""
echo "==> Done. Log out and back in to use Docker without sudo."
