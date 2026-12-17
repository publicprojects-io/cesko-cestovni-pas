// ==== cesko-cestovni-pas
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Format only: digits (else Characters), length 8 or 9 (else Length). No check digit is
    // applied because none is published.
    checkDigits(s, 8, 9)
}
// TESTS
func testCoversWorkedCases() {
    expect("1234567", .length)
}
