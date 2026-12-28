#!/usr/bin/env bash
set -Eeuo pipefail

SDK_VERSION="${DOTNET_SDK_VERSION:-11.0.101}"
INSTALL_DIR="${DOTNET_INSTALL_DIR:-$HOME/.dotnet}"
REQUESTED_ARCH="${DOTNET_ARCH:-}"

die() {
  printf 'dotnet installer: error: %s\n' "$*" >&2
  exit 2
}

[[ "$(uname -s)" == "Darwin" ]] || die "this installer supports macOS hosts only"
command -v curl >/dev/null 2>&1 || die "curl is required"

detect_architecture() {
  if [[ -n "$REQUESTED_ARCH" ]]; then
    case "$REQUESTED_ARCH" in
      arm64|x64) printf '%s\n' "$REQUESTED_ARCH" ;;
      *) die "DOTNET_ARCH must be arm64 or x64" ;;
    esac
    return
  fi

  # A shell launched through Rosetta can report x86_64 on Apple Silicon.
  # Prefer the host capability flag when the kernel exposes it.
  if [[ "$(sysctl -in hw.optional.arm64 2>/dev/null || true)" == "1" ]]; then
    printf 'arm64\n'
    return
  fi

  case "$(uname -m)" in
    arm64|aarch64) printf 'arm64\n' ;;
    x86_64|amd64) printf 'x64\n' ;;
    *) die "unsupported macOS architecture: $(uname -m)" ;;
  esac
}

ARCH="$(detect_architecture)"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

INSTALLER="$TMP_DIR/dotnet-install.sh"
printf 'Installing .NET SDK %s for macOS %s into %s\n' "$SDK_VERSION" "$ARCH" "$INSTALL_DIR"

curl --fail --location --silent --show-error \
  https://dot.net/v1/dotnet-install.sh \
  --output "$INSTALLER"

bash "$INSTALLER" \
  --version "$SDK_VERSION" \
  --architecture "$ARCH" \
  --install-dir "$INSTALL_DIR" \
  --no-path

DOTNET="$INSTALL_DIR/dotnet"
[[ -x "$DOTNET" ]] || die "installation completed without an executable dotnet host"
INSTALLED_VERSION="$("$DOTNET" --version)"
[[ "$INSTALLED_VERSION" == "$SDK_VERSION" ]] || die "expected SDK $SDK_VERSION, found $INSTALLED_VERSION"

printf '\nInstalled SDK: %s\nArchitecture: %s\n' "$INSTALLED_VERSION" "$ARCH"
"$DOTNET" --info
printf '\nAdd this to your shell profile if needed:\n  export DOTNET_ROOT=%q\n  export PATH=%q:"$PATH"\n' "$INSTALL_DIR" "$INSTALL_DIR"
