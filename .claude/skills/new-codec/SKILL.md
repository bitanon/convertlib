---
name: new-codec
description: Add a codec or alphabet variant to convertlib the house way: generated tables, static const instances, to/from API, the six test groups, README/CHANGELOG/example, exports. Use for any new encoding.
---

# New codec: ten places, one pass

A codec missing its export, README entry or differential test is not done.
First read one complete example top to bottom and copy its structure:

- **alphabet codecs:** `lib/src/codecs/base32.dart`, `lib/src/base32.dart`,
  `test/base32_test.dart`;
- **whole-number radix codecs** (Base-58, Base-62, Base-36):
  `lib/src/codecs/base58.dart`, which only supplies tables to
  `RadixEncoder`/`RadixDecoder` in `lib/src/core/radix.dart`;
- **structured formats:** `lib/src/codecs/crypt/`;
- **non-bit codecs:** `BigIntCodec`, which extends `Codec` directly.

## 1. Spec and reference: before writing code

Find the spec (RFC, Wikipedia or spec page; it goes in the dartdoc) and an
external source of expected values. In order of preference:

- `dart:convert`;
- a pub.dev package under **dev_dependencies only**;
- the spec's own test vectors.

**If none exists, stop and ask the owner.** A codec checked only against itself
is how `wordSafe` shipped the z-base-32 alphabet.

## 2. Alphabet tables: generated, never typed

In `tool/alphabet_maker.dart`, add a section to `main()`:

- `encoding("_nameEncoding", "<alphabet>")` prints the forward table.
- `decoding("_nameDecoding", [...alphabets], {aliases})` prints the reverse
  table. Several alphabets make it case-insensitive; aliases give
  substitutions like Crockford's `{"I": 1, "L": 1}`.

Run `dart run tool/alphabet_maker.dart` and paste the output as is: each table
is a complete `const` declaration, and its first row already ends with the
`//` that keeps `dart format` from reflowing the grid. Then comment the section
out like the others, so the table stays regenerable.

## 3. Codec class: `lib/src/codecs/<name>.dart`

```dart
// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import '../core/alphabet.dart';
import '../core/codec.dart';

const int _padding = 0x3d;
// ignore: constant_identifier_names
const int __ = -1;

// <generated tables>

/// <summary + spec link>
final class BaseNCodec extends IterableCodec {
  @override
  final AlphabetEncoder encoder;
  @override
  final AlphabetDecoder decoder;

  const BaseNCodec._({required this.encoder, required this.decoder});

  /// Codec instance to encode and decode 8-bit integer sequence to K-bit
  /// Base-N character sequence using the alphabet described in
  /// [RFC-XXXX](https://...):
  /// ```
  /// <the alphabet, literally>
  /// ```
  ///
  /// It is padded with `=`. / It is not padded.
  static const BaseNCodec standard = BaseNCodec._(/* ... */);
}
```

- Private constructor.
- One documented `static const` per variant, with family names (`standard`,
  `standardNoPadding`, `lowercase`, `hex`, …).
- Hand-specialize private `_<Name>Encoder`/`_<Name>Decoder` (like
  `codecs/base16.dart`) **only if the `benchmark` skill proves** the
  generic path slow.
- No top-level or static variable that is not `const`.
- Errors name the position, never the input value:
  `throw FormatException('Invalid character at $i')`.
- A chunked sink of its own extends `ChunkedSink`, calls `release()` in
  `close` once it has taken the held input, and zeroes any buffer of its
  own with `wipe` before dropping it (see `_WrappedSink` in
  `codecs/base64/base64_wrapped_encoder.dart`).

## 4. Public API: `lib/src/<name>.dart`

- `to<Name>()` and `from<Name>()` with bool flags, an always-present `codec:`
  override, and a private `_codecFromParameters()` that maps flags to the
  instances.
- Match the existing families: `to<Name>Bytes()` and a non-throwing
  `tryFrom<Name>()`.
- Write the dartdoc (`Parameters:`, `Throws:`) fresh, and check every parameter
  line against the code.
- A `Codecs` value (`lib/src/codecs.dart`) for every `static const`
  instance; a new codec class also gets an arm in `Codecs.encode` and
  `Codecs.decode`. Add each value to `_codecOf` in `test/codecs_test.dart`,
  and a class that converts text to text, or in a new direction, to the
  alias test there.

## 5. Export: `lib/src/codecs_base.dart`

Add both files in **alphabetical** order. Tests import
`package:convertlib/convertlib.dart` so a missing export fails them.

## 6. Tests: `test/<name>_test.dart`

Write and run them as the `testing` skill describes, in these groups, each
named after the codec (`'Base-N encoding known answers'`); copy the shape of
`test/base36_test.dart`:

1. **encoding known answers** from the spec (RFC 4648 set: `""`, `f`, `fo`,
   `foo`, `foob`, `fooba`, `foobar`);
2. **decoding known answers**, including alternate case if accepted;
3. **alphabet matches the spec:** each value encoded once gives the
   variant's full alphabet string, as written in README.md;
4. **round trip:** random inputs at lengths 0..99 per variant
   (`randomBytes`; `randomCodePoints`/`randomNumbers` for wider domains,
   never `Uint8List`);
5. **paths agree:** `codec:` beats the flags; `expectInputTypesAgree` for
   each encoder;
6. **rejection:** bad chars and bad lengths each throw the documented
   message, checked in full.

A vector table longer than a screen goes in
`test/fixtures/<name>_vectors.dart`.

Then add `test/compare/<name>_test.dart`: every variant against the step 1
reference, over random inputs from `seeded()` (`test/compare/fuzz.dart`) for
`rounds` rounds, so the preflight fuzz gate covers the new codec.

## 7. README.md

Add a feature section in the established shape (heading, Type/Class/Methods
table, "Available codecs:" list with each literal alphabet, matching the
assertion). Also add a row to "Supported codecs".

## 8. CHANGELOG.md

A bullet under ✨ **New** in `# _next_`, as the `commit-and-changelog`
skill describes, e.g. ``Add the Base-N codec (`BaseNCodec`, `toBaseN`,
`fromBaseN`).``

## 9. Showcase

Add representative calls to `example/convertlib_example.dart`. Then follow
the `integration` skill: call every new function, codec instance and option
from its section in `test_integration/src/`, and run
`dart run tool/check_integration_api.dart`.

## 10. Benchmark

Follow the `benchmark` skill, part A: a `benchmark/<name>.dart`, compared with
the step 1 reference package when it has one (a comparison is optional), and
its rows in `benchmark/benchmark.dart`.

## Finish

Run the `preflight` skill, including the coverage and fuzz gates. The new files
must be at 100% line coverage. Leave the work uncommitted, propose a commit
message (`Add Base-N codec`), and never bump the version or tag.
