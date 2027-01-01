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
| Option + Space  | Open Raycast            |
| Ctrl + Opt + Cmd + T | Show or hide Ghostty as a quick terminal (needs Accessibility access) |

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
| `cdf`      | Find a folder with fzf and go there         |
| `project`  | Go to a registered project by its short name; `-c` opens it in VS Code, `-f` in Finder |
| `mkcd`     | Create a folder (with subfolders) and enter it |
| `newdir`   | Create a folder without changing directory  |
| `newfile`  | Create a file in a folder and open it in VS Code |
| `finder`   | Open a folder in Finder                     |

`newfile` and `cdf` open a folder picker when you do not pass a folder. Existing
files and folders are never overwritten.

The quick menu (`Cmd + Shift + M`) is grouped into **Workspace** (Files, Projects,
New file, New folder) and **Development** (Git status, Local servers, System,
Command guide). The headings cannot be selected. **System** opens a submenu with
an overview, disk usage and btop.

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

## Raycast

`raycast/examples/` holds a template for a Raycast script command. Copy it to
the Raycast script folder (`~/.config/raycast/scripts`), change the path, and
refresh Raycast. Script commands only open apps or folders.

Your own scripts contain personal paths, so they stay out of this repository.
Keep them in `~/.config/macos-dotfiles/raycast/` instead, which is not tracked.

## Personal settings outside the repository

Project paths for the quick menu live in `~/.config/macos-dotfiles/projects.conf`
(one `Name|path` per line), and personal Raycast scripts live in
`~/.config/macos-dotfiles/raycast/`. Neither is in the repository.

## Repository structure

```text
macos-dotfiles/
├── bin/              # guide-check: verifies the command guide
├── config/
│   ├── fastfetch/
│   ├── ghostty/
│   └── starship/
├── guide/
├── raycast/examples/ # Template for a Raycast script command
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
