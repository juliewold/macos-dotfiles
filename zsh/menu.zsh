
# Quick menu. Each row is "key<TAB>display": fzf shows the display field and
# the key is returned. Heading rows have the key "#" and cannot be selected.

# _menu_row <key> <colour> <icon> <label> <hint>
_menu_row() {
    printf '%s\t\e[38;5;%sm%s\e[0m  \e[1;38;5;255m%-16s\e[0m \e[38;5;245m%s\e[0m\n' \
        "$1" "$2" "$3" "$4" "$5"
}

# _menu_heading <text>: a category heading that cannot be selected
_menu_heading() {
    printf '#\t\e[1;38;5;183m%s\e[0m\n' "$1"
}

# _short_path <path>: show a path with ~ instead of the home folder
_short_path() {
    print -r -- "${1/#$HOME/\~}"
}

# Display an interactive selection menu. Reads rows from stdin. The menu is as
# tall as its content, and the cursor skips heading rows.
_menu_select() {
    local rows state height
    local -a args

    rows="$(cat)"
    height=$(( $(print -r -- "$rows" | grep -c '') + 6 ))
    (( height > 30 )) && height=30

    args=(
        --ansi
        --delimiter=$'\t'
        --with-nth=2
        --layout=reverse
        --height=$height
        --border=rounded
        --border-label=" $1 "
        --border-label-pos=2
        --prompt='› '
        --pointer='▌'
        --info=inline-right
        --exact
        --no-extended
        --tiebreak=index
        --color=pointer:#f5e0dc,marker:#f5e0dc
        --footer="$2"
    )

    if print -r -- "$rows" | grep -q $'^#\t'; then
        state="$(mktemp -t menu-focus)" || return 1
        # Moving onto a heading moves on again: down when moving down or at the
        # top, up when moving up. The previous index is kept in $state.
        args+=(
            --bind 'load:pos(2)'
            --bind "focus:transform:prev=\$(cat '$state' 2>/dev/null); echo {n} > '$state'; if [ {1} = '#' ]; then if [ {n} -eq 0 ] || [ {n} -ge \${prev:-0} ]; then echo down; else echo up; fi; fi"
        )
    fi

    print -r -- "$rows" | fzf "${args[@]}"
    local rc=$?

    [[ -n ${state:-} ]] && command rm -f -- "$state"
    return $rc
}

# Actions for one project. The project is shown by its short name.
_menu_project_actions() {
    local directory=$1 name=$2 action

    action="$(
        {
            _menu_row cd 116 $'\xef\x84\xa0' "Go to directory" "open a shell here"
            _menu_row finder 223 $'\xef\x81\xbc' "Open in Finder" "show the folder"

            if command -v code >/dev/null 2>&1; then
                _menu_row vscode 111 $'\xee\x9c\x8c' "Open in VS Code" "edit the project"
            fi

            if command -v lazygit >/dev/null 2>&1; then
                _menu_row git 216 $'\xee\x9c\xa5' "Open LazyGit" "commit and branch"
            fi

            if [[ -f $directory/package.json || -f $directory/manage.py ]]; then
                _menu_row server 150 $'\xef\x88\xb3' "Start dev server" "run the app locally"
            fi

            if command -v gh >/dev/null 2>&1 &&
                git -C "$directory" remote get-url origin 2>/dev/null | grep -q 'github.com'; then
                _menu_row github 183 $'\xef\x82\x9b' "Open on GitHub" "web repository"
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
                _menu_row "$directory" 147 $'\xef\x81\xbb' "$name" "$(_short_path "$directory")"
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

# New folder: pick the parent folder, then type the name
_menu_new_folder() {
    local parent name

    parent="$(_pick_dir)" || return 0
    print -n "Folder name (empty = cancel): "
    read -r name
    [[ -n $name ]] || { print "Cancelled."; return 0 }
    newdir "$parent/$name"
}

# Machine tools: read-only overview, disk usage and resource monitor
_menu_system() {
    local choice

    choice="$(
        {
            _menu_row fastfetch 223 $'\xef\x82\x85' "Overview" "hardware and software"
            _menu_row disk 150 $'\xef\x82\xa0' "Disk usage" "free space on /"

            if command -v btop >/dev/null 2>&1; then
                _menu_row monitor 183 $'\xef\x8b\x9b' "Resource monitor" "CPU, memory, processes"
            fi
        } | _menu_select "System" "↵ Run   Esc Back"
    )" || return 0

    case "${choice%%$'\t'*}" in
        fastfetch) fastfetch ;;
        disk) df -h / ;;
        monitor) btop ;;
    esac
}

# Open the main menu: Workspace and Development
menu() {
    command -v fzf >/dev/null 2>&1 || {
        echo "fzf is not installed."
        return 1
    }

    local choice

    while true; do
        choice="$(
            {
                _menu_heading "WORKSPACE"
                _menu_row files 150 $'\xef\x81\xbc' "Files" "Yazi: browse, preview, open"
                _menu_row projects 147 $'\xef\x81\xbb' "Projects" "registered projects"
                _menu_row newfile 111 $'\xef\x85\x9b' "New file" "in VS Code, pick a folder"
                _menu_row newdir 150 $'\xef\x81\xbc' "New folder" "pick a folder, type a name"

                _menu_heading "DEVELOPMENT"
                _menu_row git 216 $'\xee\x9c\xa5' "Git status" "read-only, all projects"
                _menu_row servers 111 $'\xef\x88\xb3' "Local servers" "ports in use"
                _menu_row system 223 $'\xef\x82\x85' "System" "overview, disk, monitor"
                _menu_row guide 183 $'\xef\x84\x9c' "Command guide" "commands and shortcuts"
            } | _menu_select "Quick menu" "↵ Open   Esc Close"
        )" || return 0

        case "${choice%%$'\t'*}" in
            "#") continue ;;
            files) y; return $? ;;
            projects)
                _menu_projects
                (( $? == 130 )) && continue
                return $?
                ;;
            newfile) newfile; return $? ;;
            newdir) _menu_new_folder; return $? ;;
            git) gstat; return $? ;;
            servers) servers; return $? ;;
            system) _menu_system; return $? ;;
            guide) guide; return $? ;;
        esac
    done
}
