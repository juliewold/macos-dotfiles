# macOS Dotfiles

A minimal, personalized macOS terminal environment built around Ghostty, Zsh, and the Catppuccin Mocha color palette.

## Features

- Ghostty terminal with Catppuccin Mocha styling
- Starship prompt and a custom Fastfetch welcome screen
- Autosuggestions and syntax highlighting
- Fuzzy file search and interactive completion
- Searchable command history
- Configurable project navigation menu
- Offline command guide
- Safe, repeatable installation with configuration backups

## Installation

Requires macOS, Git, and [Homebrew](https://brew.sh/).

Tested on Apple Silicon.

```bash
mkdir -p ~/Developer
git clone https://github.com/juliewold/macos-dotfiles.git ~/Developer/macos-dotfiles
cd ~/Developer/macos-dotfiles

brew bundle --no-upgrade
./install.sh --dry-run
./install.sh
```

Restart Ghostty after installation.

Existing configuration files are backed up under `~/.local/state/macos-dotfiles/backups` by default.

## Keyboard shortcuts

| Shortcut        | Action                  |
| --------------- | ----------------------- |
| Cmd + Shift + M | Open quick menu         |
| Cmd + Shift + H | Open command guide      |
| Cmd + T         | Open a new terminal tab |
| Ctrl + R        | Search command history  |
| Ctrl + T        | Search files            |

## Custom commands

| Command    | Description                                 |
| ---------- | ------------------------------------------- |
| `menu`     | Open the interactive menu                   |
| `guide`    | Open the offline command guide              |
| `dotfiles` | Navigate to the configuration repository    |
| `gstat`    | Check Git status across registered projects |
| `dev`      | Start a local development server            |
| `servers`  | List local development servers              |
| `venv`     | Create or activate a Python environment     |
| `jdk`      | Manage the active Java version              |
| `reload`   | Reload the shell configuration              |

Python, Java, Node.js, Bun, and VS Code are optional development tools installed separately. The development server helper uses `jq` for package.json-based projects.

## Personal projects

Create a local project configuration:

```bash
mkdir -p ~/.config/macos-dotfiles
```

Create `~/.config/macos-dotfiles/projects.conf` using this format:

```text
Website|~/Developer/website
University|~/Documents/university
```

Personal project paths are kept outside the repository.

## Repository structure

```text
macos-dotfiles/
├── config/
│   ├── fastfetch/
│   ├── ghostty/
│   └── starship/
├── guide/
├── zsh/
├── Brewfile
├── install.sh
├── LICENSE
└── README.md
```

## Credits

Built with [Ghostty](https://ghostty.org/), [Starship](https://starship.rs/), [Fastfetch](https://github.com/fastfetch-cli/fastfetch), and the [Catppuccin](https://catppuccin.com/) color palette.

## License

MIT License.
