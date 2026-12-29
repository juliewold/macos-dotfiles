# Initialize Starship in interactive shells
if [[ -o interactive ]] && command -v starship >/dev/null 2>&1; then
    export STARSHIP_CONFIG="$DOTFILES_DIR/config/starship/starship.toml"
    eval "$(starship init zsh)"
fi