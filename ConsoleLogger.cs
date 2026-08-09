namespace KeiBridge.Core.Logger;

/// <summary>
/// An implementation of <see cref="ILogger"/> that writes log messages to the console.
/// </summary>
public class ConsoleLogger : ILogger
{
    /// <inheritdoc />
    public void Log(LogLevel level, string message, Exception? exception = null)
    {
        var timestamp = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss.fff");
        var logLevelString = level.ToString().ToUpper();

        Console.WriteLine($"[{timestamp}] [{logLevelString}] {message}");

        if (exception != null)
        {
            Console.WriteLine($"    Exception: {exception.GetType().Name}: {exception.Message}");
            Console.WriteLine(exception.StackTrace);
        }
    }
}