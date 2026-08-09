using System.Diagnostics;
using System.Text;
using KeiBridge.Core.Exceptions;
using KeiBridge.Core.Logger;
using KeiBridge.Core.Models;

namespace KeiBridge.Core.Adb;

/// <summary>
/// Concrete implementation of <see cref="IAdbClient"/> that executes adb.exe as a process.
/// </summary>
public class AdbClient : IAdbClient
{
    private readonly ILogger _logger;
    private readonly string _adbPath;

    /// <summary>
    /// Initializes a new instance of the <see cref="AdbClient"/> class.
    /// </summary>
    /// <param name="logger">The logger instance for logging operations and errors.</param>
    /// <param name="adbPath">The full path to the adb.exe executable.</param>
    public AdbClient(ILogger logger, string adbPath)
    {
        _logger = logger;
        _adbPath = adbPath;

        if (!File.Exists(_adbPath))
        {
            var ex = new FileNotFoundException("ADB executable not found at the specified path.", _adbPath);
            _logger.Log(LogLevel.Critical, $"ADB executable not found: {_adbPath}", ex);
            throw ex;
        }
    }

    /// <inheritdoc />
    public async Task<AdbResult> ExecuteAsync(string arguments, CancellationToken cancellationToken = default)
    {
        var processStartInfo = new ProcessStartInfo
        {
            FileName = _adbPath,
            Arguments = arguments,
            RedirectStandardOutput = true,
            RedirectStandardError = true,
            UseShellExecute = false,
            CreateNoWindow = true,
            StandardOutputEncoding = Encoding.UTF8,
            StandardErrorEncoding = Encoding.UTF8
        };

        using var process = new Process { StartInfo = processStartInfo };

        var stopwatch = Stopwatch.StartNew();
        _logger.Log(LogLevel.Debug, $"Executing ADB command: {_adbPath} {arguments}");

        try
        {
            if (!process.Start())
            {
                throw new AdbException("Failed to start the ADB process.");
            }

            // Asynchronously read the output streams
            var outputTask = process.StandardOutput.ReadToEndAsync(cancellationToken);
            var errorTask = process.StandardError.ReadToEndAsync(cancellationToken);

            // Wait for the process to exit
            await process.WaitForExitAsync(cancellationToken);

            // Await the stream reading tasks
            var stdOut = await outputTask;
            var stdErr = await errorTask;

            stopwatch.Stop();
            _logger.Log(LogLevel.Trace, $"ADB command finished in {stopwatch.ElapsedMilliseconds}ms with exit code {process.ExitCode}.");

            return new AdbResult(process.ExitCode, stdOut, stdErr, stopwatch.Elapsed);
        }
        catch (OperationCanceledException)
        {
            _logger.Log(LogLevel.Warning, $"ADB command was cancelled: {_adbPath} {arguments}");
            // Ensure the process is terminated if cancellation was requested
            if (!process.HasExited)
            {
                process.Kill();
            }
            throw; // Re-throw the cancellation exception as it's an expected flow
        }
        catch (Exception ex)
        {
            _logger.Log(LogLevel.Error, $"An unexpected error occurred while executing ADB command: {_adbPath} {arguments}", ex);
            throw new AdbException($"Failed to execute ADB command. See inner exception for details.", ex);
        }
    }

    /// <inheritdoc />
    public Task<AdbResult> ShellAsync(string deviceId, string command, CancellationToken cancellationToken = default)
    {
        // The -s <deviceId> argument ensures the command targets the correct device.
        string arguments = $"-s {deviceId} shell {command}";
        return ExecuteAsync(arguments, cancellationToken);
    }
}