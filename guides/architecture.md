# Architecture

How the code in `lib/` is laid out, which class does what, and how a call
from your code reaches a converter. Read it before changing convertlib.
[Contributing](contributing.md) covers the checks a change must pass, and
[AGENTS.md](../AGENTS.md) holds every rule in full.

## Three layers

1. **`lib/src/core/`** holds the generic machinery. A converter declares
   the bit width of its input and output words, and the core regroups the
   bits between them, looks characters up in an alphabet, or reads the
   whole input as one number.
2. **`lib/src/codecs/<name>.dart`** holds one codec: its alphabet tables, a
   `final` codec class with a private constructor, and a `static const`
   instance per variant, such as `Base32Codec.crockford`. A codec that
   needs more than one file gets a folder, such as `codecs/base64/`.
3. **`lib/src/<name>.dart`** holds the public functions of that codec:
   `to<Name>`, `to<Name>Bytes`, `from<Name>` and `tryFrom<Name>`. Each takes
   flags and a `codec:` override, and a private `_codecFromParameters`
   turns the flags into an instance.

`lib/src/codecs.dart` holds the `Codecs` enum, with a value for each
`static const` instance and the lenient UTF-16 and UTF-32 forms, and the
`ByteEncoding`, `Charset` and `Transcoder` aliases of its main types.
`lib/convertlib.dart` is the only public library: it exports
`lib/src/codecs_base.dart`, whose export list is in alphabetical order.

| Path                           | Holds                                                              |
| ------------------------------ | ------------------------------------------------------------------ |
| `lib/convertlib.dart`          | The public library; exports `src/codecs_base.dart`.                |
| `lib/src/codecs_base.dart`     | The export list, in alphabetical order.                            |
| `lib/src/codecs.dart`          | The `Codecs` enum and `Codecs.getByName`.                          |
| `lib/src/<name>.dart`          | The functions of one codec.                                        |
| `lib/src/codecs/<name>.dart`   | One codec class, its converters and its alphabet tables.           |
| `lib/src/core/`                | Bit regrouping, alphabets, radix conversion and chunked sinks.     |
| `lib/src/bytes_collector.dart` | `ByteCollector`, the byte container that `hashlib` digests extend. |
| `lib/src/constant_time.dart`   | `constantTimeEquals`.                                              |
| `lib/src/typed_data.dart`      | `toUint8List`, `asUint8List`, and the word and number helpers.     |

## The converter classes

Every converter of the core is a `Converter` from `dart:convert`, and most
codec classes extend `IterableCodec`:

```mermaid
classDiagram
  direction BT
  class Converter {
    <<SDK>>
  }
  class Codec {
    <<SDK>>
  }
  class BitConverter {
    <<abstract>>
    +int source
    +int target
    +convert(input)
  }
  class ByteEncoder {
    <<abstract>>
    +int bits
  }
  class ByteDecoder {
    <<abstract>>
    +int bits
    +decode(String input)
  }
  class IterableCodec {
    <<abstract>>
    +encoder
    +decoder
  }
  BitConverter --|> Converter
  BitEncoder --|> BitConverter
  BitDecoder --|> BitConverter
  ByteEncoder --|> BitEncoder
  ByteDecoder --|> BitDecoder
  AlphabetEncoder --|> ByteEncoder
  AlphabetDecoder --|> ByteDecoder
  RadixEncoder --|> ByteEncoder
  RadixDecoder --|> ByteDecoder
  Base32Encoder --|> AlphabetEncoder
  Base32Decoder --|> AlphabetDecoder
  UTF8Encoder --|> BitEncoder
  UTF8Decoder --|> BitDecoder
  IterableCodec --|> Codec
  Base32Codec --|> IterableCodec
  UTF8Codec --|> IterableCodec
  Base32Codec ..> Base32Encoder : encoder
  Base32Codec ..> Base32Decoder : decoder
```

- **`BitConverter`** declares `source` and `target`, the bit widths of its
  input and output words, from 2 to 64.
- **`BitEncoder`** and **`BitDecoder`** regroup a sequence of bits from one
  word width to the other.
- **`ByteEncoder`** and **`ByteDecoder`** fix one side to 8 bits, so a
  subclass picks only the other width: 4 for hex, 5 for Base-32, 6 for
  Base-64. `ByteDecoder.decode` reads a `String` directly, which is faster
  than reading a list of its code units.
- **`AlphabetEncoder`** and **`AlphabetDecoder`** add the alphabet lookup
  and the padding.
- **`RadixEncoder`** and **`RadixDecoder`** read the whole input as one
  number, for Base-36, Base-58 and Base-62.
- **`IterableCodec`** pairs an encoder with a decoder, as a `Codec` of
  `dart:convert`.

Hot codecs replace the generic loops with converters of their own, such as
`Base16Encoder`. The codec classes whose input or output is not a list of
integers extend `Codec` directly: `PunycodeCodec`, `BigIntCodec`,
`SegwitCodec`, `CryptFormat` and `PemCodec`.

## From a call to a converter

A `Codecs` value and a function reach the same converter by different
routes. A `Codecs` value picks the codec class with a type switch and calls
its converter directly, so it adds no call between your code and the
converter. A function turns its flags into an instance first.

Encoders write the ASCII codes of the text into a `Uint8List`. The
`to<Name>` functions and `Codecs.encode` turn it into a `String`, and the
`to<Name>Bytes` functions return it as it is.

## Chunked conversion

Most converters also convert a stream chunk by chunk, through
`startChunkedConversion` or `bind`, with the same output as converting the
whole input at once. Each chunked sink extends `ChunkedSink`. Most keep
only an incomplete group. [Streaming](streaming.md#memory) explains the
exceptions and how to bound pending whitespace in quoted-printable.

```mermaid
flowchart LR
  c1["chunk 1"] --> sink["ChunkedSink<br/>holds the partial group"]
  c2["chunk 2"] --> sink
  c3["chunk 3"] --> sink
  sink --> out["Output, the same as converting<br/>the whole input at once"]
  sink -- "close()" --> rel["release(): drops the held input"]
```

When the conversion ends, `release()` drops the held input, so a closed
sink keeps none of the data it converted. It drops the input rather than
zeroing it, as a converter may have passed it on as its output. The radix
converters read the whole input as one number, so their
`startChunkedConversion` throws an `UnsupportedError`.

## Rules the design keeps

These come from [AGENTS.md](../AGENTS.md), which has the full list:

- **No runtime dependencies**, and Dart 3.0 as the SDK floor.
- **Everything runs on the web.** On dart2js an `int` is a 53-bit double
  and shifts work on 32 bits, so every change is tested on node and wasm
  as well as the VM. The 64-bit typed-data helpers are VM-only.
- **Shipped output is a contract.** Changing the output of an existing
  codec is a breaking change, even when it fixes a spec violation.
- **`const` everything.** Codec instances are `static const`, converters
  have `const` constructors, and no top-level or static variable is
  anything but `const`.
- **Alphabet tables are generated** by `tool/alphabet_maker.dart`, never
  typed by hand.
- **Error messages name the position**, never the content of the input.

## Where the tests are

| Path                    | Holds                                                                   |
| ----------------------- | ----------------------------------------------------------------------- |
| `test/<name>_test.dart` | One codec: known answers, alphabet, round trip, paths agree, rejection. |
| `test/compare/`         | Each codec against an outside reference, over random input.             |
| `test/core/`            | The converters of `lib/src/core/`.                                      |
| `test/fixtures/`        | Long tables of test vectors.                                            |
| `test_integration/`     | An app that calls every public API element, as a user would.            |
| `benchmark/`            | Speed against other packages; the results are in `BENCHMARK.md`.        |

[All guides](README.md) · Next: [Contributing](contributing.md)
