# Spec: Czech Passport Number (Czech Republic) — C

- **Package**: `cesko-cestovni-pas-with-c`
- **Source**: [`src/cesko_cestovni_pas.c`](../src/cesko_cestovni_pas.c)
- **Status**: implemented
- **Twin**: the Rust crate `cesko-cestovni-pas`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `cesko-cestovni-pas` components and validator; [Czech passport](https://en.wikipedia.org/wiki/Czech_passport)

This file is the contract for the package and the source of truth. Where the code, the
Doxygen comments, the README or the tests disagree with it, this file wins: fix the other file, or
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

### `size_t cesko_cestovni_pas_compact(const char *value, char *out, size_t out_size)`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; `NULL` compacts to the empty string; returns the full length and writes at most `out_size` bytes, NUL included.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `12345678` | `12345678` |

## Contract

### `cesko_cestovni_pas_result cesko_cestovni_pas_validate(const char *value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Eight digits, or nine for some newer documents. No check digit is published, so only the characters and the length are checked.
- The rules are tried in this order and the first broken is returned:

1. `CESKO_CESTOVNI_PAS_CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `CESKO_CESTOVNI_PAS_LENGTH`: too few or too many characters once separators are removed.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `CESKO_CESTOVNI_PAS_OK` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `CESKO_CESTOVNI_PAS_OK`, `Err(Error::K)` ↔ `CESKO_CESTOVNI_PAS_K`).

- `cesko_cestovni_pas_validate` returns `CESKO_CESTOVNI_PAS_OK` (zero) or exactly one of the five error kinds; `NULL` gives `CESKO_CESTOVNI_PAS_CHARACTERS`.
- `cesko_cestovni_pas_is_valid(x)` is true exactly when `cesko_cestovni_pas_validate(x)` is `CESKO_CESTOVNI_PAS_OK`.
- `cesko_cestovni_pas_compact(x, out, size)` returns the length of the compact form and, when `out` is not `NULL` and `size` is not zero, writes as much of it as fits followed by a NUL (as `snprintf` does); `out` may be `NULL` (then nothing is written).
- `cesko_cestovni_pas_parse(x, &v)` returns what `cesko_cestovni_pas_validate(x)` returns; on `CESKO_CESTOVNI_PAS_OK`, `v.compact` holds the compact form, otherwise the empty string.
- `cesko_cestovni_pas_describe(k)` returns the fixed description of `k`, the same text as the Rust crate's `Display`.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `CESKO_CESTOVNI_PAS_CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `CESKO_CESTOVNI_PAS_LENGTH` | `the wrong number of characters` | yes |
| `CESKO_CESTOVNI_PAS_CHECKSUM` | `the check digit or check letter does not match` | no |
| `CESKO_CESTOVNI_PAS_DATE` | `an embedded date that is not a real calendar date` | no |
| `CESKO_CESTOVNI_PAS_STRUCTURE` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `12345678` | `CESKO_CESTOVNI_PAS_OK` |
| `1234567` | `CESKO_CESTOVNI_PAS_LENGTH` |
| `§2345678` | `CESKO_CESTOVNI_PAS_CHARACTERS` |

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
2. the code in `src/cesko_cestovni_pas.c`, and the Rust twin's;
3. the Doxygen comments and the README;
4. the tests, including the worked examples table above.

## References

- [Czech passport](https://en.wikipedia.org/wiki/Czech_passport)
- Lily Design System `cesko-cestovni-pas-input` and `cesko-cestovni-pas-view` component documentation.
