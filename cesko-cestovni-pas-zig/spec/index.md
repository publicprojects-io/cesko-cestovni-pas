# Spec: Czech Passport Number (Czech Republic) — Zig

- **Package**: `cesko_cestovni_pas`
- **Source**: [`src/root.zig`](../src/root.zig)
- **Status**: implemented
- **Twin**: the Rust crate `cesko-cestovni-pas`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `cesko-cestovni-pas` components and validator; [Czech passport](https://en.wikipedia.org/wiki/Czech_passport)

This file is the contract for the package and the source of truth. Where the code, the
doc comments, the README or the tests disagree with it, this file wins: fix the other file, or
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

### `fn compact(value: []const u8, out: []u8) []u8`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; never fails, given a buffer of `compactBufferLen(value.len)` bytes.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `12345678` | `12345678` |

## Contract

### `fn validate(value: []const u8) ?ErrorKind`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Eight digits, or nine for some newer documents. No check digit is published, so only the characters and the length are checked.
- The rules are tried in this order and the first broken is returned:

1. `.characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `.length`: too few or too many characters once separators are removed.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `null` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `null`, `Err(Error::K)` ↔ `.k`).

- `validate` returns either `null` or one `ErrorKind`.
- `isValid(x)` is true exactly when `validate(x)` is `null`.
- `Identifier.parse(x)` returns the error of `validate(x).?.toError()` exactly when `validate(x)` is not `null`; otherwise an `Identifier` holding `compact(x)`.
- `Identifier.value()` is the compact form; two values are `eql` when their compact forms are equal.
- `ErrorKind.description()` gives the fixed description of the kind, never any part of the input.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `.characters` | `characters that cannot appear in this identifier` | yes |
| `.length` | `the wrong number of characters` | yes |
| `.checksum` | `the check digit or check letter does not match` | no |
| `.date` | `an embedded date that is not a real calendar date` | no |
| `.structure` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `12345678` | `null` |
| `1234567` | `.length` |
| `§2345678` | `.characters` |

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
2. the code in `src/root.zig`, and the Rust twin's;
3. the doc comments and the README;
4. the tests, including the worked examples table above.

## References

- [Czech passport](https://en.wikipedia.org/wiki/Czech_passport)
- Lily Design System `cesko-cestovni-pas-input` and `cesko-cestovni-pas-view` component documentation.
