namespace KeiBridge.Core.Exceptions;

/// <summary>
/// Base exception for all custom exceptions thrown by the KeiBridge application.
/// This allows for catching all application-specific errors with a single catch block.
/// </summary>
public class KeiBridgeException : Exception
{
    public KeiBridgeException()
    {
    }

    public KeiBridgeException(string? message) : base(message)
    {
    }

    public KeiBridgeException(string? message, Exception? innerException) : base(message, innerException)
    {
    }
}