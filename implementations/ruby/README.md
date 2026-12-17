# cesko-cestovni-pas-with-ruby

Validate the **Czech Passport Number** of **Czech Republic** — Cestovní pas (Česko) — in Ruby.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Ruby twin of the Rust crate [`cesko-cestovni-pas`](https://github.com/publicprojects-io/cesko-cestovni-pas/tree/main/implementations/rust): same rules, same results.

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
gem install publicprojects-cesko-cestovni-pas
```

Or in a Gemfile:

```ruby
gem "publicprojects-cesko-cestovni-pas"
```

The gem needs Ruby 3.0 or later and has no dependencies. Load it with `require "publicprojects/cesko_cestovni_pas"`; everything lives in the module `PublicProjects::CeskoCestovniPas`, so gems of this family can be loaded together.

## Quick start

```ruby
require "publicprojects/cesko_cestovni_pas"

# A well-formed value passes.
PublicProjects::CeskoCestovniPas.validate("12345678") # => nil
PublicProjects::CeskoCestovniPas.valid?("12345678") # => true

# A malformed value fails with the rule it broke.
PublicProjects::CeskoCestovniPas.validate("§2345678") # => :characters
```

## Tutorial

### 1. Validate what the user typed

```ruby
require "publicprojects/cesko_cestovni_pas"

typed = "12345678"
PublicProjects::CeskoCestovniPas.validate(typed) # => nil
PublicProjects::CeskoCestovniPas.valid?(typed) # => true
```

### 2. Tell the user what is wrong

```ruby
require "publicprojects/cesko_cestovni_pas"

messages = {
  characters: "This number contains characters that are not allowed.",
  length: "This number has the wrong number of characters.",
  checksum: "This number looks mistyped: its check digit does not match.",
  date: "The date of birth in this number is not a real date.",
  structure: "This number does not follow the issuing rules."
}

error = PublicProjects::CeskoCestovniPas.validate("§2345678")
error # => :characters
messages.fetch(error) # => "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```ruby
require "publicprojects/cesko_cestovni_pas"

number = PublicProjects::CeskoCestovniPas::Identifier.parse("12345678")
number.value # => "12345678"
number.to_s # => "12345678"
"stored #{number.value.length} characters" # => "stored 8 characters"
```

### 4. Normalize before storing

```ruby
require "publicprojects/cesko_cestovni_pas"

PublicProjects::CeskoCestovniPas.compact("12345678") # => "12345678"
```

### 5. Check many values at once

```ruby
require "publicprojects/cesko_cestovni_pas"

inputs = ["12345678", "§2345678", ""]
inputs.select { |value| PublicProjects::CeskoCestovniPas.valid?(value) } # => ["12345678"]
inputs.count { |value| PublicProjects::CeskoCestovniPas.validate(value) } # => 2
```

### 6. Catch an invalid value

```ruby
require "publicprojects/cesko_cestovni_pas"

error =
  begin
    PublicProjects::CeskoCestovniPas::Identifier.parse("§2345678")
  rescue PublicProjects::CeskoCestovniPas::Error => e
    e
  end
error.kind # => :characters
error.message # => "characters that cannot appear in this identifier"
PublicProjects::CeskoCestovniPas.describe(:characters) # => "characters that cannot appear in this identifier"

PublicProjects::CeskoCestovniPas::Identifier.try_parse("§2345678") # => nil
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `12345678` | `nil` |
| `1234567` | `:length` |
| `§2345678` | `:characters` |

## Format

usually 8 digits, sometimes longer, issued by the Ministry of the Interior.

## Validation rules

Eight digits, or nine for some newer documents. No check digit is published, so only the characters and the length are checked.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§2345678` |
| `:length` | too few or too many characters once separators are removed | `1234567` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PublicProjects::CeskoCestovniPas.validate(value) -> Symbol or nil` | Check a value; on failure, name the rule it broke. |
| `PublicProjects::CeskoCestovniPas.valid?(value) -> true or false` | Check a value when only yes or no matters. |
| `PublicProjects::CeskoCestovniPas.compact(value) -> String` | The normalized form that is validated and stored. |
| `PublicProjects::CeskoCestovniPas.describe(kind) -> String` | A fixed description of an error kind. |
| `PublicProjects::CeskoCestovniPas::Identifier` | A validated, frozen value: `.parse(value)` or `.new(value)` (raise `Error`), `.try_parse(value)` (returns `nil`), `#value`, `#to_s`; `==`, `eql?`, `hash` and `<=>` use the compact form. |
| `PublicProjects::CeskoCestovniPas::Error` | Raised by `parse`; `#kind` names the rule (`:characters`, `:length`, `:checksum`, `:date`, `:structure`). Subclass of `ArgumentError`. |
| `PublicProjects::CeskoCestovniPas::KINDS` | The five error kinds, in order. |

A value that is not a `String` is a programming error, not invalid data: every function raises `TypeError` for it. Input is read as UTF-8: a string in another encoding is converted, and invalid bytes never raise (they are reported as `:characters` like any other character outside the scheme). Full documentation is in the YARD comments (`yard doc`).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the YARD documentation comments and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Warning-free under `ruby -w`; frozen string literals; ASCII-only character tests (explicit ranges such as `[0-9]`, never `[[:digit:]]`, which accepts other scripts), as the Rust crate's byte tests.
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
rake test               # unit tests, worked examples and the README examples
ruby -wc lib/**/*.rb     # syntax and warnings
gem build *.gemspec
```

## References

- [Czech passport](https://en.wikipedia.org/wiki/Czech_passport)
- [Specification](spec/index.md)
- Lily Design System `cesko-cestovni-pas-input` and `cesko-cestovni-pas-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
