---
name: release
description: Cut a convertlib release end to end - version choice, CHANGELOG, pubspec bump, atomic release commit, vX.Y.Z tag, push, CI watch, pub.dev verification, and the follow-up dependency bump in the hashlib checkout (usually ../hashlib). Use when asked to release, publish, ship, cut a version, or tag. Prevents the tag/pubspec-mismatch failure that killed v3.1.1.
---

# Release: tag-driven publish to pub.dev

Pushing tag `vX.Y.Z` runs `release.yml`, which does these steps in order:

1. checks that the tag equals `pubspec.yaml`'s version;
2. runs `test.yml` with `release: true`: stable + 2.19 on 3 OS × vm/node, beta
   on Linux, wasm, integration, and pana at threshold 0;
3. publishes via OIDC;
4. creates a GitHub release whose notes are the **top CHANGELOG section**.

Your job is to make tag, pubspec and CHANGELOG agree, then push nothing CI
will reject. **Never run `dart pub publish` locally** (only `--dry-run`).

## Hard rules

- **The owner picks the version.** Propose one and wait for confirmation.
- **Tag, `version:` and the top `# X.Y.Z` heading are identical and on one
  commit.** `v3.1.1` broke this rule, never published, and was re-released as
  3.1.2.
- **Never move, reuse or delete a tag.** A botched release gets a new patch
  version.
- Release only from a clean `master`.
- **Commit, tag and push only on the owner's explicit go-ahead in the current
  message.** Ask once before tagging, covering commit + tag + push together.

## Steps

1. **Preflight** with the release-only gates (publish dry-run, pana). All
   gates must be green.
2. **Propose the version.** List what changed since the last tag:
   ```sh
   last=$(git describe --tags --abbrev=0)
   git log --oneline $last..HEAD
   git diff --stat $last..HEAD -- lib/
   ```
   - **major:** a removed or renamed public symbol, changed codec output, or an
     SDK floor change.
   - **minor:** a new codec, alphabet, public method, class or parameter.
   - **patch:** a fix with unchanged output, docs, or perf.

   Give a one-line justification, then **wait**.
3. **CHANGELOG:** rename `# _next_` to `# X.Y.Z` (create the section if
   missing). Use house style: `-` bullets, backticked identifiers, and
   `**Breaking Changes**` first with `` `old` -> `new` `` renames. Readers see
   this verbatim as the release notes.
4. **`pubspec.yaml`:** set `version: X.Y.Z`. Update the README install snippet
   if it shows a version.
5. **Commit and tag, after verifying:**
   ```sh
   grep '^version:' pubspec.yaml; head -1 CHANGELOG.md   # both say X.Y.Z
   git add CHANGELOG.md pubspec.yaml README.md
   git commit -m "Release X.Y.Z: <one-line summary>"
   git tag vX.Y.Z
   git push origin master vX.Y.Z
   ```
6. **Watch CI to completion:**
   ```sh
   gh run watch "$(gh run list --workflow=release.yml --limit 1 --json databaseId -q '.[0].databaseId')" --exit-status
   ```
   - It fails **before** publish → fix on master and release a new patch.
     Don't re-tag.
   - It fails **after** publish → the release is live. Fix the leftover
     (e.g. the GitHub release) and note it.
7. **Verify pub.dev:**
   ```sh
   curl -s https://pub.dev/api/packages/convertlib | python -c "import json,sys; print(json.load(sys.stdin)['latest']['version'])"
   ```
8. **Bump hashlib** (usually `../hashlib`; locate it, don't assume):
   - set `convertlib: ^X.Y.Z`;
   - bump hashlib's patch version and add its CHANGELOG entry;
   - run `dart pub get && dart test`;
   - commit in its style (`Bump version to A.B.C and update convertlib
     dependency to X.Y.Z`);
   - push only with the owner's go-ahead.

## Report

Released version, workflow run URL and status, the pub.dev latest version, and
the hashlib commit (or why it was skipped).
