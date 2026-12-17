// ==== cesko-cestovni-pas
// EXAMPLE: "12345678"
/// Eight digits, or nine for some newer documents. No check digit is published, so only the
/// characters and the length are checked.
fn validate_compact(s: &str) -> Result<(), E> {
    // Format only: digits (else Characters), length 8 or 9 (else Length). No check digit is
    // applied because none is published.
    check_digits(s, &[8, 9])
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("1234567"), Err(E::Length));
}
