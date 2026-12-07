#!/bin/bash
# Instala o comando zapdesk em ~/.local/bin e garante o PATH (zsh). Depois roda o setup do app.
set -eu
SRC="$(cd "$(dirname "$0")" && pwd)/zapdesk"
DEST="$HOME/.local/bin"
mkdir -p "$DEST"
cp "$SRC" "$DEST/zapdesk"
chmod +x "$DEST/zapdesk"
case ":$PATH:" in
  *":$DEST:"*) ;;
  *) grep -qs 'HOME/.local/bin' "$HOME/.zshrc" || echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$HOME/.zshrc"
     echo "PATH atualizado no ~/.zshrc (vale em terminais novos)." ;;
esac
echo "comando instalado: $DEST/zapdesk"
"$DEST/zapdesk" setup
