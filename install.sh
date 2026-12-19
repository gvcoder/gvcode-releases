#!/bin/sh
set -eu

REPO="gvcoder/gvcode-releases"
INSTALL_DIR="${GVCODE_INSTALL_DIR:-$HOME/.local/bin}"

OS="$(uname -s | tr '[:upper:]' '[:lower:]')"
case "$OS" in
  linux|darwin) ;;
  *)
    echo "Unsupported OS: $OS (download binaries manually from https://github.com/$REPO/releases)" >&2
    exit 1
    ;;
esac

ARCH="$(uname -m)"
case "$ARCH" in
  x86_64|amd64) ARCH="amd64" ;;
  arm64|aarch64) ARCH="arm64" ;;
  *)
    echo "Unsupported architecture: $ARCH" >&2
    exit 1
    ;;
esac

VERSION="${GVCODE_VERSION:-}"
if [ -z "$VERSION" ]; then
  VERSION="$(curl -fsSL "https://api.github.com/repos/$REPO/releases/latest" \
    | sed -n 's/.*"tag_name"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -n 1)"
fi

if [ -z "$VERSION" ]; then
  echo "Failed to determine latest release tag for $REPO." >&2
  echo "If no release tag has been published yet, install with Go:" >&2
  echo "  go install github.com/$REPO/cmd/gvcode@latest" >&2
  exit 1
fi

ARCHIVE="gvcode_${OS}_${ARCH}.tar.gz"
BASE_URL="https://github.com/$REPO/releases/download/$VERSION"

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

echo "Downloading gvcode $VERSION ($OS/$ARCH)..."
curl -fsSL "$BASE_URL/$ARCHIVE" -o "$TMP_DIR/$ARCHIVE"
curl -fsSL "$BASE_URL/checksums.txt" -o "$TMP_DIR/checksums.txt"

echo "Verifying SHA-256 checksum..."
EXPECTED="$(grep "  $ARCHIVE\$" "$TMP_DIR/checksums.txt" | awk '{print $1}')"
if [ -z "$EXPECTED" ]; then
  echo "Checksum entry for $ARCHIVE not found in checksums.txt" >&2
  exit 1
fi

if command -v sha256sum >/dev/null 2>&1; then
  ACTUAL="$(sha256sum "$TMP_DIR/$ARCHIVE" | awk '{print $1}')"
elif command -v shasum >/dev/null 2>&1; then
  ACTUAL="$(shasum -a 256 "$TMP_DIR/$ARCHIVE" | awk '{print $1}')"
else
  echo "Warning: neither sha256sum nor shasum found; skipping checksum verification." >&2
  ACTUAL="$EXPECTED"
fi

if [ "$EXPECTED" != "$ACTUAL" ]; then
  echo "Checksum mismatch! Expected $EXPECTED, got $ACTUAL" >&2
  exit 1
fi

mkdir -p "$INSTALL_DIR"
tar -C "$TMP_DIR" -xzf "$TMP_DIR/$ARCHIVE"
install -m 755 "$TMP_DIR/gvcode" "$INSTALL_DIR/gvcode"
if [ -f "$TMP_DIR/gvcode-eval" ]; then
  install -m 755 "$TMP_DIR/gvcode-eval" "$INSTALL_DIR/gvcode-eval"
fi

echo "Installed gvcode $VERSION to $INSTALL_DIR/gvcode"
case ":$PATH:" in
  *":$INSTALL_DIR:"*) ;;
  *)
    echo "Note: $INSTALL_DIR is not in your PATH. Add this to your shell profile:"
    echo "  export PATH=\"\$HOME/.local/bin:\$PATH\""
    ;;
esac
