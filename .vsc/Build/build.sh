#!/usr/bin/env bash
set -euo pipefail

# ------------------------------------------------------------------------------
# Project Configuration (Edit paths to match your repo structure)
# ------------------------------------------------------------------------------
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"

DOTNET_PROJECT_PATH="$REPO_ROOT"          # Path to .sln, .csproj, or folder
RUST_MANIFEST_PATH="$REPO_ROOT/Cargo.toml" # Path to Cargo.toml
OUTPUT_DIR="$REPO_ROOT/dist"              # Unified output folder for --publish

BUILD_CONFIG="Release"                    # Default: Release (override with --debug)
DO_PUBLISH=false

# ------------------------------------------------------------------------------
# Logging & Usage
# ------------------------------------------------------------------------------
log_info()    { echo -e "\033[1;34m[INFO]\033[0m $1"; }
log_warn()    { echo -e "\033[1;33m[WARN]\033[0m $1"; }
log_success() { echo -e "\033[1;32m[SUCCESS]\033[0m $1"; }
log_error()   { echo -e "\033[1;31m[ERROR]\033[0m $1" >&2; }

show_usage() {
    cat <<EOF
Usage: $(basename "$0") [FLAGS] <COMMAND>

Commands:
  --check       Verify required build tools and project files exist
  --dotnet      Build the .NET / C# projects
  --rust        Build the Rust crates
  --all         Run checks and build both .NET and Rust components
  --clean       Remove build artifacts and dist output

Flags (combine with commands above):
  --debug       Build in Debug configuration (default is Release)
  --publish     Bundle compiled binaries into ./dist
  -h, --help    Show this help message

Examples:
  $(basename "$0") --all
  $(basename "$0") --debug --dotnet
  $(basename "$0") --publish --all
EOF
}

# ------------------------------------------------------------------------------
# Tasks
# ------------------------------------------------------------------------------
check_env() {
    log_info "Checking build environment..."
    local missing=0

    if ! command -v dotnet &> /dev/null; then
        log_error "dotnet SDK not found in PATH."
        missing=1
    else
        log_info "dotnet version: $(dotnet --version)"
    fi

    if ! command -v cargo &> /dev/null; then
        log_error "cargo (Rust) not found in PATH."
        missing=1
    else
        log_info "cargo version: $(cargo --version)"
    fi

    if [ ! -e "$DOTNET_PROJECT_PATH" ]; then
        log_warn "DOTNET_PROJECT_PATH not found at: $DOTNET_PROJECT_PATH"
    fi

    if [ ! -f "$RUST_MANIFEST_PATH" ]; then
        log_warn "RUST_MANIFEST_PATH not found at: $RUST_MANIFEST_PATH"
    fi

    if [ "$missing" -ne 0 ]; then
        log_error "Environment check failed."
        exit 1
    fi

    log_success "Environment check passed."
}

build_dotnet() {
    log_info "Building .NET ($BUILD_CONFIG)..."
    dotnet restore "$DOTNET_PROJECT_PATH"

    if [ "$DO_PUBLISH" = true ]; then
        mkdir -p "$OUTPUT_DIR/dotnet"
        dotnet publish "$DOTNET_PROJECT_PATH" \
            --configuration "$BUILD_CONFIG" \
            --no-restore \
            --output "$OUTPUT_DIR/dotnet"
        log_success ".NET published to $OUTPUT_DIR/dotnet"
    else
        dotnet build "$DOTNET_PROJECT_PATH" \
            --configuration "$BUILD_CONFIG" \
            --no-restore
        log_success ".NET build complete."
    fi
}

build_rust() {
    log_info "Building Rust ($BUILD_CONFIG)..."
    local cargo_flags=(--manifest-path "$RUST_MANIFEST_PATH")

    if [ "$BUILD_CONFIG" = "Release" ]; then
        cargo_flags+=(--release)
    fi

    cargo build "${cargo_flags[@]}"

    if [ "$DO_PUBLISH" = true ]; then
        mkdir -p "$OUTPUT_DIR/rust"
        local target_subdir="debug"
        [ "$BUILD_CONFIG" = "Release" ] && target_subdir="release"
        
        local rust_target_dir="$(dirname "$RUST_MANIFEST_PATH")/target/$target_subdir"
        # Copy executable binaries (adjust extension/pattern if building shared libraries like .so/.dll/.dylib)
        find "$rust_target_dir" -maxdepth 1 -type f -executable -exec cp {} "$OUTPUT_DIR/rust/" \;
        log_success "Rust artifacts copied to $OUTPUT_DIR/rust"
    else
        log_success "Rust build complete."
    fi
}

clean_build() {
    log_info "Cleaning build artifacts..."
    [ -e "$DOTNET_PROJECT_PATH" ] && dotnet clean "$DOTNET_PROJECT_PATH" --configuration "$BUILD_CONFIG" || true
    [ -f "$RUST_MANIFEST_PATH" ] && cargo clean --manifest-path "$RUST_MANIFEST_PATH" || true
    rm -rf "$OUTPUT_DIR"
    log_success "Clean complete."
}

# ------------------------------------------------------------------------------
# Argument Parsing (Two-pass so flags work in any order)
# ------------------------------------------------------------------------------
if [ $# -eq 0 ]; then
    show_usage
    exit 1
fi

COMMANDS=()

while [[ $# -gt 0 ]]; do
    case "$1" in
        --debug)
            BUILD_CONFIG="Debug"
            shift
            ;;
        --publish)
            DO_PUBLISH=true
            shift
            ;;
        --check|--dotnet|--rust|--all|--clean)
            COMMANDS+=("$1")
            shift
            ;;
        -h|--help)
            show_usage
            exit 0
            ;;
        *)
            log_error "Unknown option: $1"
            show_usage
            exit 1
            ;;
    esac
done

if [ ${#COMMANDS[@]} -eq 0 ]; then
    log_error "No build command specified."
    show_usage
    exit 1
fi

for cmd in "${COMMANDS[@]}"; do
    case "$cmd" in
        --check)  check_env ;;
        --dotnet) build_dotnet ;;
        --rust)   build_rust ;;
        --all)
            check_env
            build_dotnet
            build_rust
            ;;
        --clean)  clean_build ;;
    esac
done
