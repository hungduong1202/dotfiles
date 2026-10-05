# 🚀 macOS Dotfiles & System Configuration (`nix-darwin` + `home-manager`)

A modular, declarative macOS system and user environment configuration built with **Nix**, **Nix-Darwin**, and **Home Manager**, featuring the **AeroSpace** tiling window manager, **Ghostty**, **Tmux**, **Mise**, **Neovim**, and a system-wide **Catppuccin Mocha** theme.

---

## 📌 Architecture & Repository Structure

The repository follows a clean, modular Nix Flake architecture that strictly separates system-level configurations (`nix-darwin`) from user-level environment configurations (`home-manager`).

```
.
├── flake.nix             # Entrypoint flake (inputs, outputs & nix-darwin configurations)
├── flake.lock            # Lockfile managing exact versions of all flake inputs
├── config.nix            # User configuration (Username, Email, System, Hostname)
├── Makefile              # Build, Test, Deploy, and Maintenance shortcut targets
│
├── modules/              # Nix-Darwin System Modules (macOS system-level settings)
│   ├── aerospace.nix     # AeroSpace Tiling Window Manager & Keybindings
│   ├── apps.nix          # Applications & CLI tools (Nixpkgs & Homebrew Cask/Brew/MAS)
│   ├── host-users.nix    # Hostname, System User definitions & Permissions
│   ├── jankyborders.nix  # Active window border highlighting (Catppuccin mauve)
│   ├── nix-core.nix      # Core Nix settings (Flakes, Binary Caches, Garbage Collection)
│   └── system.nix        # macOS System Defaults (Dock, Finder, Trackpad, TouchID sudo)
│
├── home/                 # Home-Manager User Modules (User environment settings)
│   ├── default.nix       # Home-Manager entrypoint
│   ├── shell.nix         # Zsh, aliases, Zoxide, FZF, direnv, eza, bat, btop, lazygit, yazi
│   ├── packages.nix      # CLI/Dev tools (yazi, fastfetch...), Custom scripts (tmux-sessionizer)
│   ├── editors.nix       # Neovim (config symlinked from dotfiles/nvim/nvim)
│   ├── git.nix           # Git, Git-LFS, Delta diff viewer
│   ├── starship.nix      # Starship Prompt customization
│   ├── tmux.nix          # Native Nix Tmux + Catppuccin Mocha + Resurrect/Continuum
│   ├── mise.nix          # Mise Version Manager (Node, Python, Rust, Java, Dotnet, etc.)
│   ├── ghostty.nix       # Ghostty Terminal configuration (Glassmorphism)
│   └── theme.nix         # catppuccin/nix: Catppuccin Mocha for all supported programs
│
├── scripts/              # Shell scripts packaged with writeShellApplication (tmux-sessionizer)
│
└── dotfiles/             # Raw dotfiles symlinked into `$HOME/.config`
    └── nvim/nvim/        # Neovim config (lazy.nvim): lua/{config,plugins,custom}, after/lsp/
```

---

## ✨ Key Features

- 🖥️ **AeroSpace Tiling Window Manager**: Keyboard-driven window management with Vim keybindings (`Alt+H/J/K/L`) and multi-monitor workspace switching (`QWERT` for Main Monitor, `ASDFG` for Secondary Monitor).
- 🎨 **Unified Theme**: Catppuccin Mocha everywhere via [`catppuccin/nix`](https://github.com/catppuccin/nix) (Ghostty, tmux, delta, bat, btop, lazygit, yazi, fzf, starship, eza) plus Neovim and `JankyBorders` (mauve accent). `Ghostty` uses background blur (Glassmorphism).
- ⚡ **Modern Neovim Plugins**: Includes `blink.cmp` (Rust-based completion engine), `folke/snacks.nvim` (picker, explorer, terminal, lazygit, dashboard), native `vim.lsp.config` with per-server overrides in `after/lsp/`, `nvim-lint`, `nvim-dap`, `render-markdown.nvim`, and custom Flutter Clean Architecture code generation commands (`<leader>fp`).
- 📂 **Terminal File Manager & Tools**: Powered by `yazi` (Rust-based file manager with image previews), `fastfetch`, `eza`, `bat`, `ripgrep`, and `zoxide`.
- 🔄 **Tmux Automation**: Integrated `tmux-sessionizer` for `fzf`-driven project workspace switching, paired with automatic session save & restore (`tmux-resurrect` + `tmux-continuum`).
- 🛠️ **Language Version Management with `mise`**: Declaratively manages Node.js, Python, Rust, Java, Dotnet, and UV runtimes without cluttering system paths.
- 🔐 **TouchID Sudo & System Polish**: Enables TouchID authentication for `sudo` in Terminal (`pam-reattach`), zero-delay Dock autohide, and developer-friendly Finder defaults.

---

## 🛠️ Installation & Getting Started

### 1. Prerequisites
- macOS running on Apple Silicon (M1/M2/M3/M4) or Intel.
- Install **Nix Package Manager**:
  ```bash
  curl --proto '=https' --tlsv1.2 -sSf -L https://install.determinate.systems/nix | sh -s -- install
  ```
- Install **Homebrew** (if not already installed):
  ```bash
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  ```

### 2. Configure Personal Settings
Edit `config.nix` to match your personal details:
```nix
{
  username = "hung.duong";
  useremail = "hung.duong@successsoftware.global";
  system = "aarch64-darwin"; # Use "x86_64-darwin" for Intel Macs
  hostname = "HUNGDUONG-MAC";
}
```

### 3. Build & Deploy

Dry-run test your configuration (requires no `sudo`):
```bash
make test
```

Apply the configuration to your system (requires `sudo` / TouchID):
```bash
make deploy
```

---

## 📑 Makefile Commands Cheat Sheet

| Command | Description |
| :--- | :--- |
| `make build` | Builds the system derivation to `./result` without applying changes. |
| `make check` | Validates flake syntax and outputs. |
| `make fmt` | Formats all Nix files using `alejandra`. |
| `make lint` | Lints Nix files with `statix` + `deadnix`. |
| `make dry-run` | Shows package changes between the running system and the new build (`nix store diff-closures`). |
| `make test` | Runs the full verification pipeline: `fmt` ➔ `lint` ➔ `check` ➔ `build` ➔ `dry-run`. |
| `make deploy` | Builds and applies (`darwin-rebuild switch`) configuration to macOS. |
| `make switch` | Applies the latest build from `./result` without rebuilding. |
| `make clean` | Removes `./result` build symlinks and cleans up package caches. |
| `make gc` | Runs full Nix Garbage Collection (system-wide and user-wide). |
| `make update` | Updates all flake input dependencies in `flake.nix`. |

---

## ⌨️ Useful Keybindings & Aliases

### AeroSpace (Window Manager)
- `Alt + H / J / K / L`: Focus Left / Down / Up / Right window.
- `Alt + Shift + H / J / K / L`: Move window Left / Down / Up / Right.
- `Alt + [Q,W,E,R,T]`: Switch to Workspace on Main Monitor.
- `Alt + [A,S,D,F,G]`: Switch to Workspace on Secondary Monitor.
- `Alt + Shift + [Q,W,E,R,...]`: Move active window to target Workspace.
- `Alt + Period (.)`: Focus next monitor.
- `Alt + Shift + Space`: Toggle Floating / Tiling mode.
- `Alt + Semicolon (;)`: Enter Resize Mode (`Esc` or `Enter` to exit).
- `Alt + Shift + Semicolon`: Service Mode (`r` reset layout, `f` toggle float, `Esc` reload config).

### Terminal & Shell Aliases
- `n` ➔ Launch default custom Neovim (`nvim`).
- `y` ➔ Launch `yazi` file manager (cd into the directory you exit in).
- `ff` ➔ Run `fastfetch` system info display.
- `zi` ➔ Interactive `zoxide` directory jumper (`fzf`).
- `lg` ➔ Open `lazygit`.
- `ls` / `ll` / `la` / `lt` ➔ Modern file listing using `eza` with icons and git status.
- `m` / `md` ➔ Short for `make` / `make deploy`.
- `Ctrl + a` + `f` ➔ Launch `tmux-sessionizer` project picker in a popup (roots: `~/workspace`, `~/nix-config`, `~/Documents`, `~/Desktop`; override with `TMUX_SESSIONIZER_PATHS`).

---

## 📄 License
This repository is open for personal use and learning.
