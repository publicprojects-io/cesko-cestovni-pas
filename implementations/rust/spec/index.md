# Spec: Czech Passport Number (Czech Republic)

- **Crate**: `cesko-cestovni-pas`
- **Module**: [`src/lib.rs`](../src/lib.rs)
- **Status**: implemented
- **Rules source**: Lily Design System `cesko-cestovni-pas` components and validator; [Czech passport](https://en.wikipedia.org/wiki/Czech_passport)

This file is the contract for the crate and the source of truth. Where the code, the rustdoc,
the README or the tests disagree with it, this file wins: fix the other file, or change this
spec on purpose and bring the others into line in the same change.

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

### `compact(value: &str) -> String`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total: returns for every input and never panics.
- Idempotent: `compact(&compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `12345678` | `12345678` |

## Contract

### `validate(value: &str) -> Result<(), Error>`

- Validates `compact(value)`; therefore `validate(x) == validate(&compact(x))`.
- Rules: Eight digits, or nine for some newer documents. No check digit is published, so only the characters and the length are checked.
- The rules are tried in this order and the first broken is returned:

1. `Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `Length`: too few or too many characters once separators are removed.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `Ok(())` means well formed, not issued.

### `is_valid(value: &str) -> bool`

- `is_valid(x) == validate(x).is_ok()`.

### `CeskoCestovniPas`

- `CeskoCestovniPas::parse(x)` is `Err(e)` iff `validate(x) == Err(e)`, and otherwise holds `compact(x)`.
- `FromStr` and `TryFrom<&str>` behave exactly as `parse`.
- `as_str`, `into_string`, `Display` and `AsRef<str>` give the compact form.
- `Eq`, `Ord` and `Hash` compare the compact form.

### `Error`

| Variant | Display text | Reachable in this crate |
|---|---|---|
| `Characters` | `characters that cannot appear in this identifier` | yes |
| `Length` | `the wrong number of characters` | yes |
| `Checksum` | `the check digit or check letter does not match` | no |
| `Date` | `an embedded date that is not a real calendar date` | no |
| `Structure` | `a structural rule of the scheme is broken` | no |

An `Error` carries no part of the input.

## Worked examples

Each row is asserted by the crate's tests.

| Input | `validate` |
|---|---|
| `12345678` | `Ok(())` |
| `1234567` | `Err(Error::Length)` |
| `§2345678` | `Err(Error::Characters)` |

## Invariants

- Pure: no I/O, no global state, no locale; the same input always gives the same result.
- Total: no input panics, including empty strings, multi-byte characters at any position and
  strings of any length.
- No `unsafe`, no dependencies, no code shared with other crates.
- Errors never echo the input.

## Out of scope

- Whether the identifier was issued, is current, or belongs to a particular person.
- Formatting an identifier for display with separators.
- Other identifiers issued by the same authority with a different shape.

## Change workflow

A change to a rule, a signature or an error condition updates, together and in the same change:

1. this file;
2. the code in `src/lib.rs`;
3. the rustdoc and the README;
4. the tests, including the worked examples table above.

## References

- [Czech passport](https://en.wikipedia.org/wiki/Czech_passport)
- Lily Design System `cesko-cestovni-pas-input` and `cesko-cestovni-pas-view` component documentation.
