# Open the quick menu from the shell prompt
_dotfiles_menu_widget() {
    zle -I
    menu
    zle reset-prompt
}

# Open the command guide from the shell prompt
_dotfiles_guide_widget() {
    guide
    zle reset-prompt
}

zle -N _dotfiles_menu_widget
zle -N _dotfiles_guide_widget

bindkey '^[[99~' _dotfiles_menu_widget
bindkey '^[[98~' _dotfiles_guide_widget