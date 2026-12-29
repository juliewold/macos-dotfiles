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