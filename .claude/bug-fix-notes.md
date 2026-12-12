# Bug fix: notes for convertlib

Read with the shared `bug-fix` skill
(<https://github.com/bitanon/agent-skills/blob/main/plugins/dart/skills/bug-fix/SKILL.md>,
or `../agent-skills/plugins/dart/skills/bug-fix/SKILL.md`). These notes add only
what it cannot know, and win where the two disagree.

- **Regression tests** go in the codec's `test/<codec>_test.dart`, or in
  `test/compare/<codec>_test.dart` when the expected value comes from a
  reference package or a spec algorithm.
- **Test rules and references:** `.claude/testing-notes.md`.
