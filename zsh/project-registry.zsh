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

# Show read-only Git status for configured projects
gstat() {
    local name directory branch changes

    while IFS=$'\t' read -r name directory; do
        git --no-optional-locks -C "$directory" rev-parse \
            --is-inside-work-tree >/dev/null 2>&1 || continue

        branch="$(git -C "$directory" branch --show-current)"
        changes="$(git --no-optional-locks -C "$directory" status --porcelain)" || continue

        printf '%-25s %-20s %s\n' \
            "$name" \
            "${branch:-Detached HEAD}" \
            "$([[ -z "$changes" ]] && echo Clean || echo Modified)"
    done < <(_project_list)
}