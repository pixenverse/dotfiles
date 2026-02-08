# Dotfiles

Personal development environment for macOS. One command to go from a fresh Mac to a fully configured setup with Neovim, iTerm2, Zsh, and all the tooling I use daily.

## What's Inside

### Neovim (`nvim/`)

Full Neovim configuration built for TypeScript/React development, managed by [lazy.nvim](https://github.com/folke/lazy.nvim).

**Theme:** Catppuccin Mocha

**Plugins:**

| Category | Plugins |
|----------|---------|
| Navigation | Telescope (fuzzy finder), Neo-tree (file tree), Harpoon (quick file switching) |
| LSP | Native nvim 0.11+ LSP with Mason auto-install: TypeScript, Lua, CSS, HTML, JSON, Tailwind, ESLint |
| Completion | nvim-cmp with LSP, buffer, path, and snippet sources (LuaSnip + friendly-snippets) |
| Git | Gitsigns (gutter + inline blame), Fugitive (git commands), Diffview (side-by-side diffs) |
| Editor | Treesitter (syntax highlighting + text objects), autopairs, auto-close HTML tags, surround, comments (JSX/TSX-aware) |
| UI | Lualine (statusline), Bufferline (buffer tabs), indent guides, inline color preview, which-key, nvim-notify |
| Diagnostics | Trouble (better quickfix), todo-comments |

**Key mappings** (Leader = Space):

| Key | Action |
|-----|--------|
| `<Space>ff` | Find files |
| `<Space>fg` | Live grep |
| `<Space>e` | Toggle file explorer |
| `<Space>gg` | Open Lazygit |
| `<Space>ha` | Harpoon add file |
| `<Space>1-4` | Harpoon jump to file 1-4 |
| `gd` | Go to definition |
| `gr` | Find references |
| `<Space>la` | Code action |
| `<Space>lr` | Rename symbol |
| `jk` or `jj` | Exit insert mode |

### iTerm2 (`iterm/`)

- **Preferences** (`com.googlecode.iterm2.plist`) - Full iTerm2 configuration including profiles, fonts, keybindings, and appearance settings. Imported via `defaults import` at install time.
- **Auto-layout script** (`layout.py`) - Python script that runs on iTerm2 startup via the Scripts/AutoLaunch mechanism. Automatically creates a pane layout for every new window:

```
+----------------------------------+
|           Top Pane               |
+----------+----------+------------+
| Bottom 1 | Bottom 2 | Bottom 3   |
+----------+----------+------------+
```

- **Color themes** (`themes/`) - Four Nordic Dusk color scheme variants:
  - Nordic-Dusk-Norr
  - Nordic-Dusk-Oster
  - Nordic-Dusk-Soder
  - Nordic-Dusk-Vaster

### Zsh (`zsh/`)

- [Oh My Zsh](https://ohmyz.sh/) with the `robbyrussell` theme
- Git plugin enabled
- `vim` and `vi` aliased to `nvim`
- `$EDITOR` set to `nvim`
- Conditional sourcing for Google Cloud SDK and Turso (won't error if not installed)

### Git (`git/`)

- `.gitconfig` - Alias (`co` = checkout), editor set to Cursor
- `.gitignore` - Global ignores for `.vercel` and `.env*.local`

### GitHub CLI (`gh/`)

- HTTPS protocol for git operations
- `co` alias for `gh pr checkout`

### Homebrew (`Brewfile`)

Core tools installed via `brew bundle`:

- **Editor:** neovim
- **Search:** ripgrep, fd
- **Git:** gh (GitHub CLI), lazygit
- **Infrastructure:** terraform, k9s, kustomize, skaffold
- **Databases:** turso, supabase
- **Services:** stripe CLI, railway, ngrok
- **Other:** act (GitHub Actions local runner), circleci, cloc, ffmpeg

## Installation

### Quick Start

```bash
git clone git@github.com:YOUR_USERNAME/dotfiles.git ~/.dotfiles
~/.dotfiles/install.sh
```

### What the Installer Does

The install script runs through these steps in order:

1. **Homebrew** - Installs Homebrew if not present
2. **Brew packages** - Installs everything from the Brewfile
3. **Oh My Zsh** - Installs the framework if not present
4. **Shell config** - Symlinks `.zshrc` and `.zprofile`
5. **Git config** - Symlinks `.gitconfig` and `.gitignore`
6. **Neovim** - Symlinks the entire `nvim/` directory to `~/.config/nvim`
7. **GitHub CLI** - Symlinks `config.yml` to `~/.config/gh/`
8. **iTerm2 preferences** - Imports the plist via `defaults import` (substitutes your home directory automatically)
9. **iTerm2 layout script** - Symlinks `layout.py` into iTerm2's AutoLaunch scripts directory
10. **iTerm2 themes** - Opens `.itermcolors` files for import (accept the prompts in iTerm2)
11. **Neovim plugins** - Runs `Lazy sync` headlessly to install all plugins

Existing files are backed up with a `.backup` suffix before being replaced.

### Post-Install

After running the installer, you still need to:

```bash
# Set your git identity
git config --global user.name "Your Name"
git config --global user.email "your@email.com"

# Authenticate GitHub CLI
gh auth login

# Open Neovim once to let Mason install LSP servers
nvim
```

Then in iTerm2:
- Go to **Preferences > Profiles > Colors > Color Presets** and select your preferred Nordic Dusk variant

## Repository Structure

```
~/.dotfiles/
├── install.sh                          # Main installer script
├── Brewfile                            # Homebrew packages
├── git/
│   ├── .gitconfig                      # Git aliases, editor
│   └── .gitignore                      # Global ignore patterns
├── zsh/
│   ├── .zshrc                          # Shell config, aliases, plugins
│   └── .zprofile                       # Homebrew PATH init
├── nvim/
│   ├── init.lua                        # Entry point, lazy.nvim bootstrap
│   ├── lazy-lock.json                  # Plugin version lockfile
│   └── lua/
│       ├── config/
│       │   ├── options.lua             # Core editor settings
│       │   ├── keymaps.lua             # Key mappings
│       │   └── autocmds.lua            # Auto commands
│       └── plugins/
│           ├── ui.lua                  # Theme, statusline, bufferline
│           ├── lsp.lua                 # LSP servers, completions
│           ├── editor.lua              # Treesitter, pairs, surround
│           ├── navigation.lua          # Telescope, Neo-tree, Harpoon
│           └── git.lua                 # Gitsigns, Fugitive, Diffview
├── iterm/
│   ├── com.googlecode.iterm2.plist     # Full iTerm2 preferences
│   ├── layout.py                       # Auto-launch pane layout script
│   ├── iterm-layout.applescript        # AppleScript version of layout
│   └── themes/
│       ├── Nordic-Dusk-Norr.itermcolors
│       ├── Nordic-Dusk-Oster.itermcolors
│       ├── Nordic-Dusk-Soder.itermcolors
│       └── Nordic-Dusk-Vaster.itermcolors
└── gh/
    └── config.yml                      # GitHub CLI preferences
```

## Requirements

- macOS (tested on Apple Silicon)
- Git
- Internet connection (for Homebrew, Oh My Zsh, and plugin installs)
- [iTerm2](https://iterm2.com/) (optional but recommended - install before running the script)

## Updating

Configs are symlinked, so editing files in `~/.dotfiles/` immediately takes effect. To sync changes:

```bash
cd ~/.dotfiles
git add -A && git commit -m "Update configs"
git push
```

On another machine:

```bash
cd ~/.dotfiles
git pull
```

No need to re-run the installer unless new symlinks or brew packages were added.
