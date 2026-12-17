// ==== cesko-cestovni-pas
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Format only: digits (else Characters), length 8 or 9 (else Length). No check digit is
    // applied because none is published.
    return check_digits(s, {8, 9});
}
// TESTS
void test_covers_worked_cases() {
    expect("1234567", error_kind::length);
}
