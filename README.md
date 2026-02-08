# tmux-config

An opinionated tmux setup with Emacs-style keybindings, session persistence, and a built-in cheatsheet.

## What You Get

- **`C-x` prefix** instead of the default `C-b` (Emacs-style)
- **Emacs-style pane/window management** (`C-x 2` split, `C-x 0` close, `C-x b` switch, etc.)
- **Session persistence** — sessions auto-save every 15 minutes and auto-restore on tmux start
- **Built-in cheatsheet** — press `C-x h` inside tmux for a quick-reference popup
- **Shell aliases** — `tmn`, `tma`, `tmls`, `tmh` for common operations
- **100k line scrollback**, mouse support, terminal titles

## Quick Install

No git required — just curl:

```bash
curl -fsSL https://raw.githubusercontent.com/scottwb/tmux-config/main/install.sh | bash
```

The installer will:
1. Install Homebrew dependencies (tmux, git) if Homebrew is available
2. Back up any existing `.tmux.*` files in your home directory
3. Install the config files to `~`
4. Install [TPM](https://github.com/tmux-plugins/tpm) and plugins
5. Add a `source` line to your `.zshrc` or `.bashrc` for shell aliases

## Manual Install

```bash
git clone https://github.com/scottwb/tmux-config.git
cd tmux-config
./install.sh
```

Or copy the files yourself:

```bash
cp .tmux.conf .tmux.cheatsheet.txt .tmux.README.md .tmux.shell ~/

# Install TPM and plugins
git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
tmux new -s test    # start tmux
                    # press C-x I to install plugins

# Add to your shell config (~/.zshrc or ~/.bashrc)
echo 'source "$HOME/.tmux.shell"' >> ~/.zshrc
```

## Quick Reference

All keybindings use the `C-x` prefix (hold Ctrl, press x, release, then press the key).

### Custom Bindings (Emacs-style)

| Key | Action |
|-----|--------|
| `C-x 0` | Kill current pane |
| `C-x 1` | Kill all other panes |
| `C-x 2` | Split below |
| `C-x 3` | Split right |
| `C-x b` | Choose window/session |
| `C-x k` | Kill window |
| `C-x h` | Show cheatsheet popup |
| `C-x r` | Reload config |

### Session Persistence (Plugins)

| Key | Action |
|-----|--------|
| `C-x C-s` | Save sessions (also auto-saves every 15 min) |
| `C-x C-r` | Restore sessions (also auto-restores on start) |
| `C-x I` | Install plugins |
| `C-x U` | Update plugins |

### Shell Aliases

| Alias | Usage |
|-------|-------|
| `tmn <name>` | Create a new session |
| `tma <name>` | Attach to a session |
| `tmls` | List sessions |
| `tmh` | Show cheatsheet (outside tmux) |

For the full reference, see [.tmux.README.md](.tmux.README.md) or press `C-x h` inside tmux.

## What's in the Box

| File | Installed to | Purpose |
|------|-------------|---------|
| `.tmux.conf` | `~/.tmux.conf` | Main tmux configuration |
| `.tmux.cheatsheet.txt` | `~/.tmux.cheatsheet.txt` | Popup cheatsheet (`C-x h`) |
| `.tmux.shell` | `~/.tmux.shell` | Shell aliases and keybindings (sourced by your rc file) |
| `.tmux.README.md` | `~/.tmux.README.md` | Full reference documentation |
| `install.sh` | — | Installer script |

## Uninstall

Remove the config files and the source line from your shell rc:

```bash
rm ~/.tmux.conf ~/.tmux.cheatsheet.txt ~/.tmux.README.md ~/.tmux.shell
rm -rf ~/.tmux/plugins/tpm
# Edit ~/.zshrc or ~/.bashrc and remove the "source .tmux.shell" line
```

If the installer created backups, they'll be named like `~/.tmux.conf.bak.20260208103000` — rename them back to restore your previous config.
