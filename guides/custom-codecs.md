# Building a codec

convertlib's codecs are built from a few public converters, and you can
build your own from them: an alphabet the library does not ship, a
protocol's private encoding, or a quick experiment. This guide builds two,
and explains what the building blocks do and where their limits are.

## The building blocks

| Class                                | Does                                                              |
| ------------------------------------ | ----------------------------------------------------------------- |
| `BitEncoder`, `BitDecoder`           | Regroup a stream of bits from one word width to another.          |
| `ByteEncoder`, `ByteDecoder`         | The same, with one side fixed to 8-bit bytes.                     |
| `AlphabetEncoder`, `AlphabetDecoder` | Add a lookup table from word values to characters, and padding.   |
| `RadixEncoder`, `RadixDecoder`       | Read the whole input as one number in any radix from 2 to 256.    |
| `IterableCodec`                      | Pair an encoder with a decoder as a `Codec` of `dart:convert`.    |

[Architecture](architecture.md) shows how the shipped codecs use them.

## A codec with an alphabet

When each character stands for a fixed number of bits, an alphabet codec
fits. DNA is a fine example: four letters, two bits each.

```dart
import 'package:convertlib/convertlib.dart';

/// The reverse of [alphabet]: the value of each character code, or -1.
List<int> reverseTable(String alphabet) {
  final table = List<int>.filled(128, -1);
  for (var i = 0; i < alphabet.length; i++) {
    table[alphabet.codeUnitAt(i)] = i;
  }
  return table;
}

final class DnaCodec extends IterableCodec {
  const DnaCodec._();

  static const instance = DnaCodec._();

  @override
  AlphabetEncoder get encoder =>
      const AlphabetEncoder(bits: 2, alphabet: [0x41, 0x43, 0x47, 0x54]);

  @override
  AlphabetDecoder get decoder =>
      AlphabetDecoder(bits: 2, alphabet: reverseTable('ACGT'));
}

void main() {
  final dna = DnaCodec.instance;
  final text = String.fromCharCodes(dna.encoder.convert(toUtf8('Hi')));
  print(text); // CAGACGGC
  print(fromUtf8(dna.decoder.decode('CAGACGGC'))); // Hi
  dna.decoder.decode('CAGX'); // FormatException: Invalid character at 3
}
```

- **`bits`** is the width of one character's value. The `alphabet` of the
  encoder needs at least 2<sup>bits</sup> entries, the character code of
  each value.
- **The decoder's `alphabet`** goes the other way: indexed by character
  code, it holds each value, and -1 for a character that is not in the
  alphabet. To accept lower case too, set the lower-case entries as well.
- **`padding`**, a character code, pads the output to a whole group, as
  `=` does in Base-64. The decoder stops at the first padding character.
- **`decode(String)`** reads a string directly, and `convert` reads a list
  of character codes.

The result streams like a shipped codec, with `bind` and
`startChunkedConversion`, as [Streaming](streaming.md) shows.

Build the decoder table once. In the example, `decoder` builds a new table
on each call, which is fine for a sketch. In real code, keep the table in
a `static final` field, or write it out as a `const` list.

## A codec that reads a number

When the radix is not a power of two, as with Base-58 or decimal, each
character does not stand for a whole number of bits. A radix codec reads
the whole input as one number instead:

```dart
final digits = RadixEncoder(bits: 4, alphabet: '0123456789'.codeUnits);
String.fromCharCodes(digits.convert([0, 1, 0])); // '0256'

final undigits = RadixDecoder(
    bits: 4, alphabet: reverseTable('0123456789'), radix: 10);
undigits.decode('0256'); // [0, 1, 0]
```

Each leading zero byte becomes a leading first character of the alphabet,
here `0`, so leading zeros survive the round trip. `bits` is the radix's
bit width rounded up, and is not used in the conversion.

Radix conversion takes time that grows with the square of the input
length, and it cannot stream. Keep it for short values.

## Limits of the bit converters

- A `BitEncoder` or `BitDecoder` reads words of 2 to 64 bits and writes
  words of 2 to 8 bits, and `source + target - 1` must fit the bits of an
  `int`: 64 on the VM, 32 on the web. An `AlphabetEncoder` checks its
  width and throws an `ArgumentError` outside them.
- The encoders take a `List<int>` and keep only the low 8 bits of each
  byte. Decoders throw a `FormatException` that names the position of a bad
  character, never the character itself.
- A codec you build is yours: it has no `Codecs` value, and no `to<Name>`
  function unless you write one.

To add a codec to convertlib itself, with tests and benchmarks, follow
[Contributing](contributing.md#adding-a-codec).

[All guides](README.md) · Next: [Performance and memory](performance-and-memory.md)
