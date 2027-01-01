# Load environment variables
source "$DOTFILES_DIR/zsh/env.zsh"

# Initialize tools
source "$DOTFILES_DIR/zsh/tools.zsh"

# Load command aliases
source "$DOTFILES_DIR/zsh/aliases.zsh"

# Load shell functions
source "$DOTFILES_DIR/zsh/functions.zsh"

# Create folders and files without long paths
source "$DOTFILES_DIR/zsh/create.zsh"

# Load the project registry
source "$DOTFILES_DIR/zsh/project-registry.zsh"

# Load the quick menu
source "$DOTFILES_DIR/zsh/menu.zsh"

source "$DOTFILES_DIR/zsh/shortcuts.zsh"

# Display the welcome screen
source "$DOTFILES_DIR/zsh/welcome.zsh"

# Load syntax highlighting last
if [[ -o interactive &&
    -r "$DOTFILES_BREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ]]; then
    source "$DOTFILES_BREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
fi