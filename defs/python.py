# ==== cesko-cestovni-pas
def _validate_compact(s: str) -> ErrorKind | None:
    # Format only: digits (else Characters), length 8 or 9 (else Length). No check digit is
    # applied because none is published.
    return _check_digits(s, 8, 9)
# TESTS
def test_covers_worked_cases() -> None:
    expect("1234567", ErrorKind.LENGTH)
