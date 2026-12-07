# Bug fix: notes for convertlib

Read with the shared `bug-fix` skill
(<https://github.com/bitanon/agent-skills/blob/main/skills/bug-fix/SKILL.md>,
or `../agent-skills/skills/bug-fix/SKILL.md`). These notes add only what it
cannot know, and win where the two disagree.

- **Regression tests** go in `test/differential_test.dart`.
- **References,** in this order: the spec linked in the code's dartdoc,
  `dart:convert`, then `base_codecs` and `base32`, then the existing
  known-answer tests and the CHANGELOG history (Base-8 changed on purpose
  in 2.6.0).
- **Test the mask.** For bit manipulation, test both ends of every range
  and a value whose payload bits are zero where a flag bit is one (0x80,
  0x100, 0x800, 0x10000): U+00A9 hid a missing `& 0x3F` that U+0100
  exposed.
- **Wide inputs are plain `List<int>`:** a `Uint8List` clips them to
  0..255. Use `randomCodePoints()` from `test/utils.dart` for code points.
