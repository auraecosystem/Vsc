# Vsc.Build

A .NET 11 command-line entry point for the repository's existing build runner.

## Requirements

- .NET 11 SDK
- Bash
- The repository-level `.vsc/build/build.sh` script

## Build

```bash
dotnet build Build/Vsc.Build/Vsc.sln --configuration Release
```

## Run

```bash
dotnet run --project Build/Vsc.Build/Vsc.Build.csproj -- --check
dotnet run --project Build/Vsc.Build/Vsc.Build.csproj -- --auto
dotnet run --project Build/Vsc.Build/Vsc.Build.csproj -- --node-test
```

Supported modes: `--auto`, `--check`, `--dotnet`, `--rust`, `--node`, and `--node-test`. The runner delegates to `.vsc/build/build.sh` and returns its exit code. Set `VSC_REPOSITORY_ROOT` when automatic root discovery cannot locate the repository.
