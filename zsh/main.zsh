# Load environment variables
source "$DOTFILES_DIR/zsh/env.zsh"

# Initialize tools
source "$DOTFILES_DIR/zsh/tools.zsh"

# Display the welcome screen
source "$DOTFILES_DIR/zsh/welcome.zsh"

# Load syntax highlighting last
if [[ -o interactive &&
    -r "$DOTFILES_BREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ]]; then
    source "$DOTFILES_BREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
fi