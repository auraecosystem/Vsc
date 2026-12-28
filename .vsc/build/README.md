# Vsc build tools

Repository-local build entry points. Generated artifacts are written to `.vsc/build/out/` and are excluded from Git.

## Commands

- Bash toolchain check: `bash ./.vsc/build/build.sh --check`
- Automatic build discovery: `bash ./.vsc/build/build.sh --auto`
- .NET build: `bash ./.vsc/build/build.sh --dotnet`
- Rust build: `bash ./.vsc/build/build.sh --rust`
- Node package build: `bash ./.vsc/build/build.sh --node`
- Node install and tests: `bash ./.vsc/build/build.sh --node-test`

PowerShell users can run the Bash script from Git Bash or WSL. Set `VSC_BUILD_OUTPUT_DIR` to change the output location. Set `CONFIGURATION` to change the .NET configuration (default: Release).

Automatic mode looks for a .NET solution/project (`.slnx`, `.sln`, `.csproj`), then a Rust crate (`Cargo.toml`), then a root Node package with a `build` script. It fails clearly when no build target exists rather than reporting a smoke test as an application compilation.

## Current repository state

The current branch contains a Node tooling package, but no discovered .NET solution/project or Rust `Cargo.toml`. Consequently, the automatic application build cannot compile the repository until its actual project manifest and source layout are restored or supplied. Use `--check` or `--node-test` for toolchain and Node tooling validation.
