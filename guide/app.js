const commands = [
  // Navigation
  {
    category: "navigation",
    command: "guide",
    title: "Open the command guide",
    essential: true,
  },
  {
    category: "navigation",
    command: "menu",
    title: "Open the interactive menu",
    essential: true,
  },
  {
    category: "navigation",
    command: "ll",
    title: "List files and directories",
    essential: true,
  },
  {
    category: "navigation",
    command: "lt",
    title: "Display the directory tree",
  },
  {
    category: "navigation",
    command: "pwd",
    title: "Show the current directory",
  },
  { category: "navigation", command: "..", title: "Go up one directory" },
  { category: "navigation", command: "...", title: "Go up two directories" },
  {
    category: "navigation",
    command: "cd ~",
    title: "Go to the home directory",
  },
  {
    category: "navigation",
    command: "cd -",
    title: "Return to the previous directory",
  },
  {
    category: "navigation",
    command: "y",
    title: "Open the Yazi file manager",
    essential: true,
  },
  {
    category: "navigation",
    command: "open .",
    title: "Open the current directory in Finder",
  },
  {
    category: "navigation",
    command: "cdf",
    title: "Find a folder with fzf and go there",
    essential: true,
  },
  {
    category: "navigation",
    command: "project",
    title: "Pick a project by its short name and go there",
    essential: true,
  },
  {
    category: "navigation",
    command: "project -c name",
    title: "Open a project by name in VS Code",
  },
  {
    category: "navigation",
    command: "project -f name",
    title: "Open a project by name in Finder",
  },
  {
    category: "navigation",
    command: "mkcd New folder/subfolder",
    title: "Create a folder (with subfolders) and go into it",
  },
  {
    category: "navigation",
    command: "newdir New folder/subfolder",
    title: "Create a folder without changing directory",
  },
  {
    category: "navigation",
    command: "newfile -d New folder notes.md",
    title: "Create a file in a folder and open it in VS Code",
    essential: true,
  },
  {
    category: "navigation",
    command: "finder .",
    title: "Open a folder in Finder",
  },

  // Git
  {
    category: "git",
    command: "gs",
    title: "Check Git status",
    essential: true,
  },
  { category: "git", command: "gl", title: "View commit history" },
  { category: "git", command: "lg", title: "Open LazyGit", essential: true },
  {
    category: "git",
    command: "gstat",
    title: "Check Git status across registered projects",
  },
  { category: "git", command: "git diff", title: "Inspect unstaged changes" },
  {
    category: "git",
    command: "git diff --staged",
    title: "Inspect staged changes",
  },
  { category: "git", command: "git branch", title: "List local branches" },
  {
    category: "git",
    command: "git add -p",
    title: "Review and stage changes interactively",
  },
  {
    category: "git",
    command: 'git commit -m "message"',
    title: "Create a commit with a message",
  },
  {
    category: "git",
    command: "git push",
    title: "Push commits to the remote repository",
  },
  {
    category: "git",
    command: "git pull --ff-only",
    title: "Update the current branch without a merge commit",
  },

  // Development
  {
    category: "development",
    command: "vs .",
    title: "Open the current project in VS Code",
    essential: true,
  },
  {
    category: "development",
    command: "venv",
    title: "Create or activate a Python virtual environment",
  },
  {
    category: "development",
    command: "jdk",
    title: "List installed Java development kits",
  },
  {
    category: "development",
    command: "dev",
    title: "Start the project's development server",
    essential: true,
  },
  {
    category: "development",
    command: "dev --dry-run",
    title: "Preview the development command",
  },
  {
    category: "development",
    command: "servers",
    title: "List local development servers",
  },

  // System
  {
    category: "system",
    command: "reload",
    title: "Reload the shell configuration",
  },
  {
    category: "system",
    command: "dotfiles",
    title: "Open the dotfiles repository",
  },
  { category: "system", command: "clear", title: "Clear the terminal screen" },
  {
    category: "system",
    command: "fastfetch",
    title: "Display system information",
  },

  // Keyboard shortcuts
  {
    category: "shortcuts",
    command: "⌘ + Shift + M",
    title: "Open the quick menu",
  },
  {
    category: "shortcuts",
    command: "⌘ + Shift + H",
    title: "Open the command guide",
  },
  {
    category: "shortcuts",
    command: "Ctrl + R",
    title: "Search command history",
  },
  { category: "shortcuts", command: "Ctrl + T", title: "Search for files" },
  {
    category: "shortcuts",
    command: "Ctrl + C",
    title: "Interrupt a running command",
  },
  { category: "shortcuts", command: "⌘ + T", title: "Open a new terminal tab" },
  { category: "shortcuts", command: "⌥ + Space", title: "Open Raycast" },
  {
    category: "shortcuts",
    command: "Esc",
    title: "Go back or close the interactive menu",
  },
];

const search = document.querySelector("#search");
const container = document.querySelector("#commands");
const buttons = document.querySelectorAll("[data-category]");

let category = "essentials";

// Copy commands, including support for locally opened HTML files
async function copyCommand(command) {
  try {
    await navigator.clipboard.writeText(command);
  } catch {
    const input = document.createElement("textarea");
    const previousFocus = document.activeElement;

    input.value = command;
    input.style.position = "fixed";
    input.style.opacity = "0";

    document.body.appendChild(input);
    input.select();

    try {
      if (!document.execCommand("copy")) {
        throw new Error("Copy failed");
      }
    } finally {
      input.remove();
      previousFocus?.focus();
    }
  }
}

// Render the selected category or matching search results
function render() {
  const query = search.value.trim().toLowerCase();

  const results = commands.filter((item) => {
    if (query) {
      return `${item.command} ${item.title} ${item.category}`
        .toLowerCase()
        .includes(query);
    }

    return category === "essentials"
      ? item.essential
      : item.category === category;
  });

  container.replaceChildren();

  if (results.length === 0) {
    const message = document.createElement("p");
    message.className = "empty-state";
    message.textContent = "No matching commands.";
    container.appendChild(message);
    return;
  }

  for (const item of results) {
    const row = document.createElement("article");
    row.className = "command-row";

    const content = document.createElement("div");
    content.className = "command-main";

    const title = document.createElement("h2");
    title.className = "command-title";
    title.textContent = item.title;

    const code = document.createElement(
      item.category === "shortcuts" ? "kbd" : "code",
    );

    if (item.category !== "shortcuts") {
      code.className = "command-code";
    }

    code.textContent = item.command;

    content.append(title, code);
    row.appendChild(content);

    if (item.category !== "shortcuts") {
      const copy = document.createElement("button");
      copy.className = "copy-button";
      copy.textContent = "Copy";

      copy.addEventListener("click", async () => {
        try {
          await copyCommand(item.command);
          copy.textContent = "Copied!";
          copy.classList.add("copied");
        } catch {
          copy.textContent = "Copy failed";
        }

        setTimeout(() => {
          copy.textContent = "Copy";
          copy.classList.remove("copied");
        }, 1500);
      });

      row.appendChild(copy);
    }

    container.appendChild(row);
  }
}

// Category navigation
buttons.forEach((button) => {
  button.addEventListener("click", () => {
    category = button.dataset.category;
    search.value = "";

    buttons.forEach((item) => {
      const active = item === button;
      item.classList.toggle("active", active);
      item.setAttribute("aria-pressed", String(active));
    });

    render();
  });
});

search.addEventListener("input", render);

render();
