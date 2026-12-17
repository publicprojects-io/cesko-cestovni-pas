// ==== cesko-cestovni-pas
func validateCompact(s string) ErrorKind {
	// Format only: digits (else Characters), length 8 or 9 (else Length). No check digit is
	// applied because none is published.
	return checkDigits(s, 8, 9)
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "1234567", Length)
}
