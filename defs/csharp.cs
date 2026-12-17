// ==== cesko-cestovni-pas
private static E? ValidateCompact(string s)
{
    // Format only: digits (else Characters), length 8 or 9 (else Length). No check digit is
    // applied because none is published.
    return CheckDigits(s, 8, 9);
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("1234567"));
}
