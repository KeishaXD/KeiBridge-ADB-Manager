namespace KeiBridge.Core.Exceptions;

/// <summary>
/// Represents an error that occurs during the execution of an ADB command.
/// </summary>
public class AdbException : KeiBridgeException
{
    public AdbException()
    {
    }

    public AdbException(string? message) : base(message)
    {
    }

    public AdbException(string? message, Exception? innerException) : base(message, innerException)
    {
    }
}