// ==== cesko-cestovni-pas
private static function validateCompact(string $s): ?ErrorKind
{
    // Format only: digits (else Characters), length 8 or 9 (else Length). No check digit is
    // applied because none is published.
    return self::checkDigits($s, [8, 9]);
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('1234567', ErrorKind::Length);
}
