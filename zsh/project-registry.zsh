# Read projects from the user's local configuration
_project_list() {
    local file="$HOME/.config/macos-dotfiles/projects.conf"
    local name directory

    printf 'Dotfiles\t%s\n' "$DOTFILES_DIR"

    [[ -r "$file" ]] || return 0

    while IFS='|' read -r name directory || [[ -n "$name" ]]; do
        [[ -z "$name" || "$name" == \#* || -z "$directory" ]] && continue

        if [[ "$directory" == "~/"* ]]; then
            directory="$HOME/${directory#\~/}"
        fi

        [[ -d "$directory" ]] || continue

        printf '%s\t%s\n' "$name" "$directory"
    done < "$file"
}