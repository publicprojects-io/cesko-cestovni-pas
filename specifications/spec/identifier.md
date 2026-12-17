---
title: "Identifier: Czech Passport Number (Czech Republic)"
identifier: cesko-cestovni-pas
version: 0.1.1
status: accepted
---

# Identifier: Czech Passport Number (Czech Republic)

| | |
|---|---|
| Country | Czech Republic |
| Country (native) | Česko |
| ISO 3166 code | `CZ` |
| Identifier | Czech Passport Number |
| Native name | Cestovní pas |
| Check digit | none published; format rules only |
| Error kinds reported | `Characters`, `Length` |

## Description

Usually an eight-digit number (sometimes longer) printed on the data page of the biometric Czech passport issued by the Ministry of the Interior.

## Where it is found

Czech passport (cestovní pas) issued by the Ministry of the Interior of the Czech Republic.

## Validation is not verification

A value that passes `validate` is well formed. Only the issuing authority can say whether it was
issued, whether it is current, and to whom it belongs.

## References

- [Czech passport](https://en.wikipedia.org/wiki/Czech_passport)
- Lily Design System `cesko-cestovni-pas-input` and `cesko-cestovni-pas-view` components, whose documented format
  and validator the family follows.
- The reference implementation, the Rust crate [`cesko-cestovni-pas`](https://github.com/publicprojects-io/cesko-cestovni-pas/tree/main/implementations/rust).
