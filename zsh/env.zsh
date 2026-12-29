# Keep PATH entries unique
typeset -U path PATH

# User-installed executables
export BUN_INSTALL="${BUN_INSTALL:-$HOME/.bun}"

# Homebrew: Apple Silicon or Intel
if [[ -x /opt/homebrew/bin/brew ]]; then
    path=(/opt/homebrew/bin /opt/homebrew/sbin "${path[@]}")
elif [[ -x /usr/local/bin/brew ]]; then
    path=(/usr/local/bin /usr/local/sbin "${path[@]}")
fi

# Prioritize user binaries
path=(
    "$BUN_INSTALL/bin"
    "$HOME/.local/bin"
    "${path[@]}"
)

export PATH