namespace KeiBridge.Core.Logger;

public enum LogLevel
{
    Trace,
    Debug,
    Info,
    Warning,
    Error,
    Critical
}

/// <summary>
/// Defines the contract for a centralized logging service within the application.
/// </summary>
public interface ILogger
{
    /// <summary>
    /// Logs a message with a specified log level.
    /// </summary>
    /// <param name="level">The severity level of the log message.</param>
    /// <param name="message">The message to log.</param>
    /// <param name="exception">Optional exception to associate with the log entry.</param>
    void Log(LogLevel level, string message, Exception? exception = null);
}