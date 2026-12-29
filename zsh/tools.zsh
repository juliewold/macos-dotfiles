# Load tools only in interactive shells
[[ -o interactive ]] || return 0

# Initialize completion
if [[ -d "$DOTFILES_BREW_PREFIX/share/zsh/site-functions" ]]; then
    fpath=("$DOTFILES_BREW_PREFIX/share/zsh/site-functions" "${fpath[@]}")
fi

autoload -Uz compinit
compinit

# Smart directory navigation
if command -v zoxide >/dev/null 2>&1; then
    eval "$(zoxide init zsh)"
fi

# Interactive fuzzy search
if command -v fzf >/dev/null 2>&1 &&
    command -v fd >/dev/null 2>&1; then

    export FZF_DEFAULT_OPTS="--color=bg+:#313244,bg:#1e1e2e,fg:#cdd6f4,hl:#f38ba8,prompt:#cba6f7,border:#45475a"

    export FZF_CTRL_T_COMMAND='fd --type f \
        --exclude node_modules \
        --exclude __pycache__ \
        --exclude dist \
        --exclude build \
        --exclude coverage \
        --exclude Caches \
        --exclude Backups \
        --exclude Library \
        --exclude Applications \
        --exclude "*.env*" \
        --exclude "*.pem" \
        --exclude "*.key" \
        --exclude "*.p12" \
        --exclude "*.pfx" \
        --exclude "*.kdbx" \
        --exclude "*.keychain*" \
        --exclude "id_rsa*" \
        --exclude "id_ed25519*" \
        --exclude "*credential*" \
        --exclude "*secret*" \
        --exclude "*recovery-code*" \
        --exclude "*recovery_code*"'

    if command -v bat >/dev/null 2>&1; then
        export FZF_CTRL_T_OPTS="--preview 'bat -n --color=always --line-range :120 -- {}'"
    fi

    source <(fzf --zsh)
fi

# Interactive tab completion
if command -v fzf >/dev/null 2>&1 &&
    [[ -r "$DOTFILES_BREW_PREFIX/opt/fzf-tab/share/fzf-tab/fzf-tab.zsh" ]]; then

    zstyle ':completion:*' menu no
    source "$DOTFILES_BREW_PREFIX/opt/fzf-tab/share/fzf-tab/fzf-tab.zsh"
fi

# Searchable command history
if command -v atuin >/dev/null 2>&1; then
    eval "$(atuin init zsh)"
fi

# Bun completion
if [[ -r "$BUN_INSTALL/_bun" ]]; then
    source "$BUN_INSTALL/_bun"
fi

# Initialize Starship in interactive shells
if [[ -o interactive ]] && command -v starship >/dev/null 2>&1; then
    export STARSHIP_CONFIG="$DOTFILES_DIR/config/starship/starship.toml"
    eval "$(starship init zsh)"
fi

# Command suggestions
if [[ -r "$DOTFILES_BREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh" ]]; then
    source "$DOTFILES_BREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh"
fi