#!/bin/sh
# Explicit, safe installer for the Blood Browser Antigravity plugin.
# Installs the plugin bundle into ~/.gemini/config/plugins/blood-browser and,
# if the blood-browser binary is missing, installs the official SHA-256-verified
# release from context-dot-dev/blood-browser (--update-mode off).
set -eu

PLUGIN_DIR="${HOME}/.gemini/config/plugins/blood-browser"
SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
UPSTREAM_INSTALLER="https://raw.githubusercontent.com/context-dot-dev/blood-browser/main/install.sh"
SKIP_BINARY=0

for arg in "$@"; do
  case "$arg" in
    --skip-binary) SKIP_BINARY=1 ;;
    -h|--help)
      echo "Usage: ./install.sh [--skip-binary]"
      exit 0
      ;;
    *)
      echo "Unknown option: $arg" >&2
      exit 2
      ;;
  esac
done

echo "1/3 Installing plugin bundle to ${PLUGIN_DIR}..."
mkdir -p "${PLUGIN_DIR}"
for item in plugin.json mcp_config.json README.md LICENSE assets rules skills; do
  if [ -e "${SCRIPT_DIR}/${item}" ]; then
    rm -rf "${PLUGIN_DIR:?}/${item}"
    cp -R "${SCRIPT_DIR}/${item}" "${PLUGIN_DIR}/${item}"
  fi
done

BIN=""
if command -v blood-browser >/dev/null 2>&1; then
  BIN="$(command -v blood-browser)"
elif [ -x "${HOME}/.local/bin/blood-browser" ]; then
  BIN="${HOME}/.local/bin/blood-browser"
elif [ -x /usr/local/bin/blood-browser ]; then
  BIN="/usr/local/bin/blood-browser"
fi

if [ -n "${BIN}" ]; then
  echo "2/3 Found existing binary: ${BIN} ($("${BIN}" version))"
elif [ "${SKIP_BINARY}" -eq 1 ]; then
  echo "2/3 Skipped binary install (--skip-binary). Install later from:"
  echo "    ${UPSTREAM_INSTALLER}"
else
  echo "2/3 Installing official SHA-256-verified blood-browser binary (--update-mode off)..."
  curl -fsSL "${UPSTREAM_INSTALLER}" | sh -s -- install --update-mode off
  if [ -x "${HOME}/.local/bin/blood-browser" ]; then
    BIN="${HOME}/.local/bin/blood-browser"
  elif [ -x /usr/local/bin/blood-browser ]; then
    BIN="/usr/local/bin/blood-browser"
  elif command -v blood-browser >/dev/null 2>&1; then
    BIN="$(command -v blood-browser)"
  fi
fi

if [ -n "${BIN}" ]; then
  echo "3/3 Running doctor check..."
  "${BIN}" doctor
else
  echo "3/3 Skipping doctor check (binary not installed)."
fi

echo ""
echo "Done! Restart or reload Antigravity to pick up the Blood Browser plugin."
echo "Note: If you previously added blood-browser to ~/.gemini/config/mcp_config.json,"
echo "remove that duplicate entry so only the plugin owns the MCP server."
