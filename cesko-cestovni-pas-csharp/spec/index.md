# Spec: Czech Passport Number (Czech Republic) — C#

- **Package**: `PublicProjects.CeskoCestovniPas`
- **Source**: [`src/PublicProjects.CeskoCestovniPas/CeskoCestovniPas.cs`](../src/PublicProjects.CeskoCestovniPas/CeskoCestovniPas.cs)
- **Status**: implemented
- **Twin**: the Rust crate `cesko-cestovni-pas`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `cesko-cestovni-pas` components and validator; [Czech passport](https://en.wikipedia.org/wiki/Czech_passport)

This file is the contract for the package and the source of truth. Where the code, the
XML documentation, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Czech Republic (Česko) |
| ISO 3166 code | `CZ` |
| Identifier | Czech Passport Number |
| Native name | Cestovní pas |
| Check digit | none published |

Usually an eight-digit number (sometimes longer) printed on the data page of the biometric Czech passport issued by the Ministry of the Interior.

Where a person finds it: Czech passport (cestovní pas) issued by the Ministry of the Interior of the Czech Republic.

## Format

usually 8 digits, sometimes longer, issued by the Ministry of the Interior.

## Normalization

### `CeskoCestovniPas.Compact(string value) : string`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; throws `ArgumentNullException` only for null.
- Idempotent: `Compact(Compact(x)) == Compact(x)`.

| Input | `compact` |
|---|---|
| `12345678` | `12345678` |

## Contract

### `CeskoCestovniPas.Validate(string value) : CeskoCestovniPasError?`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Eight digits, or nine for some newer documents. No check digit is published, so only the characters and the length are checked.
- The rules are tried in this order and the first broken is returned:

1. `CeskoCestovniPasError.Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `CeskoCestovniPasError.Length`: too few or too many characters once separators are removed.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `null` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `null`, `Err(Error::K)` ↔ `CeskoCestovniPasError.K`).

- `CeskoCestovniPas.IsValid(x)` is true exactly when `Validate(x)` is null; it is false for null.
- `CeskoCestovniPas.Parse(x)` throws `CeskoCestovniPasException` with `Error == e` exactly when `Validate(x) == e`; otherwise it holds `Compact(x)`.
- `CeskoCestovniPas.TryParse(x, out id)` returns false exactly when `Parse` would throw.
- `Value` and `ToString()` give the compact form; equality and hashing compare it.
- The constructor is private; `default` holds an empty string and was never validated.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `CeskoCestovniPasError.Characters` | `characters that cannot appear in this identifier` | yes |
| `CeskoCestovniPasError.Length` | `the wrong number of characters` | yes |
| `CeskoCestovniPasError.Checksum` | `the check digit or check letter does not match` | no |
| `CeskoCestovniPasError.Date` | `an embedded date that is not a real calendar date` | no |
| `CeskoCestovniPasError.Structure` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `12345678` | `null` |
| `1234567` | `CeskoCestovniPasError.Length` |
| `§2345678` | `CeskoCestovniPasError.Characters` |

## Invariants

- Pure: no I/O, no global state, no locale; the same input always gives the same result.
- Total: no string makes validation fail with anything other than an error kind, including empty
  strings, multi-byte characters at any position and strings of any length.
- No runtime dependencies, no code shared with other packages.
- Errors never echo the input.

## Out of scope

- Whether the identifier was issued, is current, or belongs to a particular person.
- Formatting an identifier for display with separators.
- Other identifiers issued by the same authority with a different shape.

## Change workflow

A change to a rule, a signature or an error condition updates, together and in the same change:

1. this file, and the Rust twin's spec;
2. the code in `src/PublicProjects.CeskoCestovniPas/CeskoCestovniPas.cs`, and the Rust twin's;
3. the XML documentation and the README;
4. the tests, including the worked examples table above.

## References

- [Czech passport](https://en.wikipedia.org/wiki/Czech_passport)
- Lily Design System `cesko-cestovni-pas-input` and `cesko-cestovni-pas-view` component documentation.
