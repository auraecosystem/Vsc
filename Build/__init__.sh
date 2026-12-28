# Check installed toolchains
bash ./.vsc/build/build.sh --check

# Automatically detect and build a project
bash ./.vsc/build/build.sh --auto

# Build a .NET project
bash ./.vsc/build/build.sh --dotnet

# Build a Rust project
bash ./.vsc/build/build.sh --rust

# Run Node.js tests
bash ./.vsc/build/build.sh --node-test
