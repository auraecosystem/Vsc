# macOS .NET SDK installer

Use `install-dotnet.sh` to install the pinned .NET SDK without relying on a hand-authored Apple Distribution package.

- Apple Silicon: selects the native `arm64` SDK, including when the shell is running under Rosetta and `uname -m` reports `x86_64`.
- Intel Macs: selects the `x64` SDK.
- Override detection explicitly with `DOTNET_ARCH=arm64` or `DOTNET_ARCH=x64`.
- Override the version with `DOTNET_SDK_VERSION` (default: `11.0.101`).
- Override the destination with `DOTNET_INSTALL_DIR` (default: `$HOME/.dotnet`).

Run:

```bash
bash .vsc/installers/macos/install-dotnet.sh
```

The script downloads Microsoft's official `dotnet-install.sh` at execution time and verifies the installed SDK version. It does not install or modify a system-wide SDK.

## Distribution XML reference

The former root-level `slnx` file was not a Visual Studio solution; it was an x64 .NET SDK Installer Distribution XML. It is retained under `archive/` for reference only. It is not used by this installer because its x64 package payload and host-architecture declaration are not a native ARM64 installation path.
