using System.Security.Cryptography;

namespace Thiyabi.Api.Infrastructure.Auth;

/// <summary>The six digits of drivers and laundries. Hashed like a password (<see cref="Passwords"/>).</summary>
public static class Pins
{
    public const int Length = 6;

    public static bool IsPin(string? pin) => pin?.Length == Length && pin.All(char.IsAsciiDigit);

    /// <summary>A PIN to hand over once, never one that changePin would refuse.</summary>
    public static string New()
    {
        string pin;
        do
        {
            pin = RandomNumberGenerator.GetInt32(1_000_000).ToString("D6", System.Globalization.CultureInfo.InvariantCulture);
        }
        while (TooSimple(pin));
        return pin;
    }

    /// <summary>What someone would try first: one or two different digits, a part that repeats, or digits that follow each other.</summary>
    public static bool TooSimple(string pin)
    {
        var steps = pin.Zip(pin.Skip(1), (a, b) => b - a).Distinct().ToList();
        return pin.Distinct().Count() <= 2 || pin[..3] == pin[3..] || steps is [1] or [-1];
    }
}
