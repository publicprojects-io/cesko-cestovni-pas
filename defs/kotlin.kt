// ==== cesko-cestovni-pas
private fun validateCompact(s: String): ErrorKind? {
    // Format only: digits (else Characters), length 8 or 9 (else Length). No check digit is
    // applied because none is published.
    return checkDigits(s, 8, 9)
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("1234567", ErrorKind.LENGTH)
}
