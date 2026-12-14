# Contributing

How to set up convertlib, the checks every change passes, and the places a
new codec touches. [Architecture](architecture.md) explains the code, and
[AGENTS.md](../AGENTS.md) holds every rule in full, for people and coding
agents alike.

## Set up

```sh
git clone https://github.com/bitanon/convertlib.git
cd convertlib
dart pub get
```

Each script in `scripts/` has a `.sh` and a `.bat` twin, so every command
below also runs on Windows. Run `sh scripts/globals.sh` once to install the
coverage tools.

## While you work

Run the VM tests, which are the quickest:

```sh
dart test -p vm
```

Keep `lib/` at 100% line coverage, and give every public symbol a dartdoc
comment: `dart analyze` fails on a missing one.

## Before a change is ready

```mermaid
flowchart LR
  fmt["dart format"] --> analyze["dart analyze<br/>--fatal-infos"]
  analyze --> vm["Tests on the VM"]
  vm --> web["Tests on node<br/>and wasm"]
  web --> integ["Integration app"]
  integ --> cov["100% coverage"]
  cov --> ready(["Ready for review"])
```

| Check         | Command                                                            | Passes when                     |
| ------------- | ------------------------------------------------------------------ | ------------------------------- |
| Format        | `dart format --output=none --set-exit-if-changed .`                | It exits with 0.                |
| Analyze       | `dart analyze --fatal-infos`                                       | It finds no issues at all.      |
| VM and node   | `dart test`                                                        | Every test passes.              |
| Wasm          | `dart test -P wasm -j 2`, with no other `dart` command running     | Every test passes.              |
| Integration   | `cd test_integration && dart pub get && dart run main.dart`        | It runs without an error.       |
| API coverage  | `dart run tool/check_integration_api.dart`                         | The app uses every API element. |
| Line coverage | `sh scripts/coverage.sh`, then `dart run tool/check_coverage.dart` | `lib/` is at 100%.              |

CI runs every check but coverage, with the tests on the stable SDK and on
Dart 3.0. It has no coverage gate, so check coverage yourself.

## Changing what a codec outputs

Stored data depends on the exact output of every codec, so a change to the
output of an existing codec is a breaking change, even when it fixes a
spec violation. Write a test that shows the change, and open an issue to
decide it before changing the code.

## Fixing a bug

1. Write a test that fails because of the bug.
2. Fix the cause, not the symptom, and check the codecs that share the
   code for the same bug.
3. The test passes, and every check above stays green.

## Adding a codec

A new codec or variant touches ten places, in this order:

```mermaid
flowchart TD
  spec["1. The spec and a<br/>reference implementation"] --> tables["2. Alphabet tables from<br/>tool/alphabet_maker.dart"]
  tables --> cls["3. The codec class<br/>lib/src/codecs/name.dart"]
  cls --> api["4. Functions and a Codecs value<br/>lib/src/name.dart, codecs.dart"]
  api --> exp["5. The export<br/>lib/src/codecs_base.dart"]
  exp --> tests["6. Tests<br/>test/name_test.dart, test/compare/"]
  tests --> readme["7. README tables"]
  readme --> log["8. CHANGELOG entry"]
  log --> show["9. Example and<br/>integration app"]
  show --> bench["10. Benchmark"]
```

1. **Spec.** Find the spec and its test vectors, and a reference
   implementation to compare against.
2. **Alphabet tables.** Add a section to `main()` in
   `tool/alphabet_maker.dart`, run it, and paste its output as it is.
   Never type or edit a table by hand.
3. **Codec class.** A `final` class with a private constructor, `const`
   converters, and a `static const` instance per variant.
4. **Public API.** `to<Name>`, `to<Name>Bytes`, `from<Name>` and
   `tryFrom<Name>`, with flags and a `codec:` override. Each new
   `static const` instance gets a `Codecs` value, and a new codec class
   gets an arm in `Codecs.encode` and `Codecs.decode`.
5. **Export.** Add the new files to `lib/src/codecs_base.dart`, in
   alphabetical order.
6. **Tests.** One file with the six groups: encoding known answers,
   decoding known answers, the alphabet, round trip, paths agree, and
   rejection. Then a test against the reference in `test/compare/`.
   [Testing](testing.md) explains each group.
7. **README.** A row in "Supported codecs", and the variants in the
   Variants tables.
8. **CHANGELOG.** A bullet under `# _next_`.
9. **Showcase.** Calls in `example/convertlib_example.dart`, and in
   `test_integration/src/` for every new function, instance and option.
10. **Benchmark.** A `benchmark/<name>.dart`, and its rows in
    `benchmark/benchmark.dart`, as [Benchmarking](benchmarking.md#add-a-benchmark)
    describes.

## Speed

A change made for speed comes with numbers from before and after, and the
same output. Speed on the VM comes first; the web must stay correct, and
its speed comes second. Benchmark one thing at a time:

```sh
dart run benchmark/benchmark.dart --quick --filter='Base-64 /'
```

`BENCHMARK.md` and the README tables are regenerated from one reference
machine only, so leave them to the maintainer.
[Benchmarking](benchmarking.md) covers measuring a change in full.

## CHANGELOG

Every change that users can see gets a bullet under `# _next_` at the top
of `CHANGELOG.md`: new or changed API, changed output or behavior, a speed
gain with its numbers, or user-facing docs. Tests, tooling, CI and
benchmark results get none. A released `# X.Y.Z` section is never edited.

## Docs

- The README shows the example files after `<!-- file: example/... -->`
  markers. Change the file, run it, and copy it into the README block.
- Check every alphabet string and every output a doc shows by running the
  code.
- The guides live in `guides/`, listed in [guides/README.md](README.md),
  and bitanon.dev builds a page from each. Seven of them are also the
  pages of the API reference's categories, set in `dartdoc_options.yaml`.
  Every public element names its category in a `{@category ...}` line at
  the end of its doc comment, so give a new one the category of its
  neighbors.
- `screenshots/` holds the images pub.dev shows (`screenshots:` in
  `pubspec.yaml`), the first of which the README shows too. They are
  captured from real runs with a transparent page, for light and dark
  themes. Capture them again when the output they show changes.

[All guides](README.md) · Next: [Testing](testing.md)
