// ==== cesko-cestovni-pas
function validateCompact(s: string): ErrorKind | null {
    // Format only: digits (else Characters), length 8 or 9 (else Length). No check digit is
    // applied because none is published.
    return checkDigits(s, [8, 9]);
}
// TESTS
test("covers worked cases", () => {
    expect(validate("1234567")).toEqual({ valid: false, error: "Length" });
});
