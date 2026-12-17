# cesko-cestovni-pas-with-c

Validate the **Czech Passport Number** of **Czech Republic** — Cestovní pas (Česko) — in C.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C twin of the Rust crate [`cesko-cestovni-pas`](https://github.com/publicprojects-io/cesko-cestovni-pas/tree/main/implementations/rust): same rules, same results.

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

Copy `include/cesko_cestovni_pas.h` and `src/cesko_cestovni_pas.c` into your project, or build the static library:

```sh
make            # build/libcesko_cestovni_pas.a
make test       # unit tests, worked examples, README examples, and a sanitizer run
```

or with CMake:

```sh
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```

The library needs a C11 compiler and nothing else: no allocation in the common case, no global state, no locale. Include it as `#include "cesko_cestovni_pas.h"`.

## Quick start

```c
#include "cesko_cestovni_pas.h"

/* A well-formed value passes. */
cesko_cestovni_pas_validate("12345678"); /* CESKO_CESTOVNI_PAS_OK */
cesko_cestovni_pas_is_valid("12345678"); /* true */

/* A malformed value fails with the rule it broke. */
cesko_cestovni_pas_validate("§2345678"); /* CESKO_CESTOVNI_PAS_CHARACTERS */
```

## Tutorial

### 1. Validate what the user typed

```c
#include <assert.h>
#include "cesko_cestovni_pas.h"

void example_validate(void) {
    const char *typed = "12345678";
    if (cesko_cestovni_pas_validate(typed) == CESKO_CESTOVNI_PAS_OK) {
        /* Accept the value. */
    }
    assert(cesko_cestovni_pas_is_valid(typed));
}
```

### 2. Tell the user what is wrong

```c
#include <assert.h>
#include <string.h>
#include "cesko_cestovni_pas.h"

static const char *message(cesko_cestovni_pas_result result) {
    switch (result) {
    case CESKO_CESTOVNI_PAS_OK:
        return "";
    case CESKO_CESTOVNI_PAS_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case CESKO_CESTOVNI_PAS_LENGTH:
        return "This number has the wrong number of characters.";
    case CESKO_CESTOVNI_PAS_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case CESKO_CESTOVNI_PAS_DATE:
        return "The date of birth in this number is not a real date.";
    case CESKO_CESTOVNI_PAS_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(cesko_cestovni_pas_validate("§2345678")), "This number contains characters that are not allowed.") == 0);
}
```

### 3. Keep the validated value

```c
#include <assert.h>
#include <string.h>
#include "cesko_cestovni_pas.h"

void example_parse(void) {
    cesko_cestovni_pas_value id;
    if (cesko_cestovni_pas_parse("12345678", &id) == CESKO_CESTOVNI_PAS_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "12345678") == 0);
    }
}
```

### 4. Normalize before storing

```c
#include <assert.h>
#include <string.h>
#include "cesko_cestovni_pas.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = cesko_cestovni_pas_compact("12345678", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "12345678") == 0);
}
```

### 5. Check many values at once

```c
#include <assert.h>
#include "cesko_cestovni_pas.h"

void example_many(void) {
    const char *inputs[] = {"12345678", "§2345678", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (cesko_cestovni_pas_is_valid(inputs[i])) {
            accepted++;
        } else {
            problems++;
        }
    }
    assert(accepted == 1 && problems == 2);
}
```

### 6. Describe an invalid value

```c
#include <assert.h>
#include <string.h>
#include "cesko_cestovni_pas.h"

void example_describe(void) {
    cesko_cestovni_pas_result result = cesko_cestovni_pas_validate("§2345678");
    assert(result == CESKO_CESTOVNI_PAS_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(cesko_cestovni_pas_describe(result), "characters that cannot appear in this identifier") == 0);
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `12345678` | `CESKO_CESTOVNI_PAS_OK` |
| `1234567` | `CESKO_CESTOVNI_PAS_LENGTH` |
| `§2345678` | `CESKO_CESTOVNI_PAS_CHARACTERS` |

## Format

usually 8 digits, sometimes longer, issued by the Ministry of the Interior.

## Validation rules

Eight digits, or nine for some newer documents. No check digit is published, so only the characters and the length are checked.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `CESKO_CESTOVNI_PAS_CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§2345678` |
| `CESKO_CESTOVNI_PAS_LENGTH` | too few or too many characters once separators are removed | `1234567` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `cesko_cestovni_pas_result cesko_cestovni_pas_validate(const char *value)` | Check a value: `CESKO_CESTOVNI_PAS_OK`, or the kind of the first rule it broke. |
| `bool cesko_cestovni_pas_is_valid(const char *value)` | Check a value when only yes or no matters. |
| `size_t cesko_cestovni_pas_compact(const char *value, char *out, size_t out_size)` | Write the normalized form that is validated and stored; returns the length it needs, like `snprintf`. |
| `cesko_cestovni_pas_validate_n`, `cesko_cestovni_pas_is_valid_n`, `cesko_cestovni_pas_compact_n` | The same, for a string given by pointer and length (which may hold NUL bytes). |
| `cesko_cestovni_pas_result cesko_cestovni_pas_parse(const char *value, cesko_cestovni_pas_value *out)` | Validate and keep the compact form in a `cesko_cestovni_pas_value`. |
| `const char *cesko_cestovni_pas_describe(cesko_cestovni_pas_result result)` | A short description of the rule, which never contains any part of the input. |
| `cesko_cestovni_pas_result` | `CESKO_CESTOVNI_PAS_OK` (0), `CESKO_CESTOVNI_PAS_CHARACTERS`, `CESKO_CESTOVNI_PAS_LENGTH`, `CESKO_CESTOVNI_PAS_CHECKSUM`, `CESKO_CESTOVNI_PAS_DATE`, `CESKO_CESTOVNI_PAS_STRUCTURE`. |

Every function is total over NUL-terminated strings, of any length and any bytes, and never reads or writes out of bounds. A `NULL` value is rejected as `CESKO_CESTOVNI_PAS_CHARACTERS` (and compacts to the empty string). Every public symbol starts with `cesko_cestovni_pas_` or `CESKO_CESTOVNI_PAS_`, so this library links together with the other libraries of its family. Full documentation is in the Doxygen comments of `include/cesko_cestovni_pas.h`.

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the Doxygen comments and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Built with `-std=c11 -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion`, and tested under AddressSanitizer and UndefinedBehaviorSanitizer; byte-level ASCII tests, as the Rust crate's.
- **No allocation in the common case.** The compact form is built in a 256-byte stack buffer; only a compact form longer than that (far beyond any identifier) is built on the heap, so even a very long string gets exactly the Rust crate's answer.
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
make test    # unit tests, worked examples, README examples, sanitizer run
make clean
```

## References

- [Czech passport](https://en.wikipedia.org/wiki/Czech_passport)
- [Specification](spec/index.md)
- Lily Design System `cesko-cestovni-pas-input` and `cesko-cestovni-pas-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
