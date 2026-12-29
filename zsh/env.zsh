# Keep PATH entries unique
typeset -U path PATH

# User-installed executables
export BUN_INSTALL="${BUN_INSTALL:-$HOME/.bun}"

# Detect the Homebrew installation prefix
DOTFILES_BREW_PREFIX=""

if [[ -x /opt/homebrew/bin/brew ]]; then
    DOTFILES_BREW_PREFIX=/opt/homebrew
elif [[ -x /usr/local/bin/brew ]]; then
    DOTFILES_BREW_PREFIX=/usr/local
fi

if [[ -n "$DOTFILES_BREW_PREFIX" ]]; then
    path=(
        "$DOTFILES_BREW_PREFIX/bin"
        "$DOTFILES_BREW_PREFIX/sbin"
        "${path[@]}"
    )
fi

# Prioritize user binaries
path=(
    "$BUN_INSTALL/bin"
    "$HOME/.local/bin"
    "${path[@]}"
)

export PATH