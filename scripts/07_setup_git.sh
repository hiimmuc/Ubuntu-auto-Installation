#!/usr/bin/env bash
set -euo pipefail

read -rp "Git user name:  " GIT_NAME
read -rp "Git user email: " GIT_EMAIL

git config --global user.name  "$GIT_NAME"
git config --global user.email "$GIT_EMAIL"
git config --global init.defaultBranch main
git config --global pull.rebase false
git config --global core.editor vim

echo ""
git config --list --show-origin
