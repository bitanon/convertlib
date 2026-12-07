# Prove correctness: notes for convertlib

Read with the shared `prove-correctness` skill
(<https://github.com/bitanon/agent-skills/blob/main/skills/prove-correctness/SKILL.md>,
or `../agent-skills/skills/prove-correctness/SKILL.md`). These notes add only
what it cannot know, and win where the two disagree.

- **References:** the spec linked in the codec's dartdoc; `dart:convert`;
  the dev dependencies `base_codecs`, `base32`, `base_x`, `convert`, `hex`,
  `multibase` and `pointycastle`.
- **Where tests live:** `test/<codec>_test.dart` with its six groups (see
  `AGENTS.md`), differential and regression checks in
  `test/differential_test.dart`, the multi-seed fuzz in
  `.claude/preflight-notes.md`.
- **Alphabets:** encode each of the 32 or 64 values and compare with the
  alphabet string in README.md; the tables come from
  `tool/alphabet_maker.dart`, never by hand.
- **Masks:** test both ends of every range and a value whose payload bits
  are zero where a flag bit is one (0x80, 0x100, 0x800, 0x10000).
