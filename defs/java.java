// ==== cesko-cestovni-pas
private static ErrorKind validateCompact(String s) {
    // Format only: digits (else Characters), length 8 or 9 (else Length). No check digit is
    // applied because none is published.
    return checkDigits(s, 8, 9);
}
// TESTS
@Test
void coversWorkedCases() {
    expect("1234567", ErrorKind.LENGTH);
}
