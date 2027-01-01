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

# _pick_project: choose a registered project by its short name with fzf.
# Prints the project folder. Esc cancels.
_pick_project() {
    local selected

    selected="$(
        _project_list | awk -F'\t' '{ printf "%s\t%s\n", $2, $1 }' |
            fzf --delimiter=$'\t' --with-nth=2 --layout=reverse --height=50% \
                --border=rounded --border-label=' Projects ' --border-label-pos=2 \
                --prompt='project › ' --footer='↵ Go   Esc Cancel'
    )" || return 1

    selected="${selected%%$'\t'*}"
    [[ -n $selected ]] || return 1
    print -r -- "$selected"
}

# project [-c | -f] [name]: go to a registered project by its short name.
#   project              pick a project with fzf and go there
#   project my-app       go to the project called my-app
#   project -c my-app    open it in VS Code
#   project -f my-app    open it in Finder
project() {
    local mode=cd dir

    case "${1:-}" in
        -c) mode=code; shift ;;
        -f) mode=finder; shift ;;
    esac

    if [[ -n ${*:-} ]]; then
        dir="$(_project_list | awk -F'\t' -v n="$*" 'tolower($1) == tolower(n) { print $2; exit }')"
        [[ -n $dir ]] || { print -u2 "No project named: $*"; return 1 }
    else
        dir="$(_pick_project)" || return 0
    fi

    case $mode in
        cd) builtin cd -- "$dir" ;;
        code)
            command -v code >/dev/null 2>&1 || { print -u2 "VS Code command is missing."; return 1 }
            code -- "$dir"
            ;;
        finder) open -- "$dir" ;;
    esac
}
