// ==== cesko-cestovni-pas
function validateCompact(s) {
    // Format only: digits (else Characters), length 8 or 9 (else Length). No check digit is
    // applied because none is published.
    return checkDigits(s, [8, 9]);
}
// TESTS
test("covers worked cases", () => {
    assert.deepEqual(validate("1234567"), { valid: false, error: "Length" });
});
