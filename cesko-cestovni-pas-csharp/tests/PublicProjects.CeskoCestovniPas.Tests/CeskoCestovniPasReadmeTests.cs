// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class CeskoCestovniPasReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "12345678";
        if (CeskoCestovniPas.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(CeskoCestovniPas.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(CeskoCestovniPasError error) => error switch
        {
                CeskoCestovniPasError.Characters => "This number contains characters that are not allowed.",
                CeskoCestovniPasError.Length => "This number has the wrong number of characters.",
                CeskoCestovniPasError.Checksum => "This number looks mistyped: its check digit does not match.",
                CeskoCestovniPasError.Date => "The date of birth in this number is not a real date.",
                CeskoCestovniPasError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = CeskoCestovniPas.Validate("\u00a72345678");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(CeskoCestovniPas id) => $"stored {id.Value.Length} characters";

        var id = CeskoCestovniPas.Parse("12345678");
        Assert.Equal("12345678", id.Value);
        Assert.Equal("stored 8 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("12345678", CeskoCestovniPas.Compact("12345678"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["12345678", "\u00a72345678", ""];
        var accepted = inputs.Where(CeskoCestovniPas.IsValid).ToArray();
        Assert.Equal(new[] { "12345678" }, accepted);

        var problems = inputs.Select(CeskoCestovniPas.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<CeskoCestovniPasException>(() => CeskoCestovniPas.Parse("\u00a72345678"));
        Assert.Equal(CeskoCestovniPasError.Characters, thrown.Error);
        Assert.False(CeskoCestovniPas.TryParse("\u00a72345678", out _));
    }
}
