using System.Buffers.Binary;
using System.Security.Cryptography;
using System.Text;

namespace Thiyabi.Api.Infrastructure.Auth;

/// <summary>Six-digit authenticator codes (RFC 6238: HMAC-SHA1, 30-second steps), as Google Authenticator and others make them.</summary>
public static class Totp
{
    private const int Step = 30;
    private const string Base32Alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZ234567";

    public static byte[] NewSecret() => RandomNumberGenerator.GetBytes(20);

    /// <summary>Accepts the code of this step and of the one before or after, for a phone whose clock drifts.</summary>
    public static bool Verify(byte[] secret, string code, DateTimeOffset now)
    {
        if (code.Length != 6 || !code.All(char.IsAsciiDigit))
        {
            return false;
        }

        var step = now.ToUnixTimeSeconds() / Step;
        var given = Encoding.ASCII.GetBytes(code);
        var match = false;
        for (var drift = -1; drift <= 1; drift++)
        {
            match |= CryptographicOperations.FixedTimeEquals(Encoding.ASCII.GetBytes(Code(secret, step + drift)), given);
        }

        return match;
    }

    public static string Code(byte[] secret, long step)
    {
        Span<byte> counter = stackalloc byte[8];
        BinaryPrimitives.WriteInt64BigEndian(counter, step);
        var hash = HMACSHA1.HashData(secret, counter);
        var offset = hash[^1] & 0x0F;
        var value = (BinaryPrimitives.ReadInt32BigEndian(hash.AsSpan(offset)) & 0x7FFFFFFF) % 1_000_000;
        return value.ToString("D6", System.Globalization.CultureInfo.InvariantCulture);
    }

    public static string CodeAt(byte[] secret, DateTimeOffset at) => Code(secret, at.ToUnixTimeSeconds() / Step);

    /// <summary>The link an authenticator app reads, as a QR code or typed by hand.</summary>
    public static string Uri(byte[] secret, string email) =>
        $"otpauth://totp/Thiyabi:{System.Uri.EscapeDataString(email)}?secret={Base32(secret)}&issuer=Thiyabi&digits=6&period={Step}";

    public static string Base32(byte[] data)
    {
        var text = new StringBuilder();
        int buffer = 0, bits = 0;
        foreach (var b in data)
        {
            buffer = (buffer << 8) | b;
            bits += 8;
            while (bits >= 5)
            {
                text.Append(Base32Alphabet[(buffer >> (bits - 5)) & 31]);
                bits -= 5;
            }
        }

        if (bits > 0)
        {
            text.Append(Base32Alphabet[(buffer << (5 - bits)) & 31]);
        }

        return text.ToString();
    }
}
