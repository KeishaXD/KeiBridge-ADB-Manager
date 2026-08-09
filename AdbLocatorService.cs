using System.Reflection;
using KeiBridge.Core.Logger;

namespace KeiBridge.Core.Services;

/// <summary>
/// Implements the logic for locating the adb.exe executable.
/// Follows the discovery priority: Bundled -> System PATH.
/// </summary>
public class AdbLocatorService : IAdbLocatorService
{
    private readonly ILogger _logger;

    public AdbLocatorService(ILogger logger)
    {
        _logger = logger;
    }

    /// <inheritdoc />
    public string? ResolveAdbPath()
    {
        // Priority 1: Bundled ADB (as per PRD section 52)
        string? adbPath = FindBundledAdb();
        if (!string.IsNullOrEmpty(adbPath))
        {
            _logger.Log(LogLevel.Info, $"Found bundled ADB at: {adbPath}");
            return adbPath;
        }

        // Priority 2: System PATH
        adbPath = FindAdbInPath();
        if (!string.IsNullOrEmpty(adbPath))
        {
            _logger.Log(LogLevel.Info, $"Found ADB in system PATH at: {adbPath}");
            return adbPath;
        }

        _logger.Log(LogLevel.Error, "ADB executable could not be found in bundled directory or system PATH.");
        return null;
    }

    private string? FindBundledAdb()
    {
        try
        {
            var entryAssembly = Assembly.GetEntryAssembly() ?? Assembly.GetExecutingAssembly();
            var baseDirectory = Path.GetDirectoryName(entryAssembly.Location);
            if (string.IsNullOrEmpty(baseDirectory)) return null;

            var bundledAdbPath = Path.Combine(baseDirectory, "platform-tools", "adb.exe");

            return File.Exists(bundledAdbPath) ? bundledAdbPath : null;
        }
        catch (Exception ex)
        {
            _logger.Log(LogLevel.Error, "Error while searching for bundled ADB.", ex);
            return null;
        }
    }

    private string? FindAdbInPath()
    {
        var paths = Environment.GetEnvironmentVariable("PATH")?.Split(Path.PathSeparator);
        if (paths == null) return null;

        foreach (var path in paths)
        {
            var adbPath = Path.Combine(path, "adb.exe");
            if (File.Exists(adbPath))
            {
                return adbPath;
            }
        }

        return null;
    }
}