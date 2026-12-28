# Vsc build tools

Repository-local build entry points. Generated artifacts are written to `.vsc/build/out/` and are excluded from Git.

## Commands

- Toolchain check: `bash ./.vsc/build/build.sh --check`
- Automatic build discovery: `bash ./.vsc/build/build.sh --auto`
- .NET build: `bash ./.vsc/build/build.sh --dotnet`
- Rust build: `bash ./.vsc/build/build.sh --rust`
- Build both .NET and Rust: `bash ./.vsc/build/build.sh --all`
- Node package build: `bash ./.vsc/build/build.sh --node`
- Node install and tests: `bash ./.vsc/build/build.sh --node-test`

PowerShell users can run the Bash script from Git Bash or WSL. Set `VSC_BUILD_OUTPUT_DIR` to change the output location. Set `CONFIGURATION` to change the .NET configuration (default: Release).

The root `Vsc.slnx` and `Vsc.sln` both reference `src/dotnet/Vsc.Build.csproj`. The Rust crate is defined by the root `Cargo.toml` and uses the existing build bridge in `src/build/Lib.rs`. The build entry point prefers `.slnx`, then `.sln`, then `.csproj`.

## macOS .NET SDK

Run `bash .vsc/installers/macos/install-dotnet.sh` to install SDK 11.0.101 into `$HOME/.dotnet`. The installer detects native Apple Silicon even under Rosetta and chooses `arm64`; Intel Macs use `x64`. See `.vsc/installers/macos/README.md` for overrides and details.

Use `--all` to compile both language projects. Use `--auto` when you want a single default target; it prioritizes .NET, then Rust, then Node.js.
