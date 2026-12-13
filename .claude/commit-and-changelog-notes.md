# Commit and CHANGELOG: notes for convertlib

Read with the shared `commit-and-changelog` skill
(<https://github.com/bitanon/agent-skills/blob/main/plugins/dart/skills/commit-and-changelog/SKILL.md>,
or `../agent-skills/plugins/dart/skills/commit-and-changelog/SKILL.md`), which
sets the CHANGELOG shape for every repository. These notes add only what it
cannot know.

- **Breaking:** changed codec output, even an RFC fix. Say which inputs
  now encode or decode differently.
- **Improvements:** a changed error text. It is not output; show the old
  and the new message.
