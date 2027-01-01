using Microsoft.EntityFrameworkCore;
using Thiyabi.Api.Infrastructure.Database;

namespace Thiyabi.Api.Modules.SignIn;

/// <summary>Five failures, whatever was wrong, lock an account for 15 minutes.</summary>
public static class SignInFailures
{
    public const int Most = 5;
    public static readonly TimeSpan LockFor = TimeSpan.FromMinutes(15);

    /// <summary>One guarded statement: the fifth failure locks the account and starts the count again.</summary>
    public static Task RecordAsync(ThiyabiDb db, Guid userId, DateTimeOffset now, CancellationToken cancellationToken) =>
        db.Database.ExecuteSqlInterpolatedAsync($"""
            update credentials set
              locked_until = case when failed_attempts + 1 >= {Most} then {(now + LockFor).UtcDateTime} else locked_until end,
              failed_attempts = case when failed_attempts + 1 >= {Most} then 0 else failed_attempts + 1 end,
              updated_at = {now.UtcDateTime}
            where user_id = {userId}
            """, cancellationToken);
}
