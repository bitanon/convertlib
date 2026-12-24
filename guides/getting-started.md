# Getting started

This guide installs convertlib, encodes and decodes with its functions, and
shows the two other ways to reach a codec: the `Codecs` enum and the codec
classes.

## Install

```sh
dart pub add convertlib
```

One import brings in every codec:

```dart
import 'package:convertlib/convertlib.dart';
```

convertlib is pure Dart with no dependencies, so the same code runs on the
VM, in Flutter and on the web.

## Encode and decode

Every codec has a `to<Name>` function that encodes and a `from<Name>`
function that decodes, and each undoes the other exactly:

```dart
final bytes = toUtf8('hello'); // [104, 101, 108, 108, 111]
final text = toBase64(bytes); // 'aGVsbG8='
final back = fromBase64(text); // [104, 101, 108, 108, 111]
print(fromUtf8(back)); // hello
```

Flags and `codec:` pick a variant:

```dart
toBase64(bytes, url: true, padding: false); // 'aGVsbG8'
toHex(bytes, upper: true); // '68656C6C6F'
toBase32(bytes, codec: Base32Codec.crockford); // 'D1JPRV3F'
```

Most encoders have a `to<Name>Bytes` twin that returns the text as ASCII
codes, and every decoder but `fromCrypt` a `tryFrom<Name>` twin that returns
`null` instead of throwing:

```dart
toHexBytes([0xAB]); // [97, 98]
tryFromHex('zz'); // null
```

## Which way a codec converts

A `to<Name>` function converts what you have into what you store or send,
so its direction depends on the codec. Base-N, percent and quoted-printable
encoding turn bytes into text. A character encoding, such as UTF-8, turns
text into bytes. Punycode and IMAP UTF-7 turn text into other text. Bytes
go in as any `List<int>` and come out as a `Uint8List`.

## The `Codecs` enum

Every variant of every codec is also a value of the `Codecs` enum, 70 in
all, such as `Codecs.hex`, `Codecs.base64UrlSafe` and `Codecs.utf8Lenient`.
A value does what the functions do:

```dart
Codecs.base64.encode(bytes); // 'aGVsbG8='
Codecs.base64.decode('aGVsbG8='); // [104, 101, 108, 108, 111]
```

Reach for a value when the codec is chosen at run time: from a list, a
setting, or a name that arrives with the data, such as the charset of a
`Content-Type` header. `Codecs.getByName` takes a value's own name or any
IANA charset name, ignores case, and returns `null` for any other name:

```dart
Codecs.getByName('ISO-8859-1'); // Codecs.latin1
Codecs.getByName('base32Crockford'); // Codecs.base32Crockford
Codecs.getByName('EBCDIC'); // null
```

A value's type arguments say which way it converts. `getByName` returns a
`Codecs<Object?, Object?>?`, so test it against the direction you need
before you call it:

```dart
final codec = Codecs.getByName(charset);
if (codec is Charset) {
  print(codec.decode(body));
}
```

| Values                                | `encode` takes    | `encode` returns | Type                            |
| ------------------------------------- | ----------------- | ---------------- | ------------------------------- |
| Base-N, percent, quoted-printable     | bytes             | `String`         | `Codecs<List<int>, String>`     |
| UTF-8, UTF-16, UTF-32, Latin-1, ASCII | `String`          | bytes            | `Codecs<String, List<int>>`     |
| Punycode, IMAP UTF-7                  | `String`          | `String`         | `Codecs<String, String>`        |
| BigInt                                | bytes             | `BigInt`         | `Codecs<List<int>, BigInt>`     |
| Bech32                                | a `Bech32Data`    | `String`         | `Codecs<Bech32Data, String>`    |
| SegWit address                        | a `SegwitAddress` | `String`         | `Codecs<SegwitAddress, String>` |
| Modular Crypt Format                  | a `CryptData`     | `String`         | `Codecs<CryptData, String>`     |
| PEM                                   | a `PemData`       | `String`         | `Codecs<PemData, String>`       |

The first three types have short names, for a parameter or a variable that
takes one of their values: `ByteEncoding`, `Charset` and `Transcoder`. The
test above, `codec is Charset`, is the same as
`codec is Codecs<String, List<int>>`.

A charset name gives convertlib's codec, not the one of `dart:convert`:
`UTF-8` gives `Codecs.utf8`, which throws on an unpaired surrogate where
`dart:convert` writes `U+FFFD`.

## Three ways in

The functions, a `Codecs` value and a codec class all reach the same
converters, so `toBase32(bytes, codec: Base32Codec.crockford)` and
`Codecs.base32Crockford.encode(bytes)` give the same text. Pick by what
you need:

| You need                                           | Use                                                                |
| -------------------------------------------------- | ------------------------------------------------------------------ |
| A codec you know when you write the code           | A function: `toBase64(bytes)`                                      |
| A variant picked by flags                          | A function: `toBase64(bytes, url: true, padding: false)`           |
| Encoded text as bytes, with no `String` in between | A `to<Name>Bytes` function: `toHexBytes(bytes)`                    |
| `null` instead of an exception for bad input       | A `tryFrom<Name>` function: `tryFromHex(text)`                     |
| A codec chosen at run time, from a list or a name  | A `Codecs` value: `Codecs.getByName(name)`                         |
| Multibase, or a codec a constructor makes          | Its function or class: `toMultibase`, `Base64Codec.wrapped(...)`   |
| A stream converted as it arrives                   | The class's converter: `Base64Codec.standard.encoder.bind(stream)` |

[Streaming and large inputs](streaming.md) shows a stream end to end.

## Next

- [Text and character encodings](text-and-charsets.md): why text is not
  bytes, and which encoding to use.
- [Choosing a codec](choosing-a-codec.md): which format and variant to use.
- [Errors and untrusted input](errors-and-untrusted-input.md): what decoders
  accept, what they throw, and how to handle secrets.
- [Codecs at run time](codecs-at-run-time.md): the `Codecs` enum in full.
- [Vocabulary](vocabulary.md): the words these guides use.

[All guides](README.md) · Next: [Text and character encodings](text-and-charsets.md)
