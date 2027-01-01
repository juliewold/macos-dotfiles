# Create folders and files without typing long paths.
# Nothing is overwritten: existing files and folders are reported and left alone.
# Names may contain spaces and non-ASCII letters.
#
#   cdf               find a folder with fzf and go there
#   newdir <path>     create a folder (and missing parents), stay where you are
#   mkcd <path>       create a folder (and missing parents), then go into it
#   newfile [-d dir] [name]   create an empty file and open it in VS Code
#   finder [path]     open a folder in Finder

# _valid_name <name> [allow-slash]: rejects empty names, "." and "..",
# control characters, and "/" unless allow-slash is set.
_valid_name() {
    local name=$1 allow_slash=${2:-0}

    if [[ -z $name || $name == "." || $name == ".." ]]; then
        print -u2 "Invalid name."
        return 1
    fi

    if [[ $name == *[[:cntrl:]]* ]]; then
        print -u2 "Name contains control characters."
        return 1
    fi

    if (( ! allow_slash )) && [[ $name == */* ]]; then
        print -u2 "Name cannot contain /."
        return 1
    fi

    return 0
}

# _pick_dir [query]: search the registered projects and folders under your
# home directory with fzf. Projects show their short name; folders show a
# short path. Prints the chosen absolute path. Esc cancels.
_pick_dir() {
    command -v fzf >/dev/null 2>&1 || {
        print -u2 "fzf is not installed."
        return 1
    }

    local query=${1:-} selected directory

    selected="$(
        {
            _project_list | awk -F'\t' '{ printf "%s\t★ %s\n", $2, $1 }'
            if command -v fd >/dev/null 2>&1; then
                fd --type d --max-depth 4 . "$HOME" \
                    --exclude Library --exclude Applications --exclude Backups \
                    --exclude Caches --exclude node_modules --exclude .Trash \
                    --exclude dist --exclude build 2>/dev/null |
                awk -v home="$HOME" '{
                    short = $0
                    if (index($0, home) == 1) short = "~" substr($0, length(home) + 1)
                    printf "%s\t%s\n", $0, short
                }'
            fi
        } | awk -F'\t' '!seen[$1]++' |
        fzf --delimiter=$'\t' --with-nth=2 --layout=reverse --height=70% \
            --border=rounded --border-label=' Choose folder ' --border-label-pos=2 \
            --prompt='folder › ' --query="$query" \
            --preview 'ls -1A -- {1} 2>/dev/null | head -40' \
            --footer='↵ Select   Esc Back'
    )" || return 1

    selected="${selected%%$'\t'*}"
    [[ -n $selected ]] || return 1
    print -r -- "$selected"
}

# cdf [search]: find a folder with fzf and change into it.
cdf() {
    local dir
    dir="$(_pick_dir "$*")" || return 0
    builtin cd -- "$dir" || return 1
}

# newdir <path>: create a folder, including missing parent folders.
# Does not change directory. Use mkcd to create and enter the folder.
newdir() {
    local target=$1

    _valid_name "$target" 1 || return 1

    if [[ -e $target && ! -d $target ]]; then
        print -u2 "A file with this name already exists, not changed: $target"
        return 1
    fi

    if [[ -d $target ]]; then
        print "Already exists: $target"
        return 0
    fi

    mkdir -p -- "$target" || return 1
    print "Created: $target"
}

# mkcd <path>: create a folder (with subfolders if needed) and go into it.
mkcd() {
    if [[ -z $1 ]]; then
        print -u2 "Usage: mkcd <folder> or mkcd <folder/subfolder>"
        return 1
    fi

    newdir "$1" || return 1
    builtin cd -- "$1" || return 1
}

# newfile [-d dir] [name]: create an empty file and open it in VS Code.
# Without -d you choose the folder with fzf. Without a name you are asked for one.
# An existing file is never overwritten.
newfile() {
    local dir="" name

    if [[ $1 == -d ]]; then
        [[ -n $2 ]] || { print -u2 "Usage: newfile -d <folder> [name]"; return 1 }
        dir=$2
        shift 2
    fi

    if [[ -z $dir ]]; then
        dir="$(_pick_dir)" || { print "Cancelled."; return 0 }
    fi

    [[ -d $dir ]] || { print -u2 "Folder does not exist: $dir"; return 1 }

    name="$*"
    if [[ -z $name ]]; then
        print -n "File name (empty = cancel): "
        read -r name
        [[ -n $name ]] || { print "Cancelled."; return 0 }
    fi

    _valid_name "$name" || return 1

    local file="$dir/$name"

    if [[ -e $file || -L $file ]]; then
        print -u2 "Already exists, not overwritten: $file"
        return 1
    fi

    # noclobber makes the redirect fail if the file appears in the meantime
    ( set -C; : > "$file" ) || { print -u2 "Could not create: $file"; return 1 }
    print "Created: $file"

    if command -v code >/dev/null 2>&1; then
        code -- "$file"
    else
        open -- "$file"
    fi
}

# finder [path]: open a folder in Finder (default: the current folder)
finder() {
    open -- "${1:-.}"
}
