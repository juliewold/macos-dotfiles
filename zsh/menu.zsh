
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

                if [[ -f $directory/package.json || -f $directory/manage.py ]]; then
                    _menu_row server 150 $'\xef\x88\xb3' "Start dev server"
                fi

                if command -v gh >/dev/null 2>&1 &&
                    git -C "$directory" remote get-url origin 2>/dev/null | grep -q 'github.com'; then
                    _menu_row github 183 $'\xef\x82\x9b' "Open on GitHub"
                fi
            } | _menu_select "$name" "↵ Open   Esc Back"
        )" || continue

        case "${action%%$'\t'*}" in
            cd) builtin cd -- "$directory" ;;
            finder) open "$directory" ;;
            vscode) code "$directory" ;;
            git) (builtin cd -- "$directory" && lazygit) ;;
            server) (builtin cd -- "$directory" && dev) ;;
            github) (builtin cd -- "$directory" && gh repo view --web) ;;
        esac

        return $?
    done
}

# Create folders and files. Folders are picked with fzf; names are typed.
_menu_create() {
    local choice parent name

    choice="$(
        {
            _menu_row newdir 150 $'\xef\x81\xbc' "New folder"
            _menu_row mkcd 116 $'\xef\x81\xbc' "New folder and go into it"
            _menu_row newfile 111 $'\xef\x85\x9b' "New file in VS Code"
            _menu_row find 147 $'\xef\x80\x82' "Find folder and go there"
            _menu_row finder 223 $'\xef\x81\xbc' "Open folder in Finder"
        } | _menu_select "Create" "↵ Open   Esc Back"
    )" || return 0

    case "${choice%%$'\t'*}" in
        newdir|mkcd)
            parent="$(_pick_dir)" || return 0
            print -n "Folder name (empty = cancel): "
            read -r name
            [[ -n $name ]] || { print "Cancelled."; return 0 }
            if [[ ${choice%%$'\t'*} == newdir ]]; then
                newdir "$parent/$name"
            else
                mkcd "$parent/$name"
            fi
            ;;
        newfile) newfile ;;
        find) cdf ;;
        finder)
            parent="$(_pick_dir)" || return 0
            finder "$parent"
            ;;
    esac
}

# System tools: read-only overview, disk usage, ports and resource monitor
_menu_system() {
    local choice

    choice="$(
        {
            _menu_row fastfetch 223 $'\xef\x82\x85' "System overview"
            _menu_row disk 150 $'\xef\x82\xa0' "Disk usage"
            _menu_row ports 111 $'\xef\x82\xac' "Local servers and ports"

            if command -v btop >/dev/null 2>&1; then
                _menu_row monitor 183 $'\xef\x8b\x9b' "Resource monitor (btop)"
            fi
        } | _menu_select "System" "↵ Open   Esc Back"
    )" || return 0

    case "${choice%%$'\t'*}" in
        fastfetch) fastfetch ;;
        disk) df -h / ;;
        ports) servers ;;
        monitor) btop ;;
    esac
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
                _menu_row create 150 $'\xef\x81\xbc' "Create"
                _menu_row system 223 $'\xef\x82\x85' "System"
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
            create) _menu_create; return $? ;;
            system) _menu_system; return $? ;;
            guide) guide; return $? ;;
        esac
    done
}
