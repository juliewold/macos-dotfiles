# Display the welcome screen once per terminal session
if [[ -o interactive && -t 1 && -z ${MACOS_DOTFILES_WELCOMED:-} ]]; then
    export MACOS_DOTFILES_WELCOMED=1

    if command -v fastfetch >/dev/null 2>&1; then
        fastfetch -c "$DOTFILES_DIR/config/fastfetch/config.jsonc"
    fi
fi