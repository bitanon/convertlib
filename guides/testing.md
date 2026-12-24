# Testing

A codec can be wrong and still pass a round trip: an encoder and a decoder
that share a bug undo each other, so `decode(encode(x)) == x` holds while
the text matches no other implementation. convertlib's tests therefore take
their expected values from outside the code. This guide covers where the
tests live, what each test file checks, and how to run them on every
platform.

## Where the tests live

```text
test/
  <codec>_test.dart     one codec: the five groups below
  <feature>_test.dart   features across codecs: chunked, try_from,
                        encode_to_bytes, decode_string, codecs, crypt*
  core/                 the converters of lib/src/core/
  compare/              each codec against outside references
  compare/fuzz.dart     the seed and the number of rounds of compare/
  fixtures/             long tables of vectors, <codec>_vectors.dart
  utils.dart            randomBytes, randomCodePoints, inputTypes,
                        expectInputTypesAgree
test_integration/       an app that calls every public API element
```

Tests import `package:convertlib/convertlib.dart`, never a `src/` path, so
an element missing from the exports fails them.

## The groups of a codec test

Each `test/<codec>_test.dart` has these groups, named after the codec, such
as `'Base-32 rejection'`:

1. **Encoding and decoding known answers.** The vectors of the spec, such
   as RFC 4648's `""`, `f`, `fo`, `foo`, ..., `foobar`, plus the other
   case where the decoder accepts it, and the lengths at the edge of a
   group.
2. **The alphabet matches the spec.** Each value encoded once gives the
   alphabet string of the spec and of the README. A miscopied table fails
   here and nowhere else.
3. **Round trip.** Random bytes of every length from 0 to 99, for each
   variant.
4. **Paths agree.** A `codec:` argument wins over the flags, and every
   kind of input list in `inputTypes` gives the same output
   (`expectInputTypesAgree`).
5. **Rejection.** Bad characters and bad lengths throw the documented
   exception, with its message checked in full.

## Outside references

`test/compare/<codec>_test.dart` checks each codec against another
implementation over random input: `dart:convert`, or a dev dependency
such as `base_codecs`, `base32`, `base_x`, `convert`, `hex`, `multibase`,
`pointycastle` or `unorm_dart`. Where no package implements a format, the
test writes the spec's algorithm out in the test itself.

Pick references in this order: the spec linked in the codec's dartdoc,
`dart:convert`, the dev dependencies, then the known answers already in
the tests and the CHANGELOG. A reference that disagrees with the spec
loses.

The compare tests take their seed and rounds from `test/compare/fuzz.dart`.
CI runs them with one seed. Before a release, or after a change to a codec
or a table, run them again with other seeds and more rounds, then restore
the file:

```sh
cp test/compare/fuzz.dart build/fuzz.dart.orig
for s in 2 3 5 7 11; do
  sed -e "s/^const int seed = 1;/const int seed = $s;/" \
      -e "s/^const int rounds = 500;/const int rounds = 3000;/" \
      build/fuzz.dart.orig > test/compare/fuzz.dart
  dart test test/compare || break
done
cp build/fuzz.dart.orig test/compare/fuzz.dart
```

A mismatch is a finding, not something to fix in the test: shipped output
does not change without the owner's decision. Report the input, both
outputs and the seed.

## What to test besides the vectors

- **Both ends of every range, and the bits in between.** For bit
  manipulation, test values whose payload bits are zero where a flag bit
  is one, such as 0x80, 0x100, 0x800 and 0x10000. U+00A9 hid a missing
  `& 0x3F` in the UTF-8 decoder that U+0100 exposed.
- **Every code point.** Wide text inputs come from `randomCodePoints()`
  in `test/utils.dart`, which covers the whole Unicode range.
- **A bug's regression test** goes in the codec's file, with its expected
  value from the spec or a reference, not from the fixed code.

## Every platform

```sh
dart test -p vm            # quick, while you work
dart test                  # vm and node, as dart_test.yaml sets
dart test -P wasm -j 2     # dart2wasm in Chrome; run no other dart command meanwhile
```

On node an `int` is a JavaScript number, with 53-bit integers and 32-bit
shifts, so a change that passes on the VM can fail there. Tag a test
`@Tags(['vm-only'])` only when it cannot run on the web, such as one for
`Uint64List`.

## Coverage

`lib/` stays at 100% line coverage. CI does not check it, so check it
yourself after every change to `lib/`:

```sh
sh scripts/coverage.sh
dart run tool/check_coverage.dart
```

Close an uncovered line with a test that reaches it for a reason, not by
deleting the line. Code that runs only on the web is marked
`// coverage:ignore-start` and `// coverage:ignore-end`, as coverage runs
on the VM.

## The integration app

`test_integration/` is a package of its own that depends on convertlib and
calls every public function, class, instance and option the way an app
does. `dart run tool/check_integration_api.dart` fails if a public element
is never used there, so a new API needs a call in `test_integration/src/`.

[All guides](README.md) · Next: [Benchmarking](benchmarking.md)
