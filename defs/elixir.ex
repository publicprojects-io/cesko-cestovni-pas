# ==== cesko-cestovni-pas
defp validate_compact(s) do
  # Format only: digits (else Characters), length 8 or 9 (else Length). No check digit is
  # applied because none is published.
  check_digits(s, [8, 9])
end
# TESTS
test "covers worked cases" do
  expect("1234567", :length)
end
