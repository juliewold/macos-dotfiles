# Files and directory navigation
if command -v eza >/dev/null 2>&1; then
    alias ll='eza -la --icons=auto --git'
    alias lt='eza --tree --level=2 --icons=auto'
else
    alias ll='ls -la'
fi

alias ..='cd ..'
alias ...='cd ../..'

# Git
alias gs='git status -sb'
alias gl='git log --oneline --graph --decorate -n 15'

if command -v lazygit >/dev/null 2>&1; then
    alias lg='lazygit'
fi

# VS Code
if command -v code >/dev/null 2>&1; then
    alias vs='code'
fi

# Reload shell configuration
alias reload='source "$DOTFILES_DIR/zsh/zshrc"'