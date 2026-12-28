using System.Diagnostics;

var allowedModes = new HashSet<string>(StringComparer.Ordinal)
{
    "--auto", "--check", "--dotnet", "--rust", "--node", "--node-test", "--all"
};

var mode = args.Length == 0 ? "--auto" : args[0];
if (args.Length > 1 || !allowedModes.Contains(mode))
{
    Console.Error.WriteLine("Usage: dotnet run --project src/dotnet/Vsc.Build.csproj -- [--auto|--check|--dotnet|--rust|--node|--node-test|--all]");
    return 2;
}

var root = FindRepositoryRoot(Directory.GetCurrentDirectory());
if (root is null)
{
    Console.Error.WriteLine("Vsc.Build: could not locate .vsc/build/build.sh from the current directory.");
    return 2;
}

var script = Path.Combine(root, ".vsc", "build", "build.sh");
var start = new ProcessStartInfo("bash")
{
    WorkingDirectory = root,
    UseShellExecute = false
};
start.ArgumentList.Add(script);
start.ArgumentList.Add(mode);

try
{
    using var process = Process.Start(start);
    if (process is null)
    {
        Console.Error.WriteLine("Vsc.Build: failed to start bash.");
        return 2;
    }

    await process.WaitForExitAsync();
    return process.ExitCode;
}
catch (Exception exception) when (exception is System.ComponentModel.Win32Exception or IOException)
{
    Console.Error.WriteLine($"Vsc.Build: {exception.Message}");
    return 2;
}

static string? FindRepositoryRoot(string startDirectory)
{
    DirectoryInfo? current = new DirectoryInfo(startDirectory);
    while (current is not null)
    {
        if (File.Exists(Path.Combine(current.FullName, ".vsc", "build", "build.sh")))
            return current.FullName;

        current = current.Parent;
    }

    return null;
}
