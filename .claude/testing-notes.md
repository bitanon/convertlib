# Testing: notes for convertlib

Read with the shared `testing` skill
(<https://github.com/bitanon/agent-skills/blob/main/skills/testing/SKILL.md>,
or `../agent-skills/skills/testing/SKILL.md`). These notes add only what it
cannot know, and win where the two disagree.

- **References,** in this order: the spec linked in the codec's dartdoc,
  `dart:convert`, then the dev dependencies (`base_codecs`, `base32`,
  `base_x`, `convert`, `hex`, `multibase`, `pointycastle`), then the
  existing known-answer tests and the CHANGELOG history (Base-8 changed on
  purpose in 2.6.0).
- **Where tests live:** `test/<codec>_test.dart` with its six groups (see
  `AGENTS.md`), differential checks in `test/differential_test.dart`, the
  multi-seed fuzz in `.claude/preflight-notes.md`.
- **Alphabets:** encode each of the 32 or 64 values and compare with the
  alphabet string in README.md; the tables come from
  `tool/alphabet_maker.dart`, never by hand.
- **Test the mask.** For bit manipulation, test both ends of every range
  and a value whose payload bits are zero where a flag bit is one (0x80,
  0x100, 0x800, 0x10000): U+00A9 hid a missing `& 0x3F` that U+0100
  exposed.
- **Code points** for wide inputs come from `randomCodePoints()` in
  `test/utils.dart`.
