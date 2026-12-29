
# Format a menu item with a colored Nerd Font icon
_menu_row() {
    printf '%s\t\e[38;5;%sm%s\e[0m  %s\t%s\n' \
        "$1" "$2" "$3" "$4" "$4"
}

# Display an interactive selection menu
_menu_select() {
    fzf --ansi \
        --delimiter=$'\t' \
        --with-nth=2 \
        --layout=reverse \
        --height=100% \
        --min-height=8 \
        --border=rounded \
        --border-label=" $1 " \
        --border-label-pos=2 \
        --prompt='› ' \
        --pointer='▌' \
        --info=inline-right \
        --color=pointer:#f5e0dc,marker:#f5e0dc \
        --footer="$2"
}

# Browse registered projects
_menu_projects() {
    local selected name directory display action

    while true; do
        selected="$(
            while IFS=$'\t' read -r name directory; do
                _menu_row "$directory" 147 $'\xef\x81\xbb' "$name"
            done < <(_project_list) |
                _menu_select "Projects" "↵ Open   Esc Back"
        )" || return 130

        IFS=$'\t' read -r directory display name <<< "$selected"
        [[ -d "$directory" ]] || return 1

        action="$(
            {
                _menu_row cd 116 $'\xef\x84\xa0' "Go to directory"
                _menu_row finder 223 $'\xef\x81\xbc' "Open in Finder"

                if command -v code >/dev/null 2>&1; then
                    _menu_row vscode 111 $'\xee\x9c\x8c' "Open in VS Code"
                fi

                if command -v lazygit >/dev/null 2>&1; then
                    _menu_row git 216 $'\xee\x9c\xa5' "Open LazyGit"
                fi
            } | _menu_select "$name" "↵ Open   Esc Back"
        )" || continue

        case "${action%%$'\t'*}" in
            cd) builtin cd -- "$directory" ;;
            finder) open "$directory" ;;
            vscode) code "$directory" ;;
            git) (builtin cd -- "$directory" && lazygit) ;;
        esac

        return $?
    done
}

# Open the main menu
menu() {
    command -v fzf >/dev/null 2>&1 || {
        echo "fzf is not installed."
        return 1
    }

    local choice result

    while true; do
        choice="$(
            {
                _menu_row projects 147 $'\xef\x81\xbb' "Projects"
                _menu_row files 150 $'\xef\x81\xbc' "File manager"
                _menu_row git 216 $'\xee\x9c\xa5' "Git status"
                _menu_row servers 111 $'\xef\x88\xb3' "Local servers"
                _menu_row guide 183 $'\xef\x84\x9c' "Command guide"
            } | _menu_select "Quick menu" "↵ Open   Esc Close"
        )" || return 0

        case "${choice%%$'\t'*}" in
            projects)
                _menu_projects
                result=$?
                if (( result == 130 )); then
                    continue
                fi
                return "$result"
                ;;
            files) y; return $? ;;
            git) gstat; return $? ;;
            servers) servers; return $? ;;
            guide) guide; return $? ;;
        esac
    done
}
