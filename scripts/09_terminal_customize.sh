#!/usr/bin/env bash
set -euo pipefail

# ── Homebrew (skip if already installed by 01_basics_install.sh) ──────────────
if ! command -v brew &>/dev/null; then
    echo "==> Installing Homebrew..."
    NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    echo 'eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"' >> ~/.bashrc
fi
eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"

# ── oh-my-posh ────────────────────────────────────────────────────────────────
echo "==> Installing oh-my-posh..."
brew install jandedobbeleer/oh-my-posh/oh-my-posh

# ── Nerd Fonts ────────────────────────────────────────────────────────────────
echo "==> Installing Nerd Fonts..."
for font in \
    CascadiaCode CascadiaMono \
    FiraCode FiraMono \
    JetBrainsMono Meslo Monaspace \
    NerdFontsSymbolsOnly RobotoMono \
    SourceCodePro Ubuntu UbuntuMono; do
    oh-my-posh font install "$font"
done

# ── Configure .bashrc ─────────────────────────────────────────────────────────
POSH_LINE='eval "$(oh-my-posh init bash --config $(brew --prefix oh-my-posh)/themes/space.omp.json)"'
grep -qF "$POSH_LINE" ~/.bashrc || echo "$POSH_LINE" >> ~/.bashrc

echo ""
echo "==> Done. Run: source ~/.bashrc"
echo "    Then set your terminal font to a Nerd Font (e.g. CascadiaCode Nerd Font)."
