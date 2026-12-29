# Display the welcome screen once per terminal session
if [[ -o interactive && -t 1 && -z ${MACOS_DOTFILES_WELCOMED:-} ]]; then
    export MACOS_DOTFILES_WELCOMED=1

    if command -v fastfetch >/dev/null 2>&1; then
        fastfetch -c "$DOTFILES_DIR/config/fastfetch/config.jsonc"
    fi

    print
    print -P -- '  %F{183}⌘⇧M%f Menu    %F{183}⌘⇧H%f Guide    %F{111}⌘T%f New tab'
    print -P -- '  %F{116}Ctrl+R%f History    %F{116}Ctrl+T%f Files'
    print
fi