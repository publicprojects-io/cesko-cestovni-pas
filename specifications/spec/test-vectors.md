---
title: "Test vectors: Czech Passport Number (Czech Republic)"
identifier: cesko-cestovni-pas
version: 0.1.1
status: accepted
---

# Test vectors: Czech Passport Number (Czech Republic)

Every row is a test that an implementation MUST pass ([REQ-30](requirements.md#req-30),
[REQ-31](requirements.md#req-31)). The same vectors are in
[test-vectors.json](../test-vectors.json). Each comes from the reference implementation's
documentation and tests and is checked against it. Inputs are shown in backticks;
"(empty string)" is the empty string, and `\|` stands for a vertical bar.

## Worked examples

`Expected` is `Ok` (valid) or the error kind `validate(input)` reports. `Compact form` is
`compact(input)`.

| ID | Input | Expected | Compact form |
|---|---|---|---|
| <a id="tv-1"></a>TV-1 | `12345678` | `Ok` | `12345678` |
| <a id="tv-2"></a>TV-2 | `1234567` | `Length` | `1234567` |
| <a id="tv-3"></a>TV-3 | `§2345678` | `Characters` | `§2345678` |

## Compact examples

| ID | Input | `compact(input)` |
|---|---|---|
| <a id="cv-1"></a>CV-1 | `12345678` | `12345678` |
