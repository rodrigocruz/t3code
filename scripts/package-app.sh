#!/usr/bin/env bash
# Package this fork as a desktop app for the current machine into release/.
#   macOS -> .dmg, Linux -> .AppImage, Windows (Git Bash) -> .exe installer
# Usage: scripts/package-app.sh [arm64|x64|universal]   (default: this machine's arch)
set -euo pipefail

cd "$(git rev-parse --show-toplevel)"
. "$HOME/.config/vite-plus/env" 2>/dev/null || true

case "$(uname -s)" in
  Darwin) platform=mac target=dmg ;;
  Linux) platform=linux target=AppImage ;;
  MINGW* | MSYS* | CYGWIN*) platform=win target=nsis ;;
  *) echo "error: unsupported OS $(uname -s)" >&2; exit 1 ;;
esac

case "$(uname -m)" in
  arm64 | aarch64) host_arch=arm64 ;;
  *) host_arch=x64 ;;
esac
arch="${1:-$host_arch}"

if [ -n "$(git status --porcelain --untracked-files=no)" ]; then
  echo "warning: uncommitted changes will be included in this build" >&2
fi

echo "==> Installing dependencies"
vp i

echo "==> Packaging $platform/$target ($arch) from $(git branch --show-current)@$(git rev-parse --short HEAD)"
node scripts/build-desktop-artifact.ts --platform "$platform" --target "$target" --arch "$arch"

echo "==> Done. Newest files in release/:"
ls -t release | grep -v -e blockmap -e '\.yml$' | head -2 | sed 's|^|  release/|'
