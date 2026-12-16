#!/usr/bin/env zsh

set -euo pipefail
cd "$(dirname "$0")/.."
DOTFILES_ROOT="$(pwd)"
CODEX_DIR="${CODEX_HOME:-$HOME/.codex}"

echo "Installing codex config..."
mkdir -p "$CODEX_DIR"
ln -s "$DOTFILES_ROOT/codex/AGENTS.md" "$CODEX_DIR/"
echo "Done!"
