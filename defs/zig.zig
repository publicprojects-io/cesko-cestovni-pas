// ==== cesko-cestovni-pas
/// The longest compact form a valid value can have.
const max_compact_length: usize = 9;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Format only: digits (else Characters), length 8 or 9 (else Length). No check digit is
    // applied because none is published.
    return checkDigits(s, &.{ 8, 9 });
}
// TESTS
test "covers_worked_cases" {
    try expect("1234567", .length);
}
