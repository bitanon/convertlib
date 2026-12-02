---
name: release
description: Release convertlib: version, CHANGELOG, Version X.Y.Z commit, tag, CI watch, pub.dev check, then the hashlib constraint bump. Use when asked to release, publish, ship, cut a version, or tag.
argument-hint: "[X.Y.Z | patch | minor | major]"
---

# Release: tag-driven publish to pub.dev

Pushing tag `vX.Y.Z` runs `.github/workflows/release.yml`:

1. checks that the tag equals `pubspec.yaml`'s version;
2. runs `test.yml` with `release: true` (adds the beta SDK and
   `pana --exit-code-threshold 0` to the usual matrix);
3. publishes to pub.dev via OIDC;
4. creates a GitHub release whose notes are the **top CHANGELOG section**.

Your job: make tag, pubspec and CHANGELOG agree, and push nothing CI will
reject.

## Hard rules

- **The owner picks the version.** Propose one with a reason and wait.
- **Tag, `version:` and the top `# X.Y.Z` heading are identical, on one
  commit.** `v3.1.1` broke this, never published, and was re-released as
  3.1.2.
- **Never move, reuse or delete a tag.** A botched release gets a new patch
  version.
- **Never run `dart pub publish`** (only `--dry-run`); CI publishes.
- **Commit, push and tag only on the owner's go-ahead in the current
  message.** Ask once, covering commit + push + tag together.
- Release only from a clean `master` that is in sync with `origin/master`.

## Steps

1. **Preflight** (`preflight` skill, including the fuzz and publish dry-run
   gates). Everything green.
2. **Propose the version.** Read what changed since the last tag:
   ```sh
   last=$(git describe --tags --abbrev=0)
   git log --oneline $last..HEAD
   git diff --stat $last..HEAD -- lib/
   ```
   - **major:** a removed or renamed public symbol, changed codec output, or an
     SDK floor change;
   - **minor:** a new codec, alphabet, public method, class or parameter;
   - **patch:** a fix with unchanged output, docs, or perf.
3. **CHANGELOG:** rename `# _next_` to `# X.Y.Z`. If there is no `# _next_`,
   write the section from the log above. House style: `-` bullets, backticked
   identifiers, `**Breaking Changes**:` first, renames as `` `old` -> `new` ``.
   Readers see it verbatim as the release notes.
4. **`pubspec.yaml`:** `version: X.Y.Z`. Update the README install snippet.
5. **Verify and commit:**
   ```sh
   grep '^version:' pubspec.yaml; head -1 CHANGELOG.md   # both say X.Y.Z
   git add CHANGELOG.md pubspec.yaml README.md
   git commit -m "Version X.Y.Z"
   ```
6. **Push and wait for green** before tagging, so a CI failure costs a fix
   commit instead of a burned version:
   ```sh
   git push origin master
   gh run watch "$(gh run list --workflow=test.yml --branch master --limit 1 --json databaseId -q '.[0].databaseId')" --exit-status
   ```
7. **Tag and watch the release:**
   ```sh
   git tag vX.Y.Z && git push origin vX.Y.Z
   gh run watch "$(gh run list --workflow=release.yml --limit 1 --json databaseId -q '.[0].databaseId')" --exit-status
   ```
   - Fails **before** publish → fix on `master` and release a new patch
     version. Don't re-tag.
   - Fails **after** publish → the release is live; fix the leftover (e.g. the
     GitHub release) and say so.
8. **Verify pub.dev** (can take a few minutes):
   ```sh
   curl -s https://pub.dev/api/packages/convertlib | python -c "import json,sys; print(json.load(sys.stdin)['latest']['version'])"
   ```
9. **Bump the dependent package.** In the hashlib checkout (usually
   `../hashlib`; locate it, don't assume):
   - set `convertlib: ^X.Y.Z` in `pubspec.yaml`, run `dart pub get`;
   - run hashlib's `preflight` (vm and node at least);
   - add `- Update \`convertlib\` dependency to X.Y.Z` under hashlib's
     `# _next_` (create it if missing);
   - leave hashlib's own version alone: releasing hashlib is its own `release`
     run, on the owner's request;
   - commit (`Bump \`convertlib\` to \`^X.Y.Z\``) only with the owner's
     go-ahead.

## Report

Released version, both workflow run URLs and statuses, the pub.dev latest
version, and the hashlib bump (done, uncommitted, or why it was skipped).
