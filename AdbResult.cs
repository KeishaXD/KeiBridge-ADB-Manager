namespace KeiBridge.Core.Models;

/// <summary>
/// Represents the structured result of an executed ADB command.
/// This class is immutable.
/// </summary>
/// <param name="ExitCode">The exit code of the process.</param>
/// <param name="StandardOutput">The content written to the standard output stream.</param>
/// <param name="StandardError">The content written to the standard error stream.</param>
/// <param name="Duration">The total execution time of the command.</param>
public record AdbResult(
    int ExitCode,
    string StandardOutput,
    string StandardError,
    TimeSpan Duration)
{
    /// <summary>
    /// Gets a value indicating whether the command executed successfully.
    /// Success is typically indicated by an exit code of 0 and an empty standard error stream.
    /// </summary>
    public bool IsSuccess => ExitCode == 0 && string.IsNullOrEmpty(StandardError);
}