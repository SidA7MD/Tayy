using System.Security.Claims;
using System.Security.Cryptography;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.AspNetCore.Authorization;
using Microsoft.Extensions.Options;
using Microsoft.IdentityModel.Tokens;

namespace Thiyabi.Api.Infrastructure.Auth;

/// <summary>
/// Phone apps sign in with a JWT (docs/03-api.md, "Sign-in and permissions"): ES256, 15 minutes, carrying the
/// user (sub), the app and the session (sid). A token works only on its own app's paths.
/// </summary>
public static class Auth
{
    public static class Apps
    {
        public const string Customer = "customer";
        public const string Driver = "driver";
        public const string Laundry = "laundry";
    }

    /// <summary>The policy of changePin: a driver or a laundry, even with a PIN that must be changed.</summary>
    public const string Staff = "staff";

    /// <summary>Any of the three phone apps.</summary>
    public const string Phones = "phones";

    private const string MustChangePin = "must_change_pin";

    public sealed class JwtOptions
    {
        /// <summary>PEM of an EC P-256 private key (Jwt__PrivateKey). Empty on your computer: a key is made at start.</summary>
        public string PrivateKey { get; set; } = "";

        public string Issuer { get; set; } = "https://api.thiyabi.mr";
    }

    /// <summary>The key that signs and checks every token.</summary>
    public sealed class SigningKey(ECDsaSecurityKey key)
    {
        public ECDsaSecurityKey Key { get; } = key;
    }

    public static IServiceCollection AddThiyabiAuth(this IServiceCollection services, IConfiguration configuration, IHostEnvironment environment)
    {
        services.Configure<JwtOptions>(configuration.GetSection("Jwt"));
        services.AddSingleton(provider => LoadKey(provider.GetRequiredService<IOptions<JwtOptions>>().Value, environment,
            provider.GetRequiredService<ILoggerFactory>().CreateLogger(typeof(Auth))));
        services.AddScoped<Sessions>();

        services.AddAuthentication(JwtBearerDefaults.AuthenticationScheme).AddJwtBearer();
        services.AddOptions<JwtBearerOptions>(JwtBearerDefaults.AuthenticationScheme)
            .Configure<SigningKey, IOptions<JwtOptions>, TimeProvider>((bearer, key, options, time) =>
            {
                bearer.MapInboundClaims = false; // keep "sub", "app" and "sid" as they are written
                bearer.TimeProvider = time;
                bearer.TokenValidationParameters = new TokenValidationParameters
                {
                    ValidIssuer = options.Value.Issuer,
                    ValidateAudience = false, // the "app" claim and the policies below do that job
                    IssuerSigningKey = key.Key,
                    ValidAlgorithms = [SecurityAlgorithms.EcdsaSha256],
                    ClockSkew = TimeSpan.FromSeconds(30),
                    NameClaimType = "sub",
                };
                bearer.Events = new JwtBearerEvents
                {
                    // A signed-out session closes its access token at once.
                    OnTokenValidated = async context =>
                    {
                        var live = Guid.TryParse(context.Principal?.FindFirst("sid")?.Value, out var sessionId)
                            && await context.HttpContext.RequestServices.GetRequiredService<Sessions>()
                                .IsLiveAsync(sessionId, context.HttpContext.RequestAborted);
                        if (!live)
                        {
                            context.Fail("Session ended.");
                            return;
                        }

                        // Asked every time, not written in the token: a reset counts at once, and so does the new PIN.
                        if (context.Principal?.FindFirst("app")?.Value is Apps.Driver or Apps.Laundry
                            && await context.HttpContext.RequestServices.GetRequiredService<Sessions>()
                                .MustChangePinAsync(Sessions.UserId(context.Principal), context.HttpContext.RequestAborted))
                        {
                            context.Principal.AddIdentity(new ClaimsIdentity([new Claim(MustChangePin, "true")]));
                        }
                    },
                };
            });

        services.AddAuthorizationBuilder()
            .AddPolicy(Apps.Customer, policy => policy.RequireClaim("app", Apps.Customer))
            .AddPolicy(Apps.Driver, policy => policy.RequireClaim("app", Apps.Driver).RequireAssertion(HasOwnPin))
            .AddPolicy(Apps.Laundry, policy => policy.RequireClaim("app", Apps.Laundry).RequireAssertion(HasOwnPin))
            .AddPolicy(Staff, policy => policy.RequireClaim("app", Apps.Driver, Apps.Laundry))
            .AddPolicy(Phones, policy => policy.RequireClaim("app", Apps.Customer, Apps.Driver, Apps.Laundry).RequireAssertion(HasOwnPin));
        return services;
    }

    private static bool HasOwnPin(AuthorizationHandlerContext context) => !context.User.HasClaim(MustChangePin, "true");

    private static SigningKey LoadKey(JwtOptions options, IHostEnvironment environment, ILogger logger)
    {
        var ecdsa = ECDsa.Create();
        if (!string.IsNullOrWhiteSpace(options.PrivateKey))
        {
            ecdsa.ImportFromPem(options.PrivateKey);
            if (ecdsa.KeySize != 256)
            {
                throw new InvalidOperationException("Jwt__PrivateKey must be an EC P-256 key.");
            }
        }
        else if (environment.IsProduction())
        {
            throw new InvalidOperationException("Jwt__PrivateKey is missing.");
        }
        else
        {
            ecdsa.GenerateKey(ECCurve.NamedCurves.nistP256);
            logger.LogWarning("Jwt__PrivateKey is empty: tokens are signed with a key made at start and die with the process");
        }

        return new SigningKey(new ECDsaSecurityKey(ecdsa) { KeyId = "thiyabi-1" });
    }
}
