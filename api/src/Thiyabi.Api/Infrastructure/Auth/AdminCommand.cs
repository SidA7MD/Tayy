using System.Text;
using Microsoft.AspNetCore.DataProtection;
using Microsoft.EntityFrameworkCore;
using Thiyabi.Api.Infrastructure.Database;
using Thiyabi.Api.Infrastructure.Database.Entities;

namespace Thiyabi.Api.Infrastructure.Auth;

/// <summary>
/// Creates an admin or gives them a new password and authenticator, from the terminal of the server or your computer:
///   dotnet run --project src/Thiyabi.Api -- admin set --email owner@thiyabi.mr --name "Your Name" --role owner
/// The password is typed, never passed as an argument, so it stays out of the shell history.
/// </summary>
public static class AdminCommand
{
    public static async Task<int> RunAsync(string[] args, IServiceProvider services)
    {
        var options = Options(args);
        if (args is not ["admin", "set", ..] || !options.TryGetValue("email", out var email) || !options.TryGetValue("name", out var name)
            || !options.TryGetValue("role", out var role) || !Permissions.OfRole.ContainsKey(role))
        {
            Console.Error.WriteLine("Usage: admin set --email <email> --name <full name> --role owner|dispatcher|support|finance");
            return 2;
        }

        var password = ReadPassword("Password (12 characters or more): ");
        if (password.Length < Passwords.MinimumLength || password != ReadPassword("Same password again: "))
        {
            Console.Error.WriteLine("The passwords differ or are too short. Nothing changed.");
            return 1;
        }

        using var scope = services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<ThiyabiDb>();
        var now = DateTime.UtcNow;
        var secret = Totp.NewSecret();

        var user = await db.Users.SingleOrDefaultAsync(u => u.Kind == "admin" && u.Email == email && u.Status != "deleted");
        if (user is null)
        {
            user = new User { Id = Guid.CreateVersion7(), Kind = "admin", Email = email, Locale = "fr", Status = "active", CreatedAt = now };
            db.Users.Add(user);
        }

        user.FullName = name;
        user.UpdatedAt = now;

        var adminRole = await db.AdminRoles.FindAsync(user.Id);
        if (adminRole is null)
        {
            db.AdminRoles.Add(new AdminRole { UserId = user.Id, Role = role });
        }
        else
        {
            adminRole.Role = role;
        }

        var credential = await db.Credentials.FindAsync(user.Id);
        if (credential is null)
        {
            credential = new Credential { UserId = user.Id };
            db.Credentials.Add(credential);
        }

        credential.SecretHash = Passwords.Hash(password);
        credential.MustChange = false;
        credential.FailedAttempts = 0;
        credential.LockedUntil = null;
        credential.TotpSecret = scope.ServiceProvider.GetRequiredService<IDataProtectionProvider>().TotpProtector().Protect(secret);
        credential.TotpConfirmedAt = null;
        credential.UpdatedAt = now;
        await db.SaveChangesAsync();

        Console.WriteLine();
        Console.WriteLine($"{name} ({role}) can sign in as {email}.");
        Console.WriteLine("Add Thiyabi to an authenticator app with this link (or type the key by hand), then sign in once:");
        Console.WriteLine($"  {Totp.Uri(secret, email)}");
        Console.WriteLine($"  key: {Totp.Base32(secret)}");
        return 0;
    }

    private static Dictionary<string, string> Options(string[] args)
    {
        var options = new Dictionary<string, string>();
        for (var i = 0; i + 1 < args.Length; i++)
        {
            if (args[i].StartsWith("--", StringComparison.Ordinal))
            {
                options[args[i][2..]] = args[++i];
            }
        }

        return options;
    }

    private static string ReadPassword(string prompt)
    {
        Console.Write(prompt);
        if (Console.IsInputRedirected)
        {
            return Console.ReadLine() ?? "";
        }

        var typed = new StringBuilder();
        for (var key = Console.ReadKey(intercept: true); key.Key != ConsoleKey.Enter; key = Console.ReadKey(intercept: true))
        {
            if (key.Key == ConsoleKey.Backspace && typed.Length > 0)
            {
                typed.Length--;
            }
            else if (!char.IsControl(key.KeyChar))
            {
                typed.Append(key.KeyChar);
            }
        }

        Console.WriteLine();
        return typed.ToString();
    }
}
