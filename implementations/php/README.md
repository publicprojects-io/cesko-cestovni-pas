# cesko-cestovni-pas-with-php

Validate the **Czech Passport Number** of **Czech Republic** — Cestovní pas (Česko) — in PHP.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The PHP twin of the Rust crate [`cesko-cestovni-pas`](https://github.com/publicprojects-io/cesko-cestovni-pas/tree/main/implementations/rust): same rules, same results.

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
composer require publicprojects/cesko-cestovni-pas-with-php
```

The package needs PHP 8.1 or later and no extension beyond the core. Its namespace is `PublicProjects\CeskoCestovniPas`, so it can be used alongside the other identifier packages of this family.

## Quick start

```php
use PublicProjects\CeskoCestovniPas\CeskoCestovniPas;

// A well-formed value passes.
CeskoCestovniPas::validate('12345678'); // null
CeskoCestovniPas::isValid('12345678'); // true

// A malformed value fails with the rule it broke.
CeskoCestovniPas::validate('§2345678'); // ErrorKind::Characters
```

## Tutorial

### 1. Validate what the user typed

```php
use PublicProjects\CeskoCestovniPas\CeskoCestovniPas;

$typed = '12345678';
if (CeskoCestovniPas::validate($typed) === null) {
    // Accept the value.
    echo "accepted\n";
}

// Prints:
// accepted
```

### 2. Tell the user what is wrong

```php
use PublicProjects\CeskoCestovniPas\CeskoCestovniPas;
use PublicProjects\CeskoCestovniPas\ErrorKind;

$message = fn (ErrorKind $error): string => match ($error) {
    ErrorKind::Characters => 'This number contains characters that are not allowed.',
    ErrorKind::Length => 'This number has the wrong number of characters.',
    ErrorKind::Checksum => 'This number looks mistyped: its check digit does not match.',
    ErrorKind::Date => 'The date of birth in this number is not a real date.',
    ErrorKind::Structure => 'This number does not follow the issuing rules.',
};

$error = CeskoCestovniPas::validate('§2345678');
if ($error !== null) {
    echo $message($error), "\n";
}

// Prints:
// This number contains characters that are not allowed.
```

### 3. Keep the validated value

```php
use PublicProjects\CeskoCestovniPas\CeskoCestovniPas;

$id = CeskoCestovniPas::parse('12345678');
echo $id, "\n";
echo 'stored ', strlen($id->value()), " characters\n";

// Prints:
// 12345678
// stored 8 characters
```

### 4. Normalize before storing

```php
use PublicProjects\CeskoCestovniPas\CeskoCestovniPas;

echo CeskoCestovniPas::compact('12345678'), "\n";

// Prints:
// 12345678
```

### 5. Check many values at once

```php
use PublicProjects\CeskoCestovniPas\CeskoCestovniPas;

$inputs = ['12345678', '§2345678', ''];
$accepted = array_values(array_filter($inputs, CeskoCestovniPas::isValid(...)));
$problems = count($inputs) - count($accepted);
echo count($accepted), ' ', $problems, "\n";

// Prints:
// 1 2
```

### 6. Catch an invalid value

```php
use PublicProjects\CeskoCestovniPas\CeskoCestovniPas;
use PublicProjects\CeskoCestovniPas\IdentifierException;

try {
    CeskoCestovniPas::parse('§2345678');
} catch (IdentifierException $e) {
    echo $e->kind()->name, "\n";
    echo $e->getMessage(), "\n";
}
echo CeskoCestovniPas::tryParse('§2345678') === null ? 'null' : 'parsed', "\n";

// Prints:
// Characters
// characters that cannot appear in this identifier
// null
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `12345678` | `null` |
| `1234567` | `ErrorKind::Length` |
| `§2345678` | `ErrorKind::Characters` |

## Format

usually 8 digits, sometimes longer, issued by the Ministry of the Interior.

## Validation rules

Eight digits, or nine for some newer documents. No check digit is published, so only the characters and the length are checked.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind::Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§2345678` |
| `ErrorKind::Length` | too few or too many characters once separators are removed | `1234567` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `CeskoCestovniPas::validate(string $value): ?ErrorKind` | Check a value; on failure, name the rule it broke. |
| `CeskoCestovniPas::isValid(string $value): bool` | Check a value when only yes or no matters. |
| `CeskoCestovniPas::compact(string $value): string` | The normalized form that is validated and stored. |
| `CeskoCestovniPas` | A validated value: `parse` (throws), `tryParse` (returns `null`), `value`, `__toString`, `equals`, `jsonSerialize`. |
| `ErrorKind` | A string-backed enum: `Characters`, `Length`, `Checksum`, `Date`, `Structure`; `description()` gives a fixed description. |
| `IdentifierException` | Thrown by `parse`; `kind()` names the rule. Extends `InvalidArgumentException`. |

Every method takes a `string` under `declare(strict_types=1)`; a non-string is a `TypeError`, not invalid data. Full documentation is in the PHPDoc comments.

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the PHPDoc and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** `declare(strict_types=1)` in every file; checked by PHPStan at its highest level; the class is final and immutable.
- **Bytes, like Rust.** PHP strings are bytes, as Rust's are, so the validator reads them byte by byte with ASCII-only tests; no `mbstring` needed.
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
composer install
vendor/bin/phpunit   # unit tests, worked examples and the README examples
```

## References

- [Czech passport](https://en.wikipedia.org/wiki/Czech_passport)
- [Specification](spec/index.md)
- Lily Design System `cesko-cestovni-pas-input` and `cesko-cestovni-pas-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
