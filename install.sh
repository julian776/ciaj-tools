#!/usr/bin/env bash
# One-command bootstrap for ciaj-tools.
#   curl -fsSL https://raw.githubusercontent.com/julian776/ciaj-tools/main/install.sh | bash -s -- --local
# Or from a clone: ./install.sh --local
set -euo pipefail

REPO="${CIAJ_TOOLS_REPO:-julian776/ciaj-tools}"
REF="${CIAJ_TOOLS_REF:-main}"
RAW_BASE="${CIAJ_TOOLS_RAW_BASE:-https://raw.githubusercontent.com/$REPO/$REF}"
SHARE="${XDG_DATA_HOME:-$HOME/.local/share}/ciaj-tools"
BIN="${HOME}/.local/bin"

local_src="${CIAJ_TOOLS_LOCAL_DIR:-}"
if [ -z "$local_src" ]; then
  here="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" 2>/dev/null && pwd || true)"
  if [ -n "$here" ] && [ -f "$here/ciaj-tools" ] && [ -f "$here/skills/ciaj/SKILL.md" ]; then
    local_src="$here"
  fi
fi

mkdir -p "$SHARE/skills/ciaj" "$BIN"
if [ -n "$local_src" ]; then
  install -m 0755 "$local_src/ciaj-tools" "$SHARE/ciaj-tools"
  install -m 0644 "$local_src/skills/ciaj/SKILL.md" "$SHARE/skills/ciaj/SKILL.md"
else
  command -v curl >/dev/null 2>&1 || { echo "install.sh: curl is required" >&2; exit 1; }
  curl -fsSL "$RAW_BASE/ciaj-tools" -o "$SHARE/ciaj-tools"
  chmod 0755 "$SHARE/ciaj-tools"
  curl -fsSL "$RAW_BASE/skills/ciaj/SKILL.md" -o "$SHARE/skills/ciaj/SKILL.md"
  chmod 0644 "$SHARE/skills/ciaj/SKILL.md"
fi
ln -sf "$SHARE/ciaj-tools" "$BIN/ciaj-tools"
export CIAJ_TOOLS_SKILL_FILE="$SHARE/skills/ciaj/SKILL.md"
case "${1:-}" in
  ""|-h|--help|help|install|rotate|doctor|uninstall|login) ;;
  *) set -- install "$@" ;;
esac
"$SHARE/ciaj-tools" "$@"
case ":$PATH:" in *":$BIN:"*) ;; *) echo "Add $BIN to PATH to run ciaj-tools later." >&2 ;; esac
