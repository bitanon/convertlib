# Performance and memory

convertlib is fast without any tuning: [BENCHMARK.md](../BENCHMARK.md)
compares it with `dart:convert` and other packages. This guide is for
code where encoding is a measurable part of the run time or the app size:
what each kind of call costs, and the choices that change it.

## Choose the call

- **Call the function, or the converter of a `static const` instance.**
  Both reach the same converter with no work in between. Codec instances
  are `const`, so there is nothing to create or cache.
- **Pass a `List<int>`.** Every encoder reads a list. The `Codec` methods
  of a class, such as `Base32Codec.standard.encode`, also take any
  `Iterable<int>`, and copy one that is not a list first.
- **Skip the `String` when the text goes on as bytes.** A
  `to<Name>Bytes` function, such as `toBase64Bytes`, returns the ASCII
  codes of the text in a `Uint8List`, which can go to a file, a socket or
  a hash as it is. The `to<Name>` functions build a `String` from the same
  bytes.
- **Decode from the `String`.** The `from<Name>` functions read a `String`
  directly, which is faster than reading its `codeUnits`.
- **Use `Codecs` values where the codec is chosen at run time.** They call
  the converter with no wrapper in between, but using any value links in
  every codec (see [App size](#app-size)).

## Input size

Most codecs take time in proportion to the input. Four do not:

- **Base-36, Base-58, Base-62, and `BigInt`** read the whole input as one
  number, so their time grows with the square of its length. They suit
  keys, addresses and identifiers of tens of bytes. At a megabyte they
  take minutes, so limit the length of untrusted input before decoding.

The benchmark tables measure inputs of 32 bytes, 1 KiB and 1 MiB. Read
the column nearest the size of your data: for many small values, the
fixed cost of each call matters more than the speed per byte.

## VM and web

The Dart VM, native or JIT, is where convertlib is tuned first. On the
web, dart2js runs every `int` as a JavaScript number, with 53-bit integers
and 32-bit bitwise operations, and convertlib uses web-specific code where
that matters. Every codec gives the same output on every platform.

The 64-bit typed-data helpers, such as `toUint64List`, run on the VM only,
as dart2js has no `Uint64List`.

## App size

An ahead-of-time compiled app holds only the code it can call. Importing
convertlib costs nothing; each codec your app calls adds its code and
tables:

| Your app calls                                        | Executable size |
| ----------------------------------------------------- | --------------: |
| `toHex`, `toBase32`, `toBase64`, `toBase85`            |   +0.5 to 1 KiB |
| `toUtf8`, `toUtf16`, `toUtf32`, `toBigInt`             | +2.5 to 4.5 KiB |
| `toPunycode`                                          |         +19 KiB |
| `toMultibase`, `fromMultibase`                        |         +38 KiB |
| `Codecs.getByName`, or any `Codecs` value             |         +55 KiB |
| `toNfc`                                               |         +67 KiB |
| every codec in convertlib                             |        +214 KiB |

`Multibase` and `Codecs` name every codec they can pick, so they link all
of them. The [README](../README.md#-memory-footprint) has the full table
and how it was measured.

## Memory

- **A call keeps nothing but its output.** There are no caches and no
  global state. A call allocates scratch space of at most 4 bytes per
  input element, freed when it returns: UTF-8, for one, writes into a
  buffer of the worst-case size and returns a trimmed copy. `toNfc` takes
  more only for a long run of accents on one letter.
- **The radix codecs** also hold an array about the size of the input
  while they run.
- **Streams** usually keep a partial group. Octal holds the whole input.
  Quoted-printable body decoders keep pending spaces and tabs. Use
  `QuotedPrintableCodec.withWhitespaceLimit` to bound each run.
  See [Streaming](streaming.md#memory).

## Measure your own case

Numbers from another machine, input size or runtime may not match yours.
To compare codecs, or convertlib with another package, on your own data,
use a benchmark harness such as `microbench`
(`dart pub add dev:microbench`), and save this as
`benchmark/base64_benchmark.dart`:

```dart
import 'dart:convert' as cvt;

import 'package:convertlib/convertlib.dart';
import 'package:microbench/microbench.dart';

void main() {
  final input = List<int>.generate(1024, (i) => i & 0xFF);
  suite('Base-64, 1 KiB', () {
    benchmark('convertlib', () => toBase64(input), size: input.length);
    benchmark('dart:convert', () => cvt.base64.encode(input),
        size: input.length);
  });
}
```

`dart run microbench` compiles it to a native executable, as an app
would be, and prints a table with the ratio between the two.

[All guides](README.md) · Next: [Architecture](architecture.md)
