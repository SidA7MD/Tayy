using System.Reflection;
using System.Text.RegularExpressions;
using Thiyabi.Api.Infrastructure.Errors;

namespace Thiyabi.IntegrationTests;

public sealed partial class ContractTests
{
    [Fact]
    public void Error_codes_are_exactly_those_of_the_contract()
    {
        var contract = File.ReadAllText(RepositoryFile("docs", "openapi.yaml"));
        var lines = contract.Split('\n');

        // Each 4xx or 5xx response lists its codes in its description, sometimes over two lines.
        var inContract = new SortedSet<string>(StringComparer.Ordinal);
        for (var i = 0; i < lines.Length; i++)
        {
            if (!ErrorResponse().IsMatch(lines[i]))
            {
                continue;
            }

            for (var j = i + 1; j < lines.Length && !lines[j].TrimStart().StartsWith("content:", StringComparison.Ordinal); j++)
            {
                foreach (Match code in Code().Matches(lines[j]))
                {
                    inContract.Add(code.Groups[1].Value);
                }
            }
        }

        // internal_error is promised once, in the description of the whole API.
        Assert.Contains("answer 500 `internal_error`", contract, StringComparison.Ordinal);
        inContract.Add(ErrorCodes.InternalError);

        var inCode = new SortedSet<string>(
            typeof(ErrorCodes).GetFields(BindingFlags.Public | BindingFlags.Static)
                .Where(field => field.IsLiteral)
                .Select(field => (string)field.GetRawConstantValue()!),
            StringComparer.Ordinal);

        Assert.Equal(inContract, inCode);
    }

    [GeneratedRegex(@"^\s+'[45]\d\d':\s*$")]
    private static partial Regex ErrorResponse();

    [GeneratedRegex(@"`([a-z_]+)`")]
    private static partial Regex Code();

    internal static string RepositoryFile(params string[] parts)
    {
        for (var dir = new DirectoryInfo(AppContext.BaseDirectory); dir is not null; dir = dir.Parent)
        {
            var path = Path.Combine([dir.FullName, .. parts]);
            if (File.Exists(path))
            {
                return path;
            }
        }

        throw new FileNotFoundException($"{Path.Combine(parts)} not found above the test folder.");
    }
}
