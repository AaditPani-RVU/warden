#!/usr/bin/env bash
# Install the warden skill into your Claude Code skills directory.
#
#   ./install.sh          copy the skill (recommended)
#   ./install.sh --link   symlink instead (edits in this repo apply live)
#   ./install.sh --force  overwrite an existing install without prompting
#
# Honors $CLAUDE_CONFIG_DIR; defaults to ~/.claude.
set -euo pipefail

SKILL_NAME="warden"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC="$SCRIPT_DIR/$SKILL_NAME"
DEST_ROOT="${CLAUDE_CONFIG_DIR:-$HOME/.claude}/skills"
DEST="$DEST_ROOT/$SKILL_NAME"

LINK=false
FORCE=false
for arg in "$@"; do
  case "$arg" in
    --link)  LINK=true ;;
    --force) FORCE=true ;;
    *) echo "unknown option: $arg"; exit 64 ;;
  esac
done

[ -d "$SRC" ] || { echo "✗ can't find skill source at $SRC"; exit 1; }
mkdir -p "$DEST_ROOT"

if [ -e "$DEST" ] || [ -L "$DEST" ]; then
  if [ "$FORCE" = false ]; then
    printf "A skill already exists at %s. Overwrite? [y/N] " "$DEST"
    read -r reply
    case "$reply" in [yY]*) ;; *) echo "Aborted."; exit 0 ;; esac
  fi
  BACKUP="$DEST.backup.$(date +%Y%m%d%H%M%S)"
  mv "$DEST" "$BACKUP"
  echo "• Backed up existing skill -> $BACKUP"
fi

if [ "$LINK" = true ]; then
  ln -s "$SRC" "$DEST"
  echo "✓ Linked $SRC -> $DEST"
else
  cp -R "$SRC" "$DEST"
  echo "✓ Installed skill to $DEST"
fi

echo
echo "Done. Restart Claude Code, then run:  /$SKILL_NAME"
