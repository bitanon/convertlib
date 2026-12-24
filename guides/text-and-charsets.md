# Text and character encodings

A Dart `String` is text, and a file, a socket or a hash function wants
bytes. A character encoding turns one into the other. This guide explains
what that means, which encoding to pick, and what convertlib does with
text that cannot be encoded or bytes that are not valid text.

## Text is not bytes

A `String` holds UTF-16 code units, so its `length` counts those, not
characters and not bytes. A character encoding decides how many bytes each
character takes:

```dart
'héllo'.length; // 5
toUtf8('héllo'); // [104, 195, 169, 108, 108, 111]: é takes 2 bytes

'👍'.length; // 2: one character, two UTF-16 code units
toUtf8('👍'); // [240, 159, 145, 141]
toUtf16('👍'); // [216, 61, 220, 77]
toUtf32('👍'); // [0, 1, 244, 77]
```

So never size a buffer, a database column or a protocol field from
`String.length`. Encode first, then count the bytes.

Each encoding is a pair of functions: `to<Name>` turns text into bytes,
and `from<Name>` turns bytes back into text.

| Encoding   | Functions                | Holds                       | Bytes per character |
| ---------- | ------------------------ | --------------------------- | ------------------- |
| UTF-8      | `toUtf8`, `fromUtf8`     | every Unicode character     | 1 to 4              |
| UTF-16     | `toUtf16`, `fromUtf16`   | every Unicode character     | 2 or 4              |
| UTF-32     | `toUtf32`, `fromUtf32`   | every Unicode character     | 4                   |
| ISO-8859-1 | `toLatin1`, `fromLatin1` | the first 256 code points   | 1                   |
| ASCII      | `toAscii`, `fromAscii`   | the first 128 code points   | 1                   |

## Which one to use

Use UTF-8 unless a format asks for another. It is what the web, JSON,
most files and most protocols use, and ASCII text is the same bytes in it.

The others are for formats that name them:

- **UTF-16** for Windows APIs, Java and JavaScript internals, and some file
  formats. It comes in two byte orders.
- **UTF-32** when a format wants one fixed-size unit per character.
- **ISO-8859-1** (Latin-1) for old protocols and files, such as HTTP/1.1
  headers. Every byte is a valid character, so it never fails to decode.
- **ASCII** when only 7-bit text is allowed, such as a header name.

## Byte order and the byte order mark

UTF-16 and UTF-32 write each unit as several bytes, and the order of those
bytes varies. convertlib writes big-endian with no byte order mark (BOM)
by default. `littleEndian` and `bom` change that:

```dart
toUtf16('A€'); // [0, 65, 32, 172]
toUtf16('A€', littleEndian: true); // [65, 0, 172, 32]
toUtf16('A€', bom: true); // [254, 255, 0, 65, 32, 172]
```

To read text whose byte order is given by a BOM, decode with
`UTF16Codec.standard` or `UTF32Codec.standard`. They read the mark and
drop it:

```dart
fromUtf16([0xFF, 0xFE, 0x41, 0x00], codec: UTF16Codec.standard); // 'A'
fromUtf16([0xFE, 0xFF, 0x00, 0x41], codec: UTF16Codec.standard); // 'A'
```

## Text an encoding cannot hold

Latin-1 and ASCII hold only part of Unicode. Encoding anything else throws
a `FormatException` that names the position:

```dart
toLatin1('café'); // [99, 97, 102, 233]
toLatin1('5€'); // FormatException: Invalid character at 1
toAscii('café'); // FormatException: Invalid character at 3
```

The UTF encoders also throw on an unpaired surrogate, half of a character
that a `String` can hold by mistake, where `dart:convert` writes `U+FFFD`
in its place:

```dart
toUtf8('a\uD800'); // FormatException: Unpaired high surrogate at 1
```

## Bytes that are not valid text

Decoding throws on bytes that are not valid in the encoding. To read such
text anyway, as a browser does, ask for `U+FFFD` (�) in place of each bad
sequence:

```dart
fromUtf8([0x68, 0xFF, 0x69]); // FormatException: Invalid lead byte at 1
fromUtf8([0x68, 0xFF, 0x69], allowMalformed: true); // 'h�i'
```

Throwing is the right default for data you produce, where a bad byte is a
bug. The lenient form suits text you only display.

## An encoding named by the data

HTTP headers, email and XML name the encoding of their text, as in
`Content-Type: text/plain; charset=UTF-16LE`. `Codecs.getByName` turns
such a name into a codec. It knows the IANA names and aliases of every
encoding above, ignores case, and returns `null` for any other:

```dart
Codecs.getByName('UTF-16LE'); // Codecs.utf16le
Codecs.getByName('ISO_8859-1:1987'); // Codecs.latin1
Codecs.getByName('US-ASCII'); // Codecs.ascii
Codecs.getByName('windows-1252'); // null: not in convertlib

final charset = Codecs.getByName(name);
if (charset is Charset) {
  print(charset.decode(body));
}
```

[Codecs at run time](codecs-at-run-time.md) covers the `Codecs` enum in
full.

## The same text in two forms

Unicode can write one letter in several ways. `é` is one code point, or an
`e` followed by an accent that joins it. Both look the same on the screen,
and a keyboard, a file name or another app can give you either one. Their
code units and bytes differ:

```dart
const one = 'caf\u00E9', two = 'cafe\u0301';

one == two; // false
toUtf8(one); // [99, 97, 102, 195, 169]
toUtf8(two); // [99, 97, 102, 101, 204, 129]
```

`toNfc` brings text into one form, Normalization Form C, which has the
combined letter where Unicode has one:

```dart
toNfc(one) == toNfc(two); // true
toUtf8(toNfc(two)); // [99, 97, 102, 195, 169]
```

Normalize text that a person typed before you compare it, look it up, sign
it or hash it. A password is the case to remember: without this, the right
password typed on another keyboard can fail.

It merges only forms of the same character. Upper and lower case, the
ligature `ﬁ` and the letters `fi`, and a Latin and a Cyrillic `a` stay
different.

## Text to other text

Two formats turn Unicode text into ASCII text, for places that allow only
ASCII:

```dart
toPunycode('münchen.de', domain: true); // 'xn--mnchen-3ya.de'
toImapUtf7('Entwürfe'); // 'Entw&APw-rfe', an IMAP mailbox name
```

Punycode with `domain: true` converts each label of a domain and adds the
`xn--` prefix only to labels that need it. Without it, it converts one
label and adds no prefix: `toPunycode('bücher')` is `'bcher-kva'`.

[All guides](README.md) · Next: [Choosing a codec](choosing-a-codec.md)
