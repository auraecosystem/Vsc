#!/usr/bin/env bash
set -euo pipefail

# Resolve repository root relative to this script's location (.vsc/build/build.sh)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"

# ------------------------------------------------------------------------------
# Helper Functions
# ------------------------------------------------------------------------------
log_info() {
    echo -e "\033[1;34m[INFO]\033[0m $1"
}

log_success() {
    echo -e "\033[1;32m[SUCCESS]\033[0m $1"
}

log_error() {
    echo -e "\033[1;31m[ERROR]\033[0m $1" >&2
}

show_usage() {
    cat <<EOF
Usage: $(basename "$0") [OPTION]

Options:
  --check     Verify required build tools and dependencies are installed
  --dotnet    Build the .NET / C# projects
  --rust      Build the Rust crates
  --all       Run environment checks and build all components
  --help      Show this help message
EOF
}

# ------------------------------------------------------------------------------
# Build Steps
# ------------------------------------------------------------------------------
check_env() {
    log_info "Checking build environment..."
    local missing=0

    if ! command -v dotnet &> /dev/null; then
        log_error "dotnet SDK is not installed or not in PATH."
        missing=1
    else
        log_info "Found dotnet: $(dotnet --version)"
    fi

    if ! command -v cargo &> /dev/null; then
        log_error "Rust/Cargo is not installed or not in PATH."
        missing=1
    else
        log_info "Found cargo: $(cargo --version)"
    fi

    if [ "$missing" -ne 0 ]; then
        log_error "Environment check failed. Please install missing toolchains."
        exit 1
    fi

    log_success "Environment check passed."
}

build_dotnet() {
    log_info "Building .NET projects..."
    cd "$REPO_ROOT"
    
    # TODO: Update path to your specific .sln or .csproj if not at the root
    dotnet restore
    dotnet build --configuration Release --no-restore
    
    log_success ".NET build complete."
}

build_rust() {
    log_info "Building Rust projects..."
    cd "$REPO_ROOT"
    
    # TODO: Update --manifest-path if Cargo.toml is inside a subfolder (e.g., rust/Cargo.toml)
    cargo build --release
    
    log_success "Rust build complete."
}

# ------------------------------------------------------------------------------
# Argument Parsing
# ------------------------------------------------------------------------------
if [ $# -eq 0 ]; then
    show_usage
    exit 1
fi

while [[ $# -gt 0 ]]; do
    case "$1" in
        --check)
            check_env
            shift
            ;;
        --dotnet)
            build_dotnet
            shift
            ;;
        --rust)
            build_rust
            shift
            ;;
        --all)
            check_env
            build_dotnet
            build_rust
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
