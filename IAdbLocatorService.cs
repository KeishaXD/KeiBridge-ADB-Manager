namespace KeiBridge.Core.Services;

/// <summary>
/// Defines a contract for a service that locates the adb.exe executable.
/// </summary>
public interface IAdbLocatorService
{
    /// <summary>
    /// Resolves the full path to the adb.exe executable based on a predefined search order.
    /// </summary>
    /// <returns>The full path to adb.exe if found; otherwise, null.</returns>
    string? ResolveAdbPath();
}