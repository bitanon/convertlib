# Release: notes for convertlib

Read with the shared `release` skill
(<https://github.com/bitanon/agent-skills/blob/main/plugins/dart/skills/release/SKILL.md>,
or `../agent-skills/plugins/dart/skills/release/SKILL.md`). These notes win
where the two disagree.

- **Branch:** `main`. **Package:** `convertlib`.
- **Upstream:** none (zero dependencies).
- **Preflight** includes the fuzz gate.
- **Version:** major also for changed codec output, *even an RFC fix*;
  minor for a new codec or alphabet. `v3.1.1` had a tag, pubspec and
  CHANGELOG mismatch, never published, and was re-released as 3.1.2.
- **CHANGELOG style:** the `commit-and-changelog` skill.
- **Downstream:** hashlib (`../hashlib`, branch `main`). Add a 📦
  **Dependencies** bullet, `` Bump `convertlib` to `^X.Y.Z`. ``, under its
  `# _next_`.
