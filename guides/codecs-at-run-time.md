# Codecs at run time

When the code knows its codec, a function such as `toBase64` is the
simplest call. When the codec comes from a setting, a list in a menu, a
command-line flag or a name in the data itself, use the `Codecs` enum: one
value for each variant of each codec, 70 in all. This guide covers how to
find a value, how its types tell you what it converts, and how to write
code that takes any codec of a kind.

## One value per variant

A value does what the matching function does, with `encode` and `decode`:

```dart
Codecs.base32Crockford.encode([1, 2, 3, 4]); // '0410610'
Codecs.base32Crockford.decode('0410610'); // [1, 2, 3, 4]
```

Its `codec` is the codec instance behind it, for its converters:

```dart
Codecs.base32Crockford.codec == Base32Codec.crockford; // true
Codecs.base32Crockford.codec.encoder; // a converter, for streaming
```

## Find a value by name

`Codecs.getByName` takes a value's own name, or any IANA name of a
character encoding, ignoring case. It returns `null` for any other name,
so it is safe to call with text from outside:

```dart
Codecs.getByName('base32Crockford'); // Codecs.base32Crockford
Codecs.getByName('HEX'); // Codecs.hex
Codecs.getByName('utf-16le'); // Codecs.utf16le
Codecs.getByName('l1'); // Codecs.latin1, an IANA alias
Codecs.getByName('ebcdic'); // null
```

`name` gives a value's own name back, for a setting to store:

```dart
final saved = Codecs.base58.name; // 'base58'
final codec = Codecs.getByName(saved);
```

## The type says the direction

`encode` turns what you have into what you store or send, so its types
differ by codec. The type arguments of a value say which, and three common
pairs have short names:

| Values                                   | Type                            | Alias          |
| ---------------------------------------- | ------------------------------- | -------------- |
| Base-N, percent, quoted-printable        | `Codecs<List<int>, String>`     | `ByteEncoding` |
| UTF-8, UTF-16, UTF-32, ISO-8859-1, ASCII | `Codecs<String, List<int>>`     | `Charset`      |
| Punycode, IMAP UTF-7                     | `Codecs<String, String>`        | `Transcoder`   |
| BigInt                                   | `Codecs<List<int>, BigInt>`     |                |
| Bech32                                   | `Codecs<Bech32Data, String>`    |                |
| SegWit address                           | `Codecs<SegwitAddress, String>` |                |
| Modular Crypt Format                     | `Codecs<CryptData, String>`     |                |
| PEM                                      | `Codecs<PemData, String>`       |                |

`getByName` returns `Codecs<Object?, Object?>?`, so check the kind you
need before calling it. An `is` check both tests and narrows:

```dart
final codec = Codecs.getByName(name);
if (codec is ByteEncoding) {
  print(codec.encode(bytes)); // a String
} else if (codec is Charset) {
  print(codec.encode(text)); // bytes
}
```

Calling `encode` on a value of the wrong kind through a loose type throws
a `TypeError`, so check first.

## Code that takes any codec of a kind

The aliases make good parameter types:

```dart
String show(List<int> bytes, ByteEncoding encoding) =>
    '${encoding.name}: ${encoding.encode(bytes)}';

for (final e in [Codecs.hex, Codecs.base32Crockford, Codecs.base58]) {
  print(show([1, 2, 3, 4], e));
}
// hex: 01020304
// base32Crockford: 0410610
// base58: 2VfUX
```

`whereType` picks the values of one kind, as for a menu:

```dart
final encodings = Codecs.values.whereType<ByteEncoding>(); // 40 values
final charsets = Codecs.values.whereType<Charset>(); // 18 values
final names = charsets.map((c) => c.name).toList();
// [utf8, utf8Lenient, utf16, utf16Lenient, utf16be, ...]
```

## Strict and lenient values

The character encodings come in pairs, such as `Codecs.utf8` and
`Codecs.utf8Lenient`. The lenient one decodes malformed bytes as `U+FFFD`
instead of throwing, and encodes the same. An IANA name, such as
`UTF-8`, gives the strict one, so pick the lenient twin yourself when you
only display the text.

## What has no value

- **Multibase.** It is an enum of its own, `Multibase`, whose values carry
  their prefix. See [Addresses and identifiers](addresses-and-identifiers.md).
- **Codecs a constructor makes** from your parameters, such as
  `Base64Codec.wrapped(...)`, `PercentCodec.custom(...)`, and UTF-16 or
  UTF-32 little-endian with a byte order mark. Use their classes.

## Cost

`Codecs` reaches every codec it names, so using any value adds about
55 KiB to a compiled app, where one function adds a few. Prefer the
functions when the codec is known when you write the code. The
[README](../README.md#-memory-footprint) has the measurements.

[All guides](README.md) · Next: [Addresses and identifiers](addresses-and-identifiers.md)
