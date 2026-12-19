# Streaming and large inputs

A file of a few gigabytes, or data that arrives over a socket, does not
have to be read into memory before it is encoded. Most converters in
convertlib convert a stream chunk by chunk, with the same output as
converting the whole input at once. This guide shows how, and which
converters cannot.

## Convert a stream with `bind`

The functions, such as `toBase64`, take the whole input. For a stream, use
the converter of a codec instance: its `encoder` or `decoder`. Each is a
`Converter` of `dart:convert`, so `bind` converts a stream:

```dart
import 'dart:io';

import 'package:convertlib/convertlib.dart';

Future<void> main() async {
  final out = File('photo.b64').openWrite();
  await out.addStream(
    Base64Codec.standard.encoder
        .bind(File('photo.jpg').openRead())
        .cast<List<int>>(),
  );
  await out.close();
}
```

The output of a byte encoder is the ASCII codes of the text, as lists of
integers, so it can go to a file or a socket as it is. For a `String`, map
each chunk with `String.fromCharCodes`:

```dart
final text = await Base64Codec.standard.encoder
    .bind(Stream.fromIterable([
      [1, 2],
      [3, 4, 5, 6, 7],
      [8]
    ]))
    .map(String.fromCharCodes)
    .join(); // 'AQIDBAUGBwg=', the same as toBase64([1, 2, 3, 4, 5, 6, 7, 8])
```

Decoders read lists of character codes, so feed them the `codeUnits` of
each string, or the bytes of a file as they are:

```dart
final bytes = await Base64Codec.standard.decoder
    .bind(Stream.fromIterable(['AQID', 'BAUG', 'Bwg='].map((s) => s.codeUnits)))
    .expand((chunk) => chunk)
    .toList(); // [1, 2, 3, 4, 5, 6, 7, 8]
```

A chunk does not have to end on a group boundary. The converter keeps the
end of a chunk that does not make a whole group, such as one byte of a
Base-64 group of three, until the next chunk arrives.

## Text decoders

The UTF decoders return code points, so map them to a `String` the same
way. A character split between two chunks is kept until the rest of it
arrives:

```dart
final text = await UTF8Codec.standard.decoder
    .bind(Stream.fromIterable([
      [0x68, 0xE2, 0x82],
      [0xAC]
    ]))
    .map(String.fromCharCodes)
    .join(); // 'h€'
```

## Without a stream

`startChunkedConversion` gives a sink to add chunks to, for code that
produces its data in pieces without a `Stream`:

```dart
import 'dart:convert';

final out = <int>[];
final sink = Base16Codec.lower.encoder.startChunkedConversion(
  ChunkedConversionSink<Iterable<int>>.withCallback(
    (parts) => out.addAll(parts.expand((part) => part)),
  ),
);
sink.add([0xde, 0xad]);
sink.add([0xbe, 0xef]);
sink.close();
String.fromCharCodes(out); // 'deadbeef'
```

Padding, if the codec writes any, comes when the sink closes.

## What does not stream

Three kinds of codec need the whole input, and say so:

- **Base-36, Base-58, Base-62, and the IPv6 form of Base-85** read the
  input as one number, so their `startChunkedConversion` and `bind` throw
  an `UnsupportedError`. They are meant for short values anyway.
- **Hex and binary** put a partial group first: `fromHex('abc')` is
  `[0x0a, 0xbc]`. A stream cannot know a group is partial until it ends,
  so a stream of hex that ends with an odd number of digits throws a
  `FormatException`, as does binary that is not a whole number of bytes.
- **Octal** groups from the end too, so its stream converts everything
  when it closes, and holds the whole input until then.

## Errors in a stream

A decoder that meets an invalid character throws a `FormatException`,
which the stream delivers as an error event. In the alphabet codecs, such
as Base-32 and Base-64, its position counts from the start of the chunk,
not of the whole input. There is no `tryFrom` form of
a stream: handle the error event, or `catchError` on the future.

## Memory

Limit the size of each chunk and the total input from an untrusted source.
Small chunks alone do not bound what a decoder keeps between calls.

- Wrapped Base-64 emits complete triples immediately and holds up to two
  pending bytes in a three-byte buffer, regardless of line length.
- Ascii85 keeps at most six non-whitespace characters and one space per
  gap. A space between `~` and `>` keeps them from forming a closing marker.
- Base-8 holds the entire input until the sink closes.
- Quoted-printable body decoders keep spaces and tabs until they know
  whether the line ends. The standard and binary codecs accept runs of
  any length. For untrusted bodies, choose a maximum run length.

```dart
final limited = QuotedPrintableCodec.withWhitespaceLimit(76);
final chunks = Stream<Iterable<int>>.fromIterable(
    ['hello '.codeUnits, 'world'.codeUnits]);
final decoded = await limited.decoder.bind(chunks).expand((x) => x).toList();
fromUtf8(decoded); // 'hello world'
```

This example allows 76 consecutive literal spaces or tabs. The 77th
throws a `FormatException`, even across chunks or after `=`. Encoded spaces
and tabs (`=20`, `=09`) do not count. The same rule applies to whole inputs.
The limit covers whitespace only. The example collects the output in a
list, so send large outputs to a file or another sink instead.

Closing the sink releases its pending input. [Performance and
memory](performance-and-memory.md) covers whole-input calls.

[All guides](README.md) · Next: [Codecs at run time](codecs-at-run-time.md)
