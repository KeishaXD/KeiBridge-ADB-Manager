using KeiBridge.Core.Models;

namespace KeiBridge.Core.Adb;

/// <summary>
/// Defines the contract for a client that executes ADB commands.
/// </summary>
public interface IAdbClient
{
    /// <summary>
    /// Executes a raw ADB command asynchronously.
    /// </summary>
    /// <param name="arguments">The arguments to pass to the adb.exe process.</param>
    /// <param name="cancellationToken">A token to cancel the operation.</param>
    /// <returns>A task that represents the asynchronous operation. The task result contains the <see cref="AdbResult"/>.</returns>
    Task<AdbResult> ExecuteAsync(string arguments, CancellationToken cancellationToken = default);

    /// <summary>
    /// Executes a shell command on a specific device asynchronously.
    /// </summary>
    /// <param name="deviceId">The ID of the target device.</param>
    /// <param name="command">The shell command to execute.</param>
    /// <param name="cancellationToken">A token to cancel the operation.</param>
    /// <returns>A task that represents the asynchronous operation. The task result contains the <see cref="AdbResult"/>.</returns>
    Task<AdbResult> ShellAsync(string deviceId, string command, CancellationToken cancellationToken = default);
}