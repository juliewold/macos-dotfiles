
# Quick menu. Each row is "key<TAB>display": fzf shows the display field and
# the key is returned. Rows show a category, an icon, a label and a short hint.

# _menu_row <key> <category> <colour> <icon> <label> <hint>
_menu_row() {
    printf '%s\t\e[38;5;245m%-9s\e[0m \e[38;5;%sm%s\e[0m  %-17s\e[38;5;245m%s\e[0m\n' \
        "$1" "$2" "$3" "$4" "$5" "$6"
}

# _short_path <path>: show a path with ~ instead of the home folder
_short_path() {
    print -r -- "${1/#$HOME/\~}"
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
        --exact \
        --no-extended \
        --tiebreak=index \
        --color=pointer:#f5e0dc,marker:#f5e0dc \
        --footer="$2"
}

# Actions for one project. The project is shown by its short name.
_menu_project_actions() {
    local directory=$1 name=$2 action

    action="$(
        {
            _menu_row cd Project 116 $'\xef\x84\xa0' "Go to directory" "open a shell here"
            _menu_row finder Project 223 $'\xef\x81\xbc' "Open in Finder" "show the folder"

            if command -v code >/dev/null 2>&1; then
                _menu_row vscode Project 111 $'\xee\x9c\x8c' "Open in VS Code" "edit the project"
            fi

            if command -v lazygit >/dev/null 2>&1; then
                _menu_row git Project 216 $'\xee\x9c\xa5' "Open LazyGit" "commit and branch"
            fi

            if [[ -f $directory/package.json || -f $directory/manage.py ]]; then
                _menu_row server Project 150 $'\xef\x88\xb3' "Start dev server" "run the app locally"
            fi

            if command -v gh >/dev/null 2>&1 &&
                git -C "$directory" remote get-url origin 2>/dev/null | grep -q 'github.com'; then
                _menu_row github Project 183 $'\xef\x82\x9b' "Open on GitHub" "web repository"
            fi
        } | _menu_select "$name" "↵ Run   Esc Back"
    )" || return 130

    case "${action%%$'\t'*}" in
        cd) builtin cd -- "$directory" ;;
        finder) open "$directory" ;;
        vscode) code "$directory" ;;
        git) (builtin cd -- "$directory" && lazygit) ;;
        server) (builtin cd -- "$directory" && dev) ;;
        github) (builtin cd -- "$directory" && gh repo view --web) ;;
    esac
}

# Browse registered projects. Esc returns to the project list, and a second
# Esc returns to the main menu.
_menu_projects() {
    local selected directory name

    while true; do
        selected="$(
            while IFS=$'\t' read -r name directory; do
                _menu_row "$directory" Project 147 $'\xef\x81\xbb' "$name" "$(_short_path "$directory")"
            done < <(_project_list) |
                _menu_select "Projects" "↵ Open   Esc Back"
        )" || return 130

        directory="${selected%%$'\t'*}"
        [[ -d $directory ]] || return 1
        name="$(_project_list | awk -F'\t' -v d="$directory" '$2 == d { print $1; exit }')"

        _menu_project_actions "$directory" "$name" || continue
        return $?
    done
}

# Create folders and files. Folders are picked with fzf; names are typed.
_menu_create() {
    local choice parent name

    choice="$(
        {
            _menu_row newfile Create 111 $'\xef\x85\x9b' "New file" "in VS Code, pick a folder"
            _menu_row newdir Create 150 $'\xef\x81\xbc' "New folder" "pick a folder, type a name"
            _menu_row mkcd Create 116 $'\xef\x81\xbc' "New folder and enter" "create, then cd into it"
            _menu_row find Create 147 $'\xef\x80\x82' "Find folder" "fuzzy search, then cd"
            _menu_row finder Create 223 $'\xef\x81\xbc' "Open folder in Finder" "pick a folder first"
        } | _menu_select "Create" "↵ Run   Esc Back"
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

# Machine tools: read-only overview, disk usage and resource monitor
_menu_system() {
    local choice

    choice="$(
        {
            _menu_row fastfetch Machine 223 $'\xef\x82\x85' "Overview" "hardware and software"
            _menu_row disk Machine 150 $'\xef\x82\xa0' "Disk usage" "free space on /"

            if command -v btop >/dev/null 2>&1; then
                _menu_row monitor Machine 183 $'\xef\x8b\x9b' "Resource monitor" "CPU, memory, processes"
            fi
        } | _menu_select "System" "↵ Run   Esc Back"
    )" || return 0

    case "${choice%%$'\t'*}" in
        fastfetch) fastfetch ;;
        disk) df -h / ;;
        monitor) btop ;;
    esac
}

# Open the main menu, grouped as Navigate, Work, Machine and Help
menu() {
    command -v fzf >/dev/null 2>&1 || {
        echo "fzf is not installed."
        return 1
    }

    local choice result

    while true; do
        choice="$(
            {
                _menu_row files Navigate 150 $'\xef\x81\xbc' "Files" "Yazi: browse, preview, open"
                _menu_row find Navigate 147 $'\xef\x80\x82' "Find folder" "fuzzy search, then cd"
                _menu_row projects Navigate 147 $'\xef\x81\xbb' "Projects" "registered projects"
                _menu_row create Work 111 $'\xef\x81\xbc' "Create" "new file, folder or Finder"
                _menu_row git Work 216 $'\xee\x9c\xa5' "Git status" "read-only, all projects"
                _menu_row servers Work 111 $'\xef\x88\xb3' "Local servers" "ports in use"
                _menu_row system Machine 223 $'\xef\x82\x85' "System" "overview, disk, monitor"
                _menu_row guide Help 183 $'\xef\x84\x9c' "Command guide" "commands and shortcuts"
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
            find) cdf; return $? ;;
            git) gstat; return $? ;;
            servers) servers; return $? ;;
            create) _menu_create; return $? ;;
            system) _menu_system; return $? ;;
            guide) guide; return $? ;;
        esac
    done
}
