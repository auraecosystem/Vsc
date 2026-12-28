#!/usr/bin/env bash
set -Eeuo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/../.." && pwd)"
OUTPUT_DIR="$ROOT_DIR/.vsc/build/out"
OUTPUT_OVERRIDE="$(printenv VSC_BUILD_OUTPUT_DIR || true)"
if [[ -n "$OUTPUT_OVERRIDE" ]]; then OUTPUT_DIR="$OUTPUT_OVERRIDE"; fi
MODE="--auto"
if [[ $# -gt 0 ]]; then MODE="$1"; fi
mkdir -p "$OUTPUT_DIR"

die() { printf 'build: error: %s\n' "$*" >&2; exit 2; }
find_first() {
  find "$ROOT_DIR" -type d \( -name .git -o -name node_modules -o -name out -o -name bin -o -name obj \) -prune -o \
    -type f -name "$1" -print -quit
}

check_tools() {
  command -v git >/dev/null 2>&1 || die "git is required"
  printf 'Repository: %s\nBuild output: %s\n' "$ROOT_DIR" "$OUTPUT_DIR"
  git --version
  for tool in dotnet node npm cargo rustc; do
    if command -v "$tool" >/dev/null 2>&1; then
      printf '%s: ' "$tool"
      case "$tool" in
        dotnet) dotnet --version ;;
        node) node --version ;;
        npm) npm --version ;;
        cargo) cargo --version ;;
        rustc) rustc --version ;;
      esac
    else
      printf '%s: not installed\n' "$tool"
    fi
  done
}

build_dotnet() {
  command -v dotnet >/dev/null 2>&1 || die ".NET SDK is required"
  local target
  target="$(find_first '*.slnx')"
  [[ -n "$target" ]] || target="$(find_first '*.sln')"
  [[ -n "$target" ]] || target="$(find_first '*.csproj')"
  [[ -n "$target" ]] || die "no .slnx, .sln, or .csproj manifest found"
  local configuration
  configuration="$(printenv CONFIGURATION || true)"
  [[ -n "$configuration" ]] || configuration="Release"
  dotnet build "$target" --configuration "$configuration" --output "$OUTPUT_DIR/dotnet"
}

build_rust() {
  command -v cargo >/dev/null 2>&1 || die "Rust/Cargo is required"
  local target
  target="$(find_first 'Cargo.toml')"
  [[ -n "$target" ]] || die "no Cargo.toml manifest found"
  cargo build --manifest-path "$target" --release --target-dir "$OUTPUT_DIR/rust"
}

build_node() {
  command -v npm >/dev/null 2>&1 || die "Node.js/npm is required"
  [[ -f "$ROOT_DIR/package.json" ]] || die "root package.json not found"
  node -e 'const p=require(process.argv[1]); if (!p.scripts?.build) process.exit(2)' "$ROOT_DIR/package.json" \
    || die "package.json does not define a build script"
  if [[ -f "$ROOT_DIR/package-lock.json" ]]; then npm --prefix "$ROOT_DIR" ci; else npm --prefix "$ROOT_DIR" install; fi
  npm --prefix "$ROOT_DIR" run build
}

run_node_tests() {
  command -v npm >/dev/null 2>&1 || die "Node.js/npm is required"
  [[ -f "$ROOT_DIR/package.json" ]] || die "root package.json not found"
  if [[ -f "$ROOT_DIR/package-lock.json" ]]; then npm --prefix "$ROOT_DIR" ci; else npm --prefix "$ROOT_DIR" install; fi
  npm --prefix "$ROOT_DIR" test
}

case "$MODE" in
  --check) check_tools ;;
  --dotnet) build_dotnet ;;
  --rust) build_rust ;;
  --node) build_node ;;
  --node-test) run_node_tests ;;
  --auto)
    if [[ -n "$(find_first '*.slnx')" || -n "$(find_first '*.sln')" || -n "$(find_first '*.csproj')" ]]; then
      build_dotnet
    elif [[ -n "$(find_first 'Cargo.toml')" ]]; then
      build_rust
    else
      build_node
    fi
    ;;
  *) die "usage: $0 [--auto|--check|--dotnet|--rust|--node|--node-test]" ;;
esac

