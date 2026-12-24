# AGENTS.md

Operating manual for AI coding agents in this repository (applies repo-wide).

`convertlib` is a **zero-dependency, pure Dart** codec library (the Base-N
family, Bech32, Punycode, percent and quoted-printable, UTF-8/16/32, BigInt,
multibase, PHC/crypt; README.md has the full list) published to pub.dev by
Sudipto Chandra (`bitanon/convertlib`). `hashlib` depends on it, and
`hashlib`'s `HashDigest` extends our `ByteCollector`. Priorities, in order:
**correctness, speed, a perfect pub.dev score**.

**The VM is the first priority for speed.** A change that makes the VM (AOT
and JIT) faster is wanted even when node (dart2js) or wasm get slower; web
builds must stay correct (node and wasm tests pass), but their speed comes
second. Only web-only code (a `_32bit` twin, an `_isJS` branch) is tuned for
the web.

## Commands

```sh
dart pub get                       # once per checkout
dart test                          # FULL suite: vm AND node (dart_test.yaml)
dart test -p vm                    # quick iteration
dart test -P wasm -j 2             # dart2wasm on Chrome; no other dart command meanwhile
dart format .                      # 80-col; CI fails on any diff
dart analyze --fatal-infos         # CI fails on ANY info
cd test_integration && dart pub get && dart run main.dart   # public-API smoke test
dart run tool/check_integration_api.dart  # test_integration uses every API element
sh scripts/globals.sh              # one-time: coverage/cobertura/junitreport/pana
sh scripts/coverage.sh             # coverage into coverage/ (gitignored)
dart run tool/check_coverage.dart  # fails, listing lines, unless lib/ is 100%
dart run benchmark/<file>.dart     # perf vs other packages (JIT)
dart run microbench benchmark/<file>.dart  # the same, compiled to a native exe
sh scripts/benchmark.sh            # regenerate BENCHMARK.md + README (see below)
dart run tool/sync_benchmark_readme.dart  # re-splice BENCHMARK.md into README
dart run benchmark/benchmark.dart --quick --filter='Base-64 /'  # one suite row, fast
dart run tool/alphabet_maker.dart  # alphabet tables (edit main(), run, paste)
dart run tool/nfc_tables.dart <folder>  # Unicode tables and test vectors of toNfc
```

No build step. `main` is the only branch. Every `scripts/*.sh` has a `.bat`
twin for Windows development. Keep both, and change them together.

**Benchmark numbers come from a reference machine only:** one of the owner's
machines. The last line of BENCHMARK.md, `> Measured on ...`, names the one
that made it. `sh scripts/benchmark.sh` and `scripts\benchmark.bat` each
regenerate BENCHMARK.md wholesale and re-embed it in README. Never commit
numbers from any other machine, and never mix runs in one file, or pick the
best of several runs per row: that favors whichever side got lucky. More
runs are pooled, never cherry-picked.

**Skills.** Use them instead of improvising. `new-codec` lives in
`.claude/skills/`; the rest are shared:

| Skill | Use when |
|---|---|
| `preflight` (shared: [`bitanon-dart:preflight`](https://github.com/bitanon/agent-skills/blob/main/plugins/dart/skills/preflight/SKILL.md)) | before any commit or "is this ready?": every CI gate, coverage, multi-seed fuzz |
| `bug-fix` (shared: [`bitanon-dart:bug-fix`](https://github.com/bitanon/agent-skills/blob/main/plugins/dart/skills/bug-fix/SKILL.md)) | any bug, wrong output or crash: repro, regression test that fails before, root cause, siblings |
| `testing` (shared: [`bitanon-dart:testing`](https://github.com/bitanon/agent-skills/blob/main/plugins/dart/skills/testing/SKILL.md)) | writing or fixing tests, every platform, closing coverage; a new algorithm, a large refactor, an audit or "is this correct?" |
| `security-audit` (shared: [`bitanon-dart:security-audit`](https://github.com/bitanon/agent-skills/blob/main/plugins/dart/skills/security-audit/SKILL.md)) | a security review or audit, "is this safe?", or new API that handles keys, nonces, secrets or untrusted input |
| `new-codec` | adding a codec or alphabet variant: all ten touch points |
| `optimize` (shared: [`bitanon-dart:optimize`](https://github.com/bitanon/agent-skills/blob/main/plugins/dart/skills/optimize/SKILL.md)) | before optimizing a hot loop: measured costs, tricks that paid off, traps |
| `benchmark` (shared: [`bitanon-dart:benchmark`](https://github.com/bitanon/agent-skills/blob/main/plugins/dart/skills/benchmark/SKILL.md)) | any speed-motivated change: before/after numbers + identical output; adding a benchmark |
| `release` (shared: [`bitanon-dart:release`](https://github.com/bitanon/agent-skills/blob/main/plugins/dart/skills/release/SKILL.md)) | version, CHANGELOG, tag, publish, then the hashlib bump |
| `commit-and-changelog` (shared: [`bitanon-dart:commit-and-changelog`](https://github.com/bitanon/agent-skills/blob/main/plugins/dart/skills/commit-and-changelog/SKILL.md)) | a change is done: split it into commits, CHANGELOG entry under `# _next_`, propose the titles |
| `integration` (shared: [`bitanon-dart:integration`](https://github.com/bitanon/agent-skills/blob/main/plugins/dart/skills/integration/SKILL.md)) | any public API change: call it from `test_integration/`, check API coverage |

Shared skills live in [bitanon/agent-skills](https://github.com/bitanon/agent-skills).
Claude Code loads them as the `bitanon-dart` plugin (enabled in
`.claude/settings.json`; once per clone run
`claude plugin install bitanon-dart@bitanon --scope project`). Other agents
read `plugins/dart/skills/<name>/SKILL.md` there, or in a sibling checkout at
`../agent-skills`. Each shared skill reads this repository's notes in
`.claude/<skill>-notes.md`, such as `.claude/optimize-notes.md`.

## Docs and screenshots

- `guides/`: user and contributor guides, beginner to advanced, indexed
  by `guides/README.md`; bitanon.dev builds a page from each. `doc/` is
  only dartdoc output. Every guide ends with an "[All guides](README.md) ·
  Next: ..." line in the index's order. A guide's code is run before it is
  written down, and its outputs are the ones printed.
- `dartdoc_options.yaml` makes seven guides the pages of the API's
  categories (Byte encodings, Text encodings, Addresses and identifiers,
  Password hashes, Codecs by name, Bytes and words, Building blocks). Every
  public top-level element ends its doc comment with a `{@category ...}`
  line: give a new one the category of its file's neighbors, and update
  the guide when it changes what the guide says.
- `screenshots/`: the images pub.dev shows (`screenshots:` in
  `pubspec.yaml`), captured from real output with a transparent page, for
  light and dark themes: `showcase.png`, the output of
  `example/showcase_example.dart` that the README shows too, and
  `benchmark.png`, an excerpt of BENCHMARK.md's Encoding table. Capture
  them again when that output or BENCHMARK.md changes.
- `brand/`: the logo, its small and light-page versions, and `social.png`,
  the preview picture of links to the repository (uploaded by hand in the
  repository settings). `brand/README.md` says which file is for what. The
  README shows `brand/icon.png` by its full URL, since pub.dev needs one,
  and it is the first of the pubspec's `screenshots:`, the thumbnail pub.dev
  shows.

## Architecture

Three layers; put new code in the right one.

1. **`lib/src/core/`**: generic bit machinery. `BitConverter` declares
   `source`/`target` bit widths. `BitEncoder`/`BitDecoder` regroup bits between
   2–64-bit words, `ByteEncoder`/`ByteDecoder` pin one side to 8 bits,
   `AlphabetEncoder`/`AlphabetDecoder` add table lookup and padding, and
   `IterableCodec` is the `dart:convert`-compatible base. Every chunked
   sink extends `ChunkedSink`, which holds the input a chunk leaves over;
   a sink lets go of it when it closes (`release()`), and zeroes a buffer
   of its own with `wipe` (`wipe.dart`).
2. **`lib/src/codecs/<name>.dart`**: one file per codec (subfolder if
   multi-file, e.g. `codecs/crypt/`). It holds private `const` alphabet tables
   (forward = ASCII codes; reverse = sparse, `__` (-1) = invalid), a codec class
   that is **`final`** (public converters too; only `lib/src/core/` and
   `ByteCollector` stay open for extension) with a **private constructor**
   and **`static const` instances** per variant
   (`standard`, `lowercase`, `crockford`, …). Hot codecs get hand-specialized
   private encoders/decoders (see `_Base16Encoder`).
3. **`lib/src/<name>.dart`**: public API. Top-level `to<Name>()`/`from<Name>()`
   with named params, always an optional `codec:` override, and a private
   `_codecFromParameters()` mapping bool flags to a `static const` instance.

**Exports:** `lib/convertlib.dart` exports `src/codecs_base.dart`, which has an
**alphabetized** export list. A new public file must be added there in the same
commit, and its test must import `package:convertlib/convertlib.dart`, not a
`src/` path, so a missing export fails the test.

Direction: `encoder` = bytes → representation, `decoder` = representation →
bytes (`BigIntCodec`: representation is the `BigInt`; `UTF8Codec`: encoder =
code points → octets).

## Hard invariants

If a task requires breaking one of these, the task is wrong: stop and say so.

- **Zero runtime dependencies.** `pubspec.yaml` has no `dependencies:` section.
  Reference packages (`base_codecs`, `base32`) are dev-only. Write pure Dart in
  `lib/src/core/` instead.
- **SDK floor 3.0.0.** Dart 3.0 features (records, patterns, `switch`
  expressions, class modifiers) are allowed; nothing newer: no extension
  types (3.3), digit separators (3.6), wildcard `_` variables (3.7) or
  null-aware elements (3.8). CI tests on 3.0 across all three OSes.
- **Everything runs on the web.** Ints on node are JS doubles (53-bit, 32-bit
  shifts). Run plain `dart test` (which includes node) before calling tests
  green. Genuinely VM-only tests get `@Tags(['vm-only'])`.
- **Shipped output is a contract.** Changing the output of an existing codec is
  a breaking change, *even when it is an RFC fix*, because stored data downstream
  depends on it. Write the failing test, report, and wait for the owner's
  decision.
- **`const` everything.** Codec instances are `static const` with private
  constructors; converters have `const` constructors. No top-level or
  static variable that is not `const`, not even a lazy or read-only one
  (the `optimize` skill, section 12).
- **Perfect pana score, 100% dartdoc, 100% line coverage.** CI runs
  `pana --exit-code-threshold 0` on pushes and pull requests to main. Every public symbol has dartdoc
  (`public_member_api_docs` enforces it). CI has no coverage gate, so keep
  `lib/` at 100% yourself after every `lib/` change (the `testing` skill).

## Conventions

**File header** on every `lib/` file (year = creation year; never update):

```dart
// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.
```

**Dartdoc.** Copy the style of `lib/src/base32.dart` and
`lib/src/codecs/base32.dart`: a one-line summary, a blank line, a `Parameters:`
list using `[param]`, and a `Throws:` list of exception types. Put alphabets in
triple-backtick blocks and cite specs with reference-style links. After copying
a doc block between `to<X>`/`from<X>` or between codecs, re-check every
`Parameters:` line against the actual code.

**Hot loops.** Declare `int` locals up front, use bitwise ops and `>>>`,
preallocate an exact-size `Uint8List`, and use no `Iterable` chains, closures,
or `sync*` (removed in 2.4.1; never reintroduce). One-line wrappers get
`@pragma('vm:prefer-inline')`. Public converters take `List<int>` (not
`Iterable<int>`) and return `Uint8List` for byte output. Before optimizing,
read the `optimize` skill: it records what the VM and dart2js charge for.

**Error messages** name where the input is invalid, never what it holds:
`'Invalid character at $i'`, not `'Invalid character $x at $i'`. A caller
may log the error of decoding a secret. An `ArgumentError` about data
carries no value either (`ArgumentError(message, name)`, not
`ArgumentError.value`); lengths and limits may be named.

**Alphabet tables are generated, never typed or hand-edited.** Add a section
to `main()` in `tool/alphabet_maker.dart` using `encoding(name, alphabet)` and
`decoding(name, [alphabets], aliases)` (several alphabets make a
case-insensitive table), run it, and paste the output as is; it already ends
the first row with the `//` that keeps `dart format` from reflowing the grid.
Leave the section in the script, commented like the others.
(A hand-pasted table shipped `wordSafe` base32 as
z-base-32 for years.)

**Tests.** One file per codec, `test/<name>_test.dart`, with these groups,
each named after the codec (`'Base-32 rejection'`):

1. _encoding known answers_ and _decoding known answers_: the spec's vectors
   (RFC: `""`, `f`, `fo`, `foo`, …), alternate case, the edge lengths.
2. _alphabet matches the spec_: each value encoded once gives the alphabet
   string of the spec and README.md.
3. _round trip_: random bytes at lengths 0..99 per variant.
4. _paths agree_: `codec:` beats the bool flags; every input list type gives
   the same output (`expectInputTypesAgree`).
5. _rejection_: bad chars and bad lengths throw the documented message,
   checked in full.

The differential tests against outside references (`dart:convert`,
`base_codecs`, `base32`, a spec algorithm written out) live in
`test/compare/<name>_test.dart`, seeded from `test/compare/fuzz.dart`. Long
vector tables live in `test/fixtures/<name>_vectors.dart`. The full layout
is in `.claude/testing-notes.md`.

Write, run and cover them as the `testing` skill describes; the references
and this repository's traps are in `.claude/testing-notes.md`.

**Public API changes** update in the same commit: `README.md` (codec table,
alphabet list, or conveniences section; install snippet tracks the release),
plus `example/` if the API belongs in the showcase, and always a call from
`test_integration/src/` (the `integration` skill).

**Commits and CHANGELOG.md.** Through the `commit-and-changelog` skill,
which sets the shape; repository specifics in
`.claude/commit-and-changelog-notes.md`. Unreleased
changes go under `# _next_`; never edit a released `# X.Y.Z` section. CI
copies the top entry into the GitHub release notes. **PRs**: no bot footer.

**Releases.** Only through the `release` skill: one `Version X.Y.Z` commit
whose pubspec version, CHANGELOG heading and tag `vX.Y.Z` match exactly (v3.1.1
didn't, and never published); CI publishes, never you; tags are never moved or
reused.

## Definition of done

**Every change:** the `preflight` skill reports all green. That is:

- [ ] `dart format --output=none --set-exit-if-changed .` exits 0
- [ ] `dart analyze --fatal-infos` reports "No issues found!"
- [ ] `dart test -p vm`, `dart test -p node` and `dart test -P wasm -j 2`
      pass
- [ ] `test_integration` runs without error
- [ ] `dart run tool/check_coverage.dart` exits 0 (100% `lib/` line coverage,
      after regenerating coverage); new public symbols are documented

**Bug fix:** every step of the `bug-fix` skill (notes in
`.claude/bug-fix-notes.md`).

**New codec/alphabet:** every step of the `new-codec` skill.

**Performance change:** the `benchmark` skill's before/after numbers and
byte-identical output; no allocation or `sync*` added to hot loops.

**Docs change:** every alphabet string in README is checked by actually
encoding it; links resolve; untouched files stay untouched.

## Escalation

**Never `git commit` or `git push` unless the owner's *current* message asks
for it.** Earlier approvals don't carry forward, and "finish the task" is not a
request to commit. Otherwise leave the tree ready and propose a commit message.

**Proceed without asking:** tests, docs, benchmarks, tooling, this manual,
internal refactors with identical API and byte-identical output, and additive
codecs, alphabets, or methods.

**Ask first** (one message with options and your recommendation):

1. Any change to an existing codec's observable output. Include the failing
   external vector.
2. Removing or renaming a public symbol.
3. Adding a dependency, changing the SDK floor, or changing CI matrix or
   thresholds.
4. Choosing a version number, tagging, pushing a release, or publishing.

**Don't even propose:** editing a released CHANGELOG section, force-pushing, or
deleting tags. Flag the issue and stop.

**Behavioral uncertainty:** check these in order before asking. (1) The spec
linked in the code's dartdoc. (2) `dart:convert`. (3) `base_codecs`/`base32`.
(4) Existing known-answer tests and CHANGELOG history (e.g. Base-8 semantics
changed on purpose in 2.6.0). Then ask, with a minimal repro: input, our output,
the reference output, and one sentence per candidate behavior.
