// ==== cesko-cestovni-pas
static E validate_compact(const char *s, size_t n) {
    // Format only: digits (else Characters), length 8 or 9 (else Length). No check digit is
    // applied because none is published.
    return check_digits(s, n, (const size_t[]){8, 9}, 2);
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("1234567", E_LENGTH);
}
