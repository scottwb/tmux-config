#!/usr/bin/env bash
set -euo pipefail

# ============================================================
# tmux-config installer
#
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/scottwb/tmux-config/main/install.sh | bash
#
# Or clone the repo and run:
#   ./install.sh
# ============================================================

REPO_RAW_URL="https://raw.githubusercontent.com/scottwb/tmux-config/main"
DOTFILES=(".tmux.conf" ".tmux.cheatsheet.txt" ".tmux.README.md" ".tmux.shell")
BACKUP_SUFFIX=".bak.$(date +%Y%m%d%H%M%S)"
TPM_REPO="https://github.com/tmux-plugins/tpm"
TPM_DIR="$HOME/.tmux/plugins/tpm"

# --- Output helpers ---
info()    { printf "  \033[0;34mℹ\033[0m  %s\n" "$1"; }
success() { printf "  \033[0;32m✓\033[0m  %s\n" "$1"; }
warn()    { printf "  \033[0;33m⚠\033[0m  %s\n" "$1"; }
err()     { printf "  \033[0;31m✗\033[0m  %s\n" "$1"; }

# --- Detect download command ---
if command -v curl &>/dev/null; then
  fetch() { curl -fsSL "$1" -o "$2"; }
elif command -v wget &>/dev/null; then
  fetch() { wget -qO "$2" "$1"; }
else
  err "Neither curl nor wget found. Please install one and re-run."
  exit 1
fi

echo ""
echo "  tmux-config installer"
echo "  ====================="
echo ""

# --- Check for Homebrew, tmux, and git ---
HAS_BREW=false
if command -v brew &>/dev/null; then
  HAS_BREW=true
  success "Homebrew found"
else
  info "Homebrew not found — it's the easiest way to install dependencies on macOS"
  info "  https://brew.sh"
fi

HAS_TMUX=false
if command -v tmux &>/dev/null; then
  HAS_TMUX=true
  success "tmux found ($(tmux -V))"
else
  if [ "$HAS_BREW" = true ]; then
    info "Installing tmux via Homebrew..."
    if brew install tmux >/dev/null 2>&1; then
      HAS_TMUX=true
      success "Installed tmux ($(tmux -V))"
    else
      err "Failed to install tmux via Homebrew"
    fi
  else
    warn "tmux not found — install it with Homebrew: brew install tmux"
  fi
fi

HAS_GIT=false
if command -v git &>/dev/null; then
  HAS_GIT=true
  success "git found"
else
  if [ "$HAS_BREW" = true ]; then
    info "Installing git via Homebrew..."
    if brew install git >/dev/null 2>&1; then
      HAS_GIT=true
      success "Installed git"
    else
      err "Failed to install git via Homebrew"
    fi
  else
    warn "git not found — install it with Homebrew: brew install git"
  fi
fi

echo ""

# --- Determine if we're running from a local clone ---
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" && pwd)"
LOCAL_INSTALL=false
if [ -f "$SCRIPT_DIR/.tmux.conf" ]; then
  LOCAL_INSTALL=true
  info "Installing from local clone: $SCRIPT_DIR"
else
  info "Downloading files from GitHub..."
fi

# --- Install dotfiles ---
for file in "${DOTFILES[@]}"; do
  target="$HOME/$file"

  # Back up existing file
  if [ -f "$target" ]; then
    backup="${target}${BACKUP_SUFFIX}"
    mv "$target" "$backup"
    warn "Backed up ~/$file → ~/${file}${BACKUP_SUFFIX}"
  fi

  # Copy or download
  if [ "$LOCAL_INSTALL" = true ]; then
    cp "$SCRIPT_DIR/$file" "$target"
  else
    if ! fetch "$REPO_RAW_URL/$file" "$target"; then
      err "Failed to download $file"
      exit 1
    fi
  fi
  success "Installed ~/$file"
done

# --- Install TPM ---
echo ""
if [ "$HAS_GIT" = true ]; then
  if [ -d "$TPM_DIR" ]; then
    info "TPM already installed at ~/.tmux/plugins/tpm"
  else
    info "Installing TPM (Tmux Plugin Manager)..."
    if git clone "$TPM_REPO" "$TPM_DIR" >/dev/null 2>&1; then
      success "Installed TPM at ~/.tmux/plugins/tpm"
    else
      err "Failed to clone TPM"
      info "You can install it manually: git clone $TPM_REPO $TPM_DIR"
    fi
  fi

  # Install plugins if tmux is available
  if [ "$HAS_TMUX" = true ] && [ -x "$TPM_DIR/bin/install_plugins" ]; then
    info "Installing tmux plugins..."
    if "$TPM_DIR/bin/install_plugins" >/dev/null 2>&1; then
      success "Plugins installed"
    else
      info "Start tmux and press C-x I to install plugins"
    fi
  else
    info "Start tmux and press C-x I to install plugins"
  fi
else
  warn "git not found — skipping TPM installation"
  info "Plugins require git. Install git, then run:"
  info "  git clone $TPM_REPO $TPM_DIR"
  info "  Then start tmux and press C-x I"
fi

# --- Shell integration ---
echo ""
SHELL_NAME="$(basename "${SHELL:-}")"
RC_FILE=""

case "$SHELL_NAME" in
  zsh)  RC_FILE="$HOME/.zshrc" ;;
  bash) RC_FILE="$HOME/.bashrc" ;;
esac

SOURCE_LINE='source "$HOME/.tmux.shell"'

if [ -n "$RC_FILE" ]; then
  RC_NAME="$(basename "$RC_FILE")"
  if [ -f "$RC_FILE" ] && grep -qF ".tmux.shell" "$RC_FILE"; then
    info "Shell setup already sourced in ~/$RC_NAME"
  else
    printf '\n# tmux aliases and shell setup\n%s\n' "$SOURCE_LINE" >> "$RC_FILE"
    success "Added source line to ~/$RC_NAME"
  fi
else
  warn "Unrecognized shell ($SHELL_NAME) — add this to your shell rc file:"
  echo "      $SOURCE_LINE"
fi

# --- Done ---
echo ""
success "Done!"
if [ -n "$RC_FILE" ]; then
  info "Start a new shell or run: source $RC_FILE"
fi
info "Press C-x h inside tmux for a keybinding cheatsheet"
echo ""
