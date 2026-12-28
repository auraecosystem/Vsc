using System.Diagnostics;

namespace Vsc.Build;

internal static class Program
{
    private static readonly string[] SupportedModes =
    ["--auto", "--check", "--dotnet", "--rust", "--node", "--node-test"];

    public static async Task<int> Main(string[] args)
    {
        var mode = args.Length == 0 ? "--auto" : args[0];
        if (args.Length > 1 || !SupportedModes.Contains(mode, StringComparer.Ordinal))
        {
            Console.Error.WriteLine($"Usage: dotnet run --project Build/Vsc.Build/Vsc.Build.csproj -- [{string.Join("|", SupportedModes)}]");
            return 2;
        }

        var root = FindRepositoryRoot();
        if (root is null)
        {
            Console.Error.WriteLine("Build runner: could not locate .vsc/build/build.sh.");
            return 2;
        }

        var start = new ProcessStartInfo("bash") { WorkingDirectory = root, UseShellExecute = false };
        start.ArgumentList.Add(Path.Combine(root, ".vsc", "build", "build.sh"));
        start.ArgumentList.Add(mode);
        using var process = Process.Start(start);
        if (process is null) return 1;
        await process.WaitForExitAsync();
        return process.ExitCode;
    }

    private static string? FindRepositoryRoot()
    {
        var configured = Environment.GetEnvironmentVariable("VSC_REPOSITORY_ROOT");
        if (!string.IsNullOrWhiteSpace(configured))
            return File.Exists(Path.Combine(configured, ".vsc", "build", "build.sh")) ? Path.GetFullPath(configured) : null;

        foreach (var start in new[] { Directory.GetCurrentDirectory(), AppContext.BaseDirectory })
        {
            for (var dir = new DirectoryInfo(start); dir is not null; dir = dir.Parent)
                if (File.Exists(Path.Combine(dir.FullName, ".vsc", "build", "build.sh"))) return dir.FullName;
        }
        return null;
    }
}
