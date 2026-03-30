#!/bin/bash
# Stage 10: Terminal customization (Oh-my-Posh + Fonts)

set -e

echo "Customizing terminal with Oh-my-Posh and fonts..."

# Install Homebrew (Linux Brew)
echo "Installing Homebrew (linuxbrew)..."
if ! command -v brew &> /dev/null; then
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    
    echo "Configuring Homebrew environment..."
    echo >> ~/.bashrc
    echo 'eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"' >> ~/.bashrc
    eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
else
    echo "Homebrew already installed"
fi

# Install Oh-my-Posh
echo "Installing Oh-my-Posh..."
brew install jandedobbeleer/oh-my-posh/oh-my-posh

# Install fonts
echo "Installing fonts for Oh-my-Posh..."
fonts=(
    "CascadiaCode"
    "FiraCode"
    "JetBrainsMono"
    "Meslo"
    "Monaspace"
    "NerdFontsSymbolsOnly"
    "RobotoMono"
    "SourceCodePro"
    "Ubuntu"
    "UbuntuMono"
)

for font in "${fonts[@]}"; do
    echo "Installing $font font..."
    oh-my-posh font install "$font" 2>/dev/null || echo "Warning: Failed to install $font"
done

# Configure shell prompt
echo "Configuring shell prompt..."
echo 'eval "$(oh-my-posh init bash --config $(brew --prefix oh-my-posh)/themes/space.omp.json)"' >> ~/.bashrc

# Also configure zsh if available
if [[ -f ~/.zshrc ]]; then
    echo 'eval "$(oh-my-posh init zsh --config $(brew --prefix oh-my-posh)/themes/space.omp.json)"' >> ~/.zshrc
fi

echo "Terminal customization completed successfully!"
echo "Note: Run 'exec bash' or restart terminal to see changes"
echo "Available themes at: https://ohmyposh.dev/docs/themes"
