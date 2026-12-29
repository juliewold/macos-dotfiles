# Create and activate a project-local Python environment
venv() {
    local py

    if [[ ! -e .venv && ! -L .venv ]]; then
        py="$DOTFILES_BREW_PREFIX/bin/python3"

        if [[ ! -x "$py" || -z "$DOTFILES_BREW_PREFIX" ]]; then
            py="$(command -v python3)" || {
                echo "Python 3 is not installed."
                return 1
            }
        fi

        echo "Creating virtual environment..."
        "$py" -m venv .venv || return 1
    fi

    if [[ ! -r .venv/bin/activate ]]; then
        echo "Invalid virtual environment."
        return 1
    fi

    source .venv/bin/activate
    python --version
}

# List installed JDKs or select a Java version
jdk() {
    if [[ -z "$1" ]]; then
        /usr/libexec/java_home -V
        return
    fi

    local java_home

    java_home="$(/usr/libexec/java_home -F -v "$1" 2>/dev/null)" || {
        echo "JDK $1 not found."
        return 1
    }

    export JAVA_HOME="$java_home"
    path=("$JAVA_HOME/bin" "${path[@]}")
    export PATH

    java -version
}

# Browse files and retain the selected directory
y() {
    command -v yazi >/dev/null 2>&1 || {
        echo "Yazi is not installed."
        return 1
    }

    local tmp cwd result
    tmp="$(mktemp -t yazi-cwd)" || return 1

    command yazi "$@" --cwd-file="$tmp"
    result=$?

    cwd="$(<"$tmp")"

    if [[ -n "$cwd" && -d "$cwd" ]]; then
        builtin cd -- "$cwd"
    fi

    command rm -f -- "$tmp"
    return "$result"
}

# Navigate to the dotfiles repository
dotfiles() {
    builtin cd -- "$DOTFILES_DIR" &&
        git --no-optional-locks status -sb
}

# Detect and start a local development server
dev() {
    local manager=npm
    local -a cmd=()

    if [[ -f package.json ]] && command -v jq >/dev/null 2>&1; then
        if [[ -f bun.lock || -f bun.lockb ]]; then
            manager=bun
        fi

        if jq -e '.scripts.dev | strings | length > 0' package.json >/dev/null 2>&1; then
            cmd=("$manager" run dev)
        elif jq -e '.scripts.start | strings | length > 0' package.json >/dev/null 2>&1; then
            cmd=("$manager" run start)
        fi
    fi

    if (( ${#cmd} == 0 )) && [[ -f manage.py ]]; then
        if [[ -x .venv/bin/python ]]; then
            cmd=(.venv/bin/python manage.py runserver)
        else
            cmd=(python3 manage.py runserver)
        fi
    fi

    if (( ${#cmd} == 0 )); then
        echo "No supported development server found."
        return 1
    fi

    printf 'Command:'
    printf ' %q' "${cmd[@]}"
    printf '\n'

    if [[ "${1:-}" == "--dry-run" ]]; then
        return 0
    fi

    "${cmd[@]}"
}

# List local development servers without modifying them
servers() {
    local rows port pid process directory
    local pattern='^(node|bun|deno|python|java|ruby|php|go|postgres|redis|mongod|caddy|nginx|httpd|vite)[0-9.]*$'

    rows="$(lsof -nP -iTCP -sTCP:LISTEN -a -u "$USER" 2>/dev/null |
        awk 'NR>1 {
            n = split($9, a, ":")
            print a[n] "\t" $2 "\t" $1
        }' |
        sort -u |
        while IFS=$'\t' read -r port pid process; do
            directory="$(lsof -a -p "$pid" -d cwd -Fn 2>/dev/null |
                sed -n 's/^n//p')"

            [[ -z "$directory" || "$directory" == / ||
               "$directory" == "$HOME"/Library/* ]] && continue

            [[ "${(L)process}" =~ $pattern ]] || continue

            printf '%-8s %-16s %s\n' "$port" "$process" "$directory"
        done)"

    if [[ -z "$rows" ]]; then
        echo "No matching development servers found."
        return 0
    fi

    printf '%-8s %-16s %s\n' PORT PROCESS DIRECTORY
    print -r -- "$rows"
}

# Open the offline command guide
guide() {
    open "$DOTFILES_DIR/guide/index.html"
}