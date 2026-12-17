# ==== cesko-cestovni-pas
def validate_compact(s)
  # Format only: digits (else Characters), length 8 or 9 (else Length). No check digit is
  # applied because none is published.
  check_digits(s, 8, 9)
end
# TESTS
def test_covers_worked_cases
  assert_kind "1234567", :length
end
