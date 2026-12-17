# cesko-cestovni-pas-with-python

Validate the **Czech Passport Number** of **Czech Republic** — Cestovní pas (Česko) — in Python.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Python twin of the Rust crate [`cesko-cestovni-pas`](https://github.com/publicprojects-io/cesko-cestovni-pas/tree/main/implementations/rust): same rules, same results.

## Introduction

Usually an eight-digit number (sometimes longer) printed on the data page of the biometric Czech passport issued by the Ministry of the Interior.

**Where to find it:** Czech passport (cestovní pas) issued by the Ministry of the Interior of the Czech Republic.

| | |
|---|---|
| Country | Czech Republic (Česko), ISO 3166 code `CZ` |
| Identifier | Czech Passport Number |
| Native name | Cestovní pas |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
pip install publicprojects-cesko-cestovni-pas
```

The package needs Python 3.10 or later and has no dependencies. Import it as `publicprojects_cesko_cestovni_pas`; it ships type information (`py.typed`), so mypy and other type checkers see its full API.

## Quick start

```python
from publicprojects_cesko_cestovni_pas import ErrorKind, is_valid, validate

# A well-formed value passes.
validate("12345678")  # None
is_valid("12345678")  # True

# A malformed value fails with the rule it broke.
validate("§2345678") is ErrorKind.CHARACTERS  # True
```

## Tutorial

### 1. Validate what the user typed

```python
from publicprojects_cesko_cestovni_pas import is_valid, validate

typed = "12345678"
if validate(typed) is None:
    # Accept the value.
    pass
assert is_valid(typed)
```

### 2. Tell the user what is wrong

```python
from publicprojects_cesko_cestovni_pas import ErrorKind, validate

messages = {
    ErrorKind.CHARACTERS: "This number contains characters that are not allowed.",
    ErrorKind.LENGTH: "This number has the wrong number of characters.",
    ErrorKind.CHECKSUM: "This number looks mistyped: its check digit does not match.",
    ErrorKind.DATE: "The date of birth in this number is not a real date.",
    ErrorKind.STRUCTURE: "This number does not follow the issuing rules.",
}

error = validate("§2345678")
assert error is not None
assert messages[error] == "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```python
from publicprojects_cesko_cestovni_pas import CeskoCestovniPas

number = CeskoCestovniPas.parse("12345678")
assert number.value == "12345678"
assert str(number) == "12345678"
assert f"stored {len(number.value)} characters" == "stored 8 characters"
```

### 4. Normalize before storing

```python
from publicprojects_cesko_cestovni_pas import compact

assert compact("12345678") == "12345678"
```

### 5. Check many values at once

```python
from publicprojects_cesko_cestovni_pas import is_valid, validate

inputs = ["12345678", "§2345678", ""]
accepted = [value for value in inputs if is_valid(value)]
assert accepted == ["12345678"]

problems = sum(1 for value in inputs if validate(value) is not None)
assert problems == 2
```

### 6. Catch an invalid value

```python
from publicprojects_cesko_cestovni_pas import CeskoCestovniPas, ErrorKind, IdentifierError

try:
    CeskoCestovniPas.parse("§2345678")
except IdentifierError as error:
    assert error.kind is ErrorKind.CHARACTERS
    assert str(error) == ErrorKind.CHARACTERS.description
else:
    raise AssertionError("expected IdentifierError")

assert CeskoCestovniPas.try_parse("§2345678") is None
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `12345678` | `None` |
| `1234567` | `ErrorKind.LENGTH` |
| `§2345678` | `ErrorKind.CHARACTERS` |

## Format

usually 8 digits, sometimes longer, issued by the Ministry of the Interior.

## Validation rules

Eight digits, or nine for some newer documents. No check digit is published, so only the characters and the length are checked.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§2345678` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `1234567` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(value: str) -> ErrorKind | None` | Check a value; on failure, name the rule it broke. |
| `is_valid(value: str) -> bool` | Check a value when only yes or no matters. |
| `compact(value: str) -> str` | The normalized form that is validated and stored. |
| `CeskoCestovniPas` | A validated, immutable value: `CeskoCestovniPas(value)` or `CeskoCestovniPas.parse(value)` (raise `IdentifierError`), `CeskoCestovniPas.try_parse(value)` (returns `None`), `.value`, `str()`; equality, hashing and ordering use the compact form. |
| `ErrorKind` | Enum `CHARACTERS`, `LENGTH`, `CHECKSUM`, `DATE`, `STRUCTURE`; `.description` gives a fixed description. |
| `IdentifierError` | Raised by `parse`; `.kind` names the rule. Subclass of `ValueError`. |

A value that is not a `str` is a programming error, not invalid data: every function raises `TypeError` for it. Full documentation is in the docstrings (`help(publicprojects_cesko_cestovni_pas)`).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the docstrings and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Fully typed (`mypy --strict`), `ruff` clean; ASCII-only character tests (never `str.isdigit`, which accepts other scripts), as the Rust crate's byte tests.
- **Same as Rust.** Results match the Rust crate `cesko-cestovni-pas` for every input.

## Privacy and security

A national identifier is personal data, and in many countries a sensitive one. Validate it where
it is entered; store it only where it is needed; keep it out of logs, URLs, analytics and error
messages. This package never logs, stores or transmits anything, and its errors carry no part
of the input.

## Limitations

- A valid value is well formed, not necessarily issued, current or belonging to the person who
  presents it. Only the issuing authority can confirm that.
- Only published rules are applied. This scheme publishes no check-digit algorithm, so format rules are all that can be checked.
- Rules follow the scheme as documented in the references below; issuing practice can change.

## Development

```sh
pytest                  # unit tests, worked examples and the README examples
mypy                    # strict type check of src and tests
ruff check && ruff format --check
```

## References

- [Czech passport](https://en.wikipedia.org/wiki/Czech_passport)
- [Specification](spec/index.md)
- Lily Design System `cesko-cestovni-pas-input` and `cesko-cestovni-pas-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
