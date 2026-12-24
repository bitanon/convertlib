# Testing: notes for convertlib

Read with the shared `testing` skill
(<https://github.com/bitanon/agent-skills/blob/main/plugins/dart/skills/testing/SKILL.md>,
or `../agent-skills/plugins/dart/skills/testing/SKILL.md`). These notes add only
what it cannot know, and win where the two disagree.

## Layout

The skill's layout, with these folders:

```text
test/
  <codec>_test.dart     one per codec: known answers, alphabet, round trip,
                        paths agree, rejection (see AGENTS.md "Tests")
  <feature>_test.dart   cross-codec features: chunked, encode_to_bytes,
                        try_from, bytes_collector, constant_time, crypt*
  core/                 the bit machinery of lib/src/core/
  compare/              each codec against outside references; fuzz.dart
                        holds the seed and rounds the fuzz gate rewrites
  fixtures/             long vector tables, <codec>_vectors.dart
  utils.dart            randomBytes, randomCodePoints, randomNumbers,
                        inputTypes, expectInputTypesAgree
```

- **Regression tests** for a codec go in its file; ones whose expected value
  comes from a reference package go in `compare/`.

## Specifics

- **References,** in this order: the spec linked in the codec's dartdoc,
  `dart:convert`, then the dev dependencies (`base_codecs`, `base32`,
  `base_x`, `convert`, `hex`, `multibase`, `pointycastle`, `unorm_dart`), then the
  existing known-answer tests and the CHANGELOG history (Base-8 changed on
  purpose in 2.6.0).
- **Alphabets:** encode each of the 32 or 64 values and compare with the
  alphabet string in README.md; the tables come from
  `tool/alphabet_maker.dart`, never by hand.
- **Test the mask.** For bit manipulation, test both ends of every range
  and a value whose payload bits are zero where a flag bit is one (0x80,
  0x100, 0x800, 0x10000): U+00A9 hid a missing `& 0x3F` that U+0100
  exposed.
- **Code points** for wide inputs come from `randomCodePoints()` in
  `test/utils.dart`.
