# Check toolchains
bash .vsc/build/build.sh --check

# Build .NET
bash .vsc/build/build.sh --dotnet

# Build Rust
bash .vsc/build/build.sh --rust

# Build both
bash .vsc/build/build.sh --all

# Install .NET on macOS
bash .vsc/installers/macos/install-dotnet.sh
