#!/usr/bin/env bash
# macOS / Linux / WSL / Git Bash one-command installer.
#   bash install.sh               install or update for all sessions
#   bash install.sh --uninstall   remove
# Works with the bash 3.2 that ships with macOS (zsh users: just run it with "bash" as shown).
set -euo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
exec bash "$DIR/install/install-global.sh" "$@"
