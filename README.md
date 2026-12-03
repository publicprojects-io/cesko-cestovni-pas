# Czech Passport Number (Czech Republic)

Validate the **Czech Passport Number** of **Czech Republic** — Cestovní pas (Česko) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Czech Republic (Česko), ISO 3166 code `CZ` |
| Identifier | Czech Passport Number |
| Native name | Cestovní pas |
| Example | `12345678` (compact form `12345678`) |
| Check digit | none published; format rules only |
| Error kinds reported | `Characters`, `Length` |

Usually an eight-digit number (sometimes longer) printed on the data page of the biometric Czech passport issued by the Ministry of the Interior.

**Where to find it:** Czech passport (cestovní pas) issued by the Ministry of the Interior of the Czech Republic.

## Format and validation rules

**Format:** usually 8 digits, sometimes longer, issued by the Ministry of the Interior.

**Rules:** Eight digits, or nine for some newer documents. No check digit is published, so only the characters and the length are checked.

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/cesko-cestovni-pas-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/cesko-cestovni-pas-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/cesko-cestovni-pas-with-specifications/test-vectors.json)
- [Czech passport](https://en.wikipedia.org/wiki/Czech_passport)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`cesko-cestovni-pas-c`](cesko-cestovni-pas-c/) | [README](cesko-cestovni-pas-c/README.md) | [spec](cesko-cestovni-pas-c/spec/index.md) |
| C++ | [`cesko-cestovni-pas-cpp`](cesko-cestovni-pas-cpp/) | [README](cesko-cestovni-pas-cpp/README.md) | [spec](cesko-cestovni-pas-cpp/spec/index.md) |
| C# | [`cesko-cestovni-pas-csharp`](cesko-cestovni-pas-csharp/) | [README](cesko-cestovni-pas-csharp/README.md) | [spec](cesko-cestovni-pas-csharp/spec/index.md) |
| Elixir | [`cesko-cestovni-pas-elixir`](cesko-cestovni-pas-elixir/) | [README](cesko-cestovni-pas-elixir/README.md) | [spec](cesko-cestovni-pas-elixir/spec/index.md) |
| Go | [`cesko-cestovni-pas-go`](cesko-cestovni-pas-go/) | [README](cesko-cestovni-pas-go/README.md) | [spec](cesko-cestovni-pas-go/spec/index.md) |
| Java | [`cesko-cestovni-pas-java`](cesko-cestovni-pas-java/) | [README](cesko-cestovni-pas-java/README.md) | [spec](cesko-cestovni-pas-java/spec/index.md) |
| JavaScript | [`cesko-cestovni-pas-javascript`](cesko-cestovni-pas-javascript/) | [README](cesko-cestovni-pas-javascript/README.md) | [spec](cesko-cestovni-pas-javascript/spec/index.md) |
| Kotlin | [`cesko-cestovni-pas-kotlin`](cesko-cestovni-pas-kotlin/) | [README](cesko-cestovni-pas-kotlin/README.md) | [spec](cesko-cestovni-pas-kotlin/spec/index.md) |
| PHP | [`cesko-cestovni-pas-php`](cesko-cestovni-pas-php/) | [README](cesko-cestovni-pas-php/README.md) | [spec](cesko-cestovni-pas-php/spec/index.md) |
| Python | [`cesko-cestovni-pas-python`](cesko-cestovni-pas-python/) | [README](cesko-cestovni-pas-python/README.md) | [spec](cesko-cestovni-pas-python/spec/index.md) |
| Ruby | [`cesko-cestovni-pas-ruby`](cesko-cestovni-pas-ruby/) | [README](cesko-cestovni-pas-ruby/README.md) | [spec](cesko-cestovni-pas-ruby/spec/index.md) |
| Rust | [`cesko-cestovni-pas-rust`](cesko-cestovni-pas-rust/) | [README](cesko-cestovni-pas-rust/README.md) | [spec](cesko-cestovni-pas-rust/spec/index.md) |
| Swift | [`cesko-cestovni-pas-swift`](cesko-cestovni-pas-swift/) | [README](cesko-cestovni-pas-swift/README.md) | [spec](cesko-cestovni-pas-swift/spec/index.md) |
| TypeScript | [`cesko-cestovni-pas-typescript`](cesko-cestovni-pas-typescript/) | [README](cesko-cestovni-pas-typescript/README.md) | [spec](cesko-cestovni-pas-typescript/spec/index.md) |
| Zig | [`cesko-cestovni-pas-zig`](cesko-cestovni-pas-zig/) | [README](cesko-cestovni-pas-zig/README.md) | [spec](cesko-cestovni-pas-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
