#!/usr/bin/env bash
# install.sh [PREFIX]  - copy hf-tools into PREFIX/bin (default ~/.local/bin)
set -euo pipefail
PREFIX="${1:-$HOME/.local}"
SRC="$(cd "$(dirname "$0")" && pwd)/bin"

mkdir -p "$PREFIX/bin"
for f in "$SRC"/hf-*; do
  install -m 0755 "$f" "$PREFIX/bin/$(basename "$f")"
done
echo "installed:"; ls -1 "$PREFIX/bin"/hf-*

if command -v tmux >/dev/null; then echo "tmux: $(tmux -V)"; else echo "WARNING: tmux not found - hf-tool --resume needs it"; fi

CONF_DIR="$HOME/.config/hf-tools"
if [ ! -f "$CONF_DIR/hf-tools.conf" ]; then
  mkdir -p "$CONF_DIR"
  cp "$SRC/../hf-tools.conf.example" "$CONF_DIR/hf-tools.conf"
  echo "wrote starter config: $CONF_DIR/hf-tools.conf (edit HF_TOOLS_CLIENT + HF_TOOLS_HUB)"
else
  echo "config exists: $CONF_DIR/hf-tools.conf"
fi

ver=$(${HF_TOOLS_PYTHON:-$(command -v python3)} - <<'PY' 2>/dev/null || echo "?"
try:
    import huggingface_hub
    print(huggingface_hub.__version__)
except ImportError:
    print("not-installed")
PY
)
echo "note: default python sees huggingface_hub $ver - point HF_TOOLS_CLIENT at a venv with a 1.17-series pin"
