#!/bin/sh
# Builds self-contained cross-platform Antigravity plugin release archives
# bundling SHA-256-verified upstream context-dot-dev/blood-browser binaries.
set -eu

UPSTREAM_REPO="context-dot-dev/blood-browser"
UPSTREAM_TAG="${1:-v0.1.14}"
OUT_DIR="${2:-/tmp/blood-browser-release}"
SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
REPO_DIR="$(CDPATH= cd -- "${SCRIPT_DIR}/.." && pwd)"
WORK_DIR="$(mktemp -d "${TMPDIR:-/tmp}/bb-build.XXXXXXXX")"
trap 'rm -rf "$WORK_DIR"' EXIT

mkdir -p "$OUT_DIR"
rm -f "$OUT_DIR"/blood-browser-antigravity-* "$OUT_DIR"/SHA256SUMS

if command -v sha256sum >/dev/null 2>&1; then
  sha256_file() { sha256sum "$1" | awk '{print $1}'; }
else
  sha256_file() { shasum -a 256 "$1" | awk '{print $1}'; }
fi

BASE_URL="https://github.com/${UPSTREAM_REPO}/releases/download/${UPSTREAM_TAG}"
echo "Downloading upstream ${UPSTREAM_REPO} ${UPSTREAM_TAG} assets..."
for asset in \
  SHA256SUMS \
  NOTICES.txt \
  blood-browser-macos-arm64.gz \
  blood-browser-linux-x64.gz \
  blood-browser-linux-arm64.gz \
  blood-browser-windows-x64.exe; do
  curl -fsSL --proto '=https' --proto-redir '=https' --retry 2 --max-time 300 \
    -o "${WORK_DIR}/${asset}" "${BASE_URL}/${asset}"
done

echo "Verifying upstream SHA-256 checksums..."
for asset in \
  blood-browser-macos-arm64.gz \
  blood-browser-linux-x64.gz \
  blood-browser-linux-arm64.gz \
  blood-browser-windows-x64.exe; do
  actual="$(sha256_file "${WORK_DIR}/${asset}")"
  if ! grep -Fx "${actual}  ${asset}" "${WORK_DIR}/SHA256SUMS" >/dev/null; then
    echo "CHECKSUM MISMATCH for ${asset}: got ${actual}" >&2
    exit 1
  fi
  echo "  OK  ${asset}"
done

copy_common() {
  dest="$1"
  mkdir -p "$dest/bin"
  for item in plugin.json mcp_config.json README.md LICENSE assets rules skills; do
    cp -R "${REPO_DIR}/${item}" "${dest}/${item}"
  done
  cp "${WORK_DIR}/NOTICES.txt" "${dest}/NOTICES.txt"
}

build_unix_tar() {
  platform="$1"
  gz_name="$2"
  stage="${WORK_DIR}/stage-${platform}"
  pkg="${stage}/blood-browser"
  copy_common "$pkg"
  gunzip -c "${WORK_DIR}/${gz_name}" > "${pkg}/bin/blood-browser"
  chmod 755 "${pkg}/bin/blood-browser"
  out="${OUT_DIR}/blood-browser-antigravity-${platform}.tar.gz"
  tar -czf "$out" -C "$stage" blood-browser
  echo "Built ${out}"
}

build_unix_tar "macos-arm64" "blood-browser-macos-arm64.gz"
build_unix_tar "linux-x86_64" "blood-browser-linux-x64.gz"
build_unix_tar "linux-arm64" "blood-browser-linux-arm64.gz"

# Windows x86_64 archive with Windows-native mcp_config.json
win_stage="${WORK_DIR}/stage-windows-x86_64"
win_pkg="${win_stage}/blood-browser"
copy_common "$win_pkg"
cp "${WORK_DIR}/blood-browser-windows-x64.exe" "${win_pkg}/bin/blood-browser.exe"
cat > "${win_pkg}/mcp_config.json" <<'JSON'
{
  "mcpServers": {
    "blood-browser": {
      "command": "cmd.exe",
      "args": [
        "/c",
        "\"%USERPROFILE%\\.gemini\\config\\plugins\\blood-browser\\bin\\blood-browser.exe\" mcp"
      ]
    }
  }
}
JSON
win_out="${OUT_DIR}/blood-browser-antigravity-windows-x86_64.zip"
(cd "$win_stage" && zip -qr "$win_out" blood-browser)
echo "Built ${win_out}"

echo "Writing release SHA256SUMS..."
(
  cd "$OUT_DIR"
  for f in \
    blood-browser-antigravity-macos-arm64.tar.gz \
    blood-browser-antigravity-linux-x86_64.tar.gz \
    blood-browser-antigravity-linux-arm64.tar.gz \
    blood-browser-antigravity-windows-x86_64.zip; do
    printf '%s  %s\n' "$(sha256_file "$f")" "$f"
  done > SHA256SUMS
)
cat "${OUT_DIR}/SHA256SUMS"
