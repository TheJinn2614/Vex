#!/usr/bin/env bash
# vex installer. Works two ways:
#   1) piped from the web:   curl -fsSL .../install.sh | bash
#   2) from a local clone:   ./install.sh   (copies the files next to it)
set -euo pipefail

USER_GH="TheJinn2614"                       # your GitHub username
BRANCH="main"
RAW="https://raw.githubusercontent.com/${USER_GH}/vex/${BRANCH}"
DEST="${HOME}/.local/vex"              # permanent home for the tool
BIN="${HOME}/.local/bin"              # where the 'vex' command is symlinked

say() { printf '\033[36m[vex]\033[0m %s\n' "$*"; }

mkdir -p "$DEST" "$BIN"

# Detect whether we're running from a clone (vex sits next to this script).
SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" >/dev/null 2>&1 && pwd || true)"
if [ -n "$SRC_DIR" ] && [ -f "$SRC_DIR/vex" ]; then
  say "installing from local clone: $SRC_DIR"
  cp "$SRC_DIR/vex" "$DEST/vex"
  cp "$SRC_DIR/config.default" "$DEST/config.default"
else
  say "downloading vex from $RAW"
  curl -fsSL "$RAW/vex"            -o "$DEST/vex"
  curl -fsSL "$RAW/config.default" -o "$DEST/config.default"
fi

chmod +x "$DEST/vex"
ln -sf "$DEST/vex" "$BIN/vex"
say "installed to $DEST, linked $BIN/vex"

# Make sure ~/.local/bin is on PATH; advise rather than editing silently.
case ":$PATH:" in
  *":$BIN:"*) : ;;
  *)
    say "NOTE: $BIN is not on your PATH."
    say "      add this to your ~/.bashrc, then open a new terminal:"
    printf '        export PATH="$HOME/.local/bin:$PATH"\n'
    ;;
esac

# Shell completion: pre-generate the scripts (no python cost at shell startup)
# and source them from the user's rc. Idempotent - safe to re-run on update.
"$DEST/vex" completion bash > "$DEST/completion.bash" 2>/dev/null || true
"$DEST/vex" completion zsh  > "$DEST/completion.zsh"  2>/dev/null || true

enable_completion() {
  local shell="$1" rc="$2"
  if grep -q "vex shell completion" "$rc" 2>/dev/null; then
    return 0
  fi
  {
    printf '\n# vex shell completion\n'
    printf '[ -f "$HOME/.local/vex/completion.%s" ] && source "$HOME/.local/vex/completion.%s"\n' \
      "$shell" "$shell"
  } >> "$rc"
  say "enabled $shell completion in $rc"
}

touch "$HOME/.bashrc"
enable_completion bash "$HOME/.bashrc"
case "${SHELL:-}" in *zsh) is_zsh=1 ;; *) is_zsh=0 ;; esac
if [ -f "$HOME/.zshrc" ] || [ "$is_zsh" = 1 ]; then
  touch "$HOME/.zshrc"
  enable_completion zsh "$HOME/.zshrc"
fi

say "done. Try:  vex --help   (completion kicks in in a new shell)"
