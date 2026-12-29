
#!/bin/bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"
ZSH_HOME="${ZDOTDIR:-$HOME}"

DRY_RUN=false
BACKUP_DIR=""

case "${1:-}" in
    --dry-run) DRY_RUN=true ;;
    "") ;;
    *)
        echo "Usage: $0 [--dry-run]" >&2
        exit 1
        ;;
esac

sources=(
    "$ROOT/zsh/zshrc"
    "$ROOT/config/ghostty/config.ghostty"
    "$ROOT/config/starship/starship.toml"
    "$ROOT/config/fastfetch/config.jsonc"
)

targets=(
    "$ZSH_HOME/.zshrc"
    "$CONFIG_HOME/ghostty/config.ghostty"
    "$CONFIG_HOME/starship.toml"
    "$CONFIG_HOME/fastfetch/config.jsonc"
)

labels=(
    "zshrc"
    "ghostty-config"
    "starship.toml"
    "fastfetch.jsonc"
)

# Validate all files before making any changes
for i in "${!sources[@]}"; do
    if [[ ! -f "${sources[$i]}" ]]; then
        echo "Missing source: ${sources[$i]}" >&2
        exit 1
    fi

    if [[ -d "${targets[$i]}" ]]; then
        echo "Unexpected directory: ${targets[$i]}" >&2
        exit 1
    fi
done

# Install a configuration file as a symbolic link
install_link() {
    local source="$1"
    local target="$2"
    local label="$3"
    local backup=""

    if [[ -L "$target" ]] && [[ "$(readlink "$target")" == "$source" ]]; then
        echo "Already linked: $target"
        return 0
    fi

    if $DRY_RUN; then
        if [[ -e "$target" || -L "$target" ]]; then
            echo "Would back up: $target"
        fi

        echo "Would link: $target -> $source"
        return 0
    fi

    mkdir -p "$(dirname "$target")"

    if [[ -e "$target" || -L "$target" ]]; then
        if [[ -z "$BACKUP_DIR" ]]; then
            mkdir -p "$STATE_HOME/macos-dotfiles/backups"
            BACKUP_DIR="$(mktemp -d "$STATE_HOME/macos-dotfiles/backups/$(date +%Y%m%d-%H%M%S)-XXXXXX")"
            echo "Backup directory: $BACKUP_DIR"
        fi

        backup="$BACKUP_DIR/$label"

        # Preserve the contents of existing symbolic links as well
        if [[ -L "$target" && -f "$target" ]]; then
            cp -pL "$target" "$backup.contents"
        fi

        mv "$target" "$backup"
    fi

    if ! ln -s "$source" "$target"; then
        if [[ -n "$backup" ]]; then
            mv "$backup" "$target"
        fi
        return 1
    fi

    echo "Linked: $target"
}

for i in "${!sources[@]}"; do
    install_link "${sources[$i]}" "${targets[$i]}" "${labels[$i]}"
done

echo

if $DRY_RUN; then
    echo "Dry run complete. No files were changed."
else
    echo "Installation complete. Restart your terminal."
fi
