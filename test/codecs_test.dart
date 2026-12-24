// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:convert' as cvt;
import 'dart:typed_data';

import 'package:convertlib/convertlib.dart';
import 'package:test/test.dart';

import 'utils.dart';

/// The codec instance of each value, as its dartdoc names it.
const Map<Codecs<Object?, Object?>, Object> _codecOf = {
  Codecs.binary: Base2Codec.standard,
  Codecs.octal: Base8Codec.standard,
  Codecs.hex: Base16Codec.lower,
  Codecs.hexUpper: Base16Codec.upper,
  Codecs.base32: Base32Codec.standard,
  Codecs.base32NoPadding: Base32Codec.standardNoPadding,
  Codecs.base32Lower: Base32Codec.lowercase,
  Codecs.base32LowerNoPadding: Base32Codec.lowercaseNoPadding,
  Codecs.base32Hex: Base32Codec.hex,
  Codecs.base32HexLower: Base32Codec.hexLower,
  Codecs.base32Crockford: Base32Codec.crockford,
  Codecs.base32Geohash: Base32Codec.geohash,
  Codecs.base32Z: Base32Codec.z,
  Codecs.base32WordSafe: Base32Codec.wordSafe,
  Codecs.base36: Base36Codec.standard,
  Codecs.base36Upper: Base36Codec.upper,
  Codecs.base45: Base45Codec.standard,
  Codecs.base58: Base58Codec.standard,
  Codecs.base58Flickr: Base58Codec.flickr,
  Codecs.base58Ripple: Base58Codec.ripple,
  Codecs.base62: Base62Codec.standard,
  Codecs.base62LowerFirst: Base62Codec.lowerFirst,
  Codecs.base64: Base64Codec.standard,
  Codecs.base64NoPadding: Base64Codec.standardNoPadding,
  Codecs.base64UrlSafe: Base64Codec.urlSafe,
  Codecs.base64UrlSafeNoPadding: Base64Codec.urlSafeNoPadding,
  Codecs.base64Mime: Base64Codec.mime,
  Codecs.base64Pem: Base64Codec.pem,
  Codecs.base64Imap: Base64Codec.imap,
  Codecs.base64Bcrypt: Base64Codec.bcrypt,
  Codecs.base85: Base85Codec.standard,
  Codecs.base85Git: Base85Codec.git,
  Codecs.base85Ipv6: Base85Codec.ipv6,
  Codecs.z85: Base85Codec.z85,
  Codecs.bech32: Bech32Codec.bech32,
  Codecs.bech32m: Bech32Codec.bech32m,
  Codecs.bech32Lightning: Bech32Codec.lightning,
  Codecs.segwit: SegwitCodec.standard,
  Codecs.punycode: PunycodeCodec.standard,
  Codecs.punycodeDomain: PunycodeCodec.domain,
  Codecs.imapUtf7: ImapUtf7Codec.standard,
  Codecs.imapUtf7Lenient: ImapUtf7Codec.lenient,
  Codecs.percent: PercentCodec.standard,
  Codecs.percentComponent: PercentCodec.component,
  Codecs.percentForm: PercentCodec.form,
  Codecs.quotedPrintable: QuotedPrintableCodec.standard,
  Codecs.quotedPrintableBinary: QuotedPrintableCodec.binary,
  Codecs.quotedPrintableHeader: QuotedPrintableCodec.header,
  Codecs.bigInt: BigIntCodec.lsbFirst,
  Codecs.bigIntMsbFirst: BigIntCodec.msbFirst,
  Codecs.utf8: UTF8Codec.standard,
  Codecs.utf8Lenient: UTF8Codec.lenient,
  Codecs.utf16: UTF16Codec.standard,
  Codecs.utf16Lenient: UTF16Codec(bom: true, allowMalformed: true),
  Codecs.utf16be: UTF16Codec.bigEndian,
  Codecs.utf16beLenient: UTF16Codec(allowMalformed: true),
  Codecs.utf16le: UTF16Codec.littleEndian,
  Codecs.utf16leLenient: UTF16Codec(littleEndian: true, allowMalformed: true),
  Codecs.utf32: UTF32Codec.standard,
  Codecs.utf32Lenient: UTF32Codec(bom: true, allowMalformed: true),
  Codecs.utf32be: UTF32Codec.bigEndian,
  Codecs.utf32beLenient: UTF32Codec(allowMalformed: true),
  Codecs.utf32le: UTF32Codec.littleEndian,
  Codecs.utf32leLenient: UTF32Codec(littleEndian: true, allowMalformed: true),
  Codecs.latin1: ISO8859Codec.standard,
  Codecs.latin1Lenient: ISO8859Codec.lenient,
  Codecs.ascii: ASCIICodec.standard,
  Codecs.asciiLenient: ASCIICodec.lenient,
  Codecs.crypt: CryptFormat(),
  Codecs.pem: PemCodec(),
};

/// Every name in the IANA charset registry of the character encodings,
/// each with the value it names.
const Map<String, Codecs<String, List<int>>> _iana = {
  'UTF-8': Codecs.utf8,
  'csUTF8': Codecs.utf8,
  'UTF-16': Codecs.utf16,
  'csUTF16': Codecs.utf16,
  'UTF-16BE': Codecs.utf16be,
  'csUTF16BE': Codecs.utf16be,
  'UTF-16LE': Codecs.utf16le,
  'csUTF16LE': Codecs.utf16le,
  'UTF-32': Codecs.utf32,
  'csUTF32': Codecs.utf32,
  'UTF-32BE': Codecs.utf32be,
  'csUTF32BE': Codecs.utf32be,
  'UTF-32LE': Codecs.utf32le,
  'csUTF32LE': Codecs.utf32le,
  'ISO_8859-1:1987': Codecs.latin1,
  'iso-ir-100': Codecs.latin1,
  'ISO_8859-1': Codecs.latin1,
  'ISO-8859-1': Codecs.latin1,
  'latin1': Codecs.latin1,
  'l1': Codecs.latin1,
  'IBM819': Codecs.latin1,
  'CP819': Codecs.latin1,
  'csISOLatin1': Codecs.latin1,
  'iso-ir-6': Codecs.ascii,
  'ANSI_X3.4-1968': Codecs.ascii,
  'ANSI_X3.4-1986': Codecs.ascii,
  'ISO_646.irv:1991': Codecs.ascii,
  'ISO646-US': Codecs.ascii,
  'US-ASCII': Codecs.ascii,
  'us': Codecs.ascii,
  'IBM367': Codecs.ascii,
  'cp367': Codecs.ascii,
  'csASCII': Codecs.ascii,
};

/// Domain names for [Codecs.punycodeDomain], whose labels must stay within
/// 63 characters once encoded.
const _domains = [
  '',
  'example.com',
  'münchen.de',
  'bücher.example',
  'пример.испытание',
  'ドメイン名例.jp',
  'a.b.ü.c',
];

/// Password hash strings for [Codecs.crypt].
const _crypts = [
  CryptData('sha256'),
  CryptData('sha256', salt: 'abc'),
  CryptData('md5', salt: 'saltsalt', hash: 'aGFzaA'),
  CryptData(
    'argon2id',
    version: '19',
    params: {'m': '65536', 't': '3', 'p': '4'},
    salt: 'c2FsdHNhbHQ',
    hash: 'aGFzaGhhc2g',
  ),
];

/// A random input for [value] of about [n] elements: bytes, text in the
/// range of its character encoding, or the data of a Bech32, SegWit or crypt
/// string.
Object _input(Codecs<Object?, Object?> value, int n) {
  if (value is Codecs<List<int>, String>) {
    if (value == Codecs.base85Ipv6) return randomBytes(16);
    if (value == Codecs.z85) return randomBytes(n - n % 4);
    return randomBytes(n);
  }
  if (value is Codecs<List<int>, BigInt>) {
    // At least one byte, and no zero byte on the most significant end,
    // which the number drops.
    final bytes = randomBytes(n < 1 ? 1 : n);
    if (bytes.length > 1) {
      bytes[value == Codecs.bigInt ? bytes.length - 1 : 0] |= 1;
    }
    return bytes;
  }
  if (value is Codecs<Bech32Data, String>) {
    // Within the 90 characters of BIP-173, except for Lightning.
    final count = value == Codecs.bech32Lightning ? 3 * n : n % 81;
    return Bech32Data('bc', randomBytes(count).map((b) => b & 31).toList());
  }
  if (value == Codecs.segwit) {
    final version = n % 17;
    final length = version == 0 ? (n.isEven ? 20 : 32) : 2 + n % 39;
    return SegwitAddress(n.isEven ? 'bc' : 'tb', version, randomBytes(length));
  }
  if (value == Codecs.crypt) return _crypts[n % _crypts.length];
  if (value == Codecs.pem) {
    return PemData(n.isEven ? 'PUBLIC KEY' : 'X509 CRL', randomBytes(n));
  }
  if (value == Codecs.punycodeDomain) return _domains[n % _domains.length];
  if (value == Codecs.ascii || value == Codecs.asciiLenient) {
    return String.fromCharCodes(randomBytes(n).map((b) => b & 0x7F));
  }
  if (value == Codecs.latin1 || value == Codecs.latin1Lenient) {
    return String.fromCharCodes(randomBytes(n));
  }
  return String.fromCharCodes(randomCodePoints(n));
}

/// [x] in a form `expect` compares by value: the fields of a [Bech32Data]
/// a [SegwitAddress] or a [PemData], which have no `==` of their own.
Object? _plain(Object? x) => switch (x) {
      Bech32Data d => [d.hrp, d.words],
      SegwitAddress a => [a.hrp, a.version, a.program],
      PemData d => [d.label, d.bytes],
      _ => x,
    };

void main() {
  group('Codecs known answers', () {
    test('every value has the codec instance of its dartdoc', () {
      expect(_codecOf.keys, Codecs.values);
      for (final value in Codecs.values) {
        expect(identical(value.codec, _codecOf[value]), isTrue,
            reason: value.name);
      }
    });

    test('bytes to text', () {
      final bytes = [0xDE, 0xAD, 0xBE, 0xEF];
      expect(Codecs.hex.encode(bytes), 'deadbeef');
      expect(Codecs.hexUpper.encode(bytes), 'DEADBEEF');
      expect(Codecs.binary.encode([5]), '00000101');
      expect(Codecs.base32.encode('fo'.codeUnits), 'MZXQ====');
      expect(Codecs.base32NoPadding.encode('fo'.codeUnits), 'MZXQ');
      expect(Codecs.base64.encode('foobar'.codeUnits), 'Zm9vYmFy');
      expect(Codecs.base64UrlSafeNoPadding.encode([0xFB, 0xFF]), '-_8');
      expect(Codecs.base45.encode('AB'.codeUnits), 'BB8');
      expect(Codecs.z85.encode([0x86, 0x4F, 0xD2, 0x6F]), 'Hello');
      expect(Codecs.percentForm.encode('a b&c'.codeUnits), 'a+b%26c');
      expect(Codecs.quotedPrintable.encode('a=b'.codeUnits), 'a=3Db');
      expect(Codecs.hex.decode('deadbeef'), bytes);
    });

    test('text to bytes', () {
      expect(Codecs.utf8.encode('A€'), [0x41, 0xE2, 0x82, 0xAC]);
      expect(Codecs.utf16.encode('A'), [0xFE, 0xFF, 0x00, 0x41]);
      expect(Codecs.utf16be.encode('A€'), [0x00, 0x41, 0x20, 0xAC]);
      expect(Codecs.utf16le.encode('A€'), [0x41, 0x00, 0xAC, 0x20]);
      expect(Codecs.utf32le.encode('A'), [0x41, 0, 0, 0]);
      expect(Codecs.utf32be.encode('A'), [0, 0, 0, 0x41]);
      expect(Codecs.latin1.encode('é'), [0xE9]);
      expect(Codecs.ascii.encode('Az'), [0x41, 0x7A]);
      expect(Codecs.utf16.decode([0xFF, 0xFE, 0x41, 0x00]), 'A');
      expect(Codecs.latin1.decode([0xE9]), 'é');
    });

    test('text to text', () {
      expect(Codecs.punycode.encode('bücher'), 'bcher-kva');
      expect(Codecs.punycodeDomain.encode('münchen.de'), 'xn--mnchen-3ya.de');
      expect(Codecs.imapUtf7.encode('Entwürfe'), 'Entw&APw-rfe');
      expect(Codecs.imapUtf7.decode('Entw&APw-rfe'), 'Entwürfe');
    });

    test('the lenient values decode malformed input as U+FFFD', () {
      expect(Codecs.utf8Lenient.decode([0x68, 0xFF]), 'h\uFFFD');
      expect(Codecs.utf16Lenient.decode([0xFF, 0xFE, 0x41, 0, 0, 0xD8]),
          'A\uFFFD');
      expect(Codecs.utf16beLenient.decode([0, 0x41, 0]), 'A\uFFFD');
      expect(Codecs.utf16leLenient.decode([0, 0xD8]), '\uFFFD');
      expect(
        Codecs.utf32Lenient
            .decode([0, 0, 0xFE, 0xFF, 0, 0, 0, 0x41, 0, 0, 0xD8, 0]),
        'A\uFFFD',
      );
      expect(Codecs.utf32beLenient.decode([0, 0, 0, 0x41, 0, 0x11, 0, 0]),
          'A\uFFFD');
      expect(Codecs.utf32leLenient.decode([0x41, 0, 0, 0, 0, 0xD8, 0, 0]),
          'A\uFFFD');
      expect(Codecs.latin1Lenient.decode([0x41, 0x100]), 'A\uFFFD');
      expect(Codecs.asciiLenient.decode([0x41, 0x80]), 'A\uFFFD');
      expect(Codecs.imapUtf7Lenient.decode('&Jjo!'), '\u263A!');
    });

    test('the lenient values encode as the strict ones do', () {
      expect(Codecs.utf8Lenient.encode('A€'), [0x41, 0xE2, 0x82, 0xAC]);
      expect(Codecs.utf16Lenient.encode('A'), [0xFE, 0xFF, 0, 0x41]);
      expect(Codecs.utf32leLenient.encode('A'), [0x41, 0, 0, 0]);
      expect(Codecs.latin1Lenient.encode('é'), [0xE9]);
      expect(Codecs.imapUtf7Lenient.encode('Entwürfe'), 'Entw&APw-rfe');
      expect(() => Codecs.utf8Lenient.encode('a\uD800'), throwsFormatException);
      expect(() => Codecs.latin1Lenient.encode('€'), throwsFormatException);
      expect(() => Codecs.asciiLenient.encode('é'), throwsFormatException);
    });

    test('bytes to a number', () {
      expect(Codecs.bigInt.encode([0x03, 0xF1]), BigInt.from(0xF103));
      expect(Codecs.bigIntMsbFirst.encode([0x03, 0xF1]), BigInt.from(0x03F1));
      expect(Codecs.bigInt.decode(BigInt.from(0xF103)), [0x03, 0xF1]);
      expect(Codecs.bigIntMsbFirst.decode(BigInt.from(0x03F1)), [0x03, 0xF1]);
      expect(Codecs.bigInt.decode(BigInt.zero), [0]);
    });

    test('Bech32, SegWit and crypt strings', () {
      final words = Bech32Data.fromBytes('hi', [0x03, 0xF1]);
      expect(Codecs.bech32.encode(words), 'hi1q0cse3x3ss');
      expect(
          Codecs.bech32m.encode(words), toBech32('hi', [0x03, 0xF1], m: true));
      expect(_plain(Codecs.bech32.decode('hi1q0cse3x3ss')), _plain(words));
      // BIP-173: a version 0 witness program of 20 bytes.
      const address = 'bc1qw508d6qejxtdg4y5r3zarvary0c5xw7kv8f3t4';
      final program = fromHex('751e76e8199196d454941c45d1b3a323f1433bd6');
      expect(Codecs.segwit.encode(SegwitAddress('bc', 0, program)), address);
      expect(_plain(Codecs.segwit.decode(address.toUpperCase())),
          ['bc', 0, program]);
      const data = CryptData('sha256', salt: 'abc');
      expect(Codecs.crypt.encode(data), r'$sha256$abc');
      expect(Codecs.crypt.decode(r'$sha256$abc'), data);
      // RFC 4648: the Base-64 of 'foobar'
      const block = '-----BEGIN DATA-----\nZm9vYmFy\n-----END DATA-----\n';
      final bytes = Uint8List.fromList('foobar'.codeUnits);
      expect(Codecs.pem.encode(PemData('DATA', bytes)), block);
      expect(_plain(Codecs.pem.decode(block)), ['DATA', bytes]);
    });

    test('the type arguments are the direction of the codec', () {
      for (final value in Codecs.values) {
        final codec = value.codec;
        if (codec is PunycodeCodec || codec is ImapUtf7Codec) {
          expect(value, isA<Codecs<String, String>>(), reason: value.name);
        } else if (codec is BigIntCodec) {
          expect(value, isA<Codecs<List<int>, BigInt>>(), reason: value.name);
        } else if (codec is Bech32Codec) {
          expect(value, isA<Codecs<Bech32Data, String>>(), reason: value.name);
        } else if (codec is SegwitCodec) {
          expect(value, isA<Codecs<SegwitAddress, String>>(),
              reason: value.name);
        } else if (codec is CryptFormat) {
          expect(value, isA<Codecs<CryptData, String>>(), reason: value.name);
        } else if (codec is PemCodec) {
          expect(value, isA<Codecs<PemData, String>>(), reason: value.name);
        } else if (codec is UTF8Codec ||
            codec is UTF16Codec ||
            codec is UTF32Codec ||
            codec is ISO8859Codec ||
            codec is ASCIICodec) {
          expect(value, isA<Codecs<String, List<int>>>(), reason: value.name);
        } else {
          expect(value, isA<Codecs<List<int>, String>>(), reason: value.name);
        }
      }
    });

    test('the aliases name the values of their type, and no other', () {
      bool isCharset(Codecs<Object?, Object?> value) {
        final codec = value.codec;
        return codec is UTF8Codec ||
            codec is UTF16Codec ||
            codec is UTF32Codec ||
            codec is ISO8859Codec ||
            codec is ASCIICodec;
      }

      bool isTranscoder(Codecs<Object?, Object?> value) =>
          value.codec is PunycodeCodec || value.codec is ImapUtf7Codec;

      bool isByteEncoding(Codecs<Object?, Object?> value) {
        final codec = value.codec;
        return !isCharset(value) &&
            !isTranscoder(value) &&
            codec is! BigIntCodec &&
            codec is! Bech32Codec &&
            codec is! SegwitCodec &&
            codec is! CryptFormat &&
            codec is! PemCodec;
      }

      final charsets = Codecs.values.whereType<Charset>();
      expect(charsets, Codecs.values.where(isCharset));
      expect(charsets, hasLength(18));
      final transcoders = Codecs.values.whereType<Transcoder>();
      expect(transcoders, Codecs.values.where(isTranscoder));
      expect(transcoders, hasLength(4));
      final byteEncodings = Codecs.values.whereType<ByteEncoding>();
      expect(byteEncodings, Codecs.values.where(isByteEncoding));
      expect(byteEncodings, hasLength(40));

      const Charset charset = Codecs.utf8;
      expect(charset.encode('h\u00E9'), [0x68, 0xC3, 0xA9]);
      const ByteEncoding encoding = Codecs.hex;
      expect(encoding.encode([0xDE, 0xAD]), 'dead');
      const Transcoder transcoder = Codecs.punycodeDomain;
      expect(transcoder.encode('m\u00FCnchen.de'), 'xn--mnchen-3ya.de');
    });
  });

  group('Codecs paths agree', () {
    test('encode and decode agree with the codec', () {
      for (final value in Codecs.values) {
        for (int n = 0; n < 40; n++) {
          final input = _input(value, n);
          final encoded = value.encode(input);
          final codec = value.codec;
          final reason = '${value.name} of $input';
          if (input is String && encoded is String) {
            final c = codec as cvt.Codec<String, String>;
            expect(encoded, c.encode(input), reason: reason);
            expect(value.decode(encoded), c.decode(encoded), reason: reason);
          } else if (input is String) {
            final c = codec as IterableCodec;
            final bytes = encoded as List<int>;
            expect(encoded, isA<Uint8List>(), reason: reason);
            expect(bytes, c.encode(input.runes.toList()), reason: reason);
            expect(value.decode(bytes), String.fromCharCodes(c.decode(bytes)),
                reason: reason);
          } else if (encoded is! String || input is! List<int>) {
            // BigInt, Bech32, SegWit and crypt: the codec's own converters.
            expect(_plain(encoded), _plain(codec.encode(input)),
                reason: reason);
            expect(_plain(value.decode(encoded)), _plain(codec.decode(encoded)),
                reason: reason);
          } else {
            final c = codec as IterableCodec;
            final text = encoded;
            expect(text, String.fromCharCodes(c.encode(input)), reason: reason);
            final decoded = value.decode(text);
            expect(decoded, isA<Uint8List>(), reason: reason);
            expect(decoded, c.decode(text.codeUnits), reason: reason);
          }
        }
      }
    });

    test('every list type of the input gives the same text', () {
      for (final value in [Codecs.hex, Codecs.base64, Codecs.percent]) {
        expectInputTypesAgree(value.encode);
      }
      expectInputTypesAgree(Codecs.utf8.decode, make: (n) {
        return cvt.utf8.encode(String.fromCharCodes(randomCodePoints(n)));
      });
    });
  });

  group('Codecs round trip', () {
    test('decode gives back the input of encode', () {
      for (final value in Codecs.values) {
        for (int n = 0; n < 100; n++) {
          final input = _input(value, n);
          expect(_plain(value.decode(value.encode(input))), _plain(input),
              reason: '${value.name} of ${_plain(input)}');
        }
      }
    });
  });

  group('Codecs getByName', () {
    test('finds every value by its name, in any case', () {
      for (final value in Codecs.values) {
        expect(Codecs.getByName(value.name), value);
        expect(Codecs.getByName(value.name.toUpperCase()), value);
        expect(Codecs.getByName(value.name.toLowerCase()), value);
      }
    });

    test('finds a character encoding by its IANA names, in any case', () {
      _iana.forEach((name, value) {
        expect(Codecs.getByName(name), value, reason: name);
        expect(Codecs.getByName(name.toUpperCase()), value, reason: name);
        expect(Codecs.getByName(name.toLowerCase()), value, reason: name);
      });
    });

    test('finds every name dart:convert knows, as the same charset', () {
      const sdkNames = {
        'utf-8': Codecs.utf8,
        'us-ascii': Codecs.ascii,
        'iso-8859-1': Codecs.latin1,
      };
      final names = [..._iana.keys, 'ascii', 'csutf8', 'utf8'];
      for (final name in names) {
        final sdk = cvt.Encoding.getByName(name);
        if (sdk == null) continue;
        expect(Codecs.getByName(name), sdkNames[sdk.name], reason: name);
      }
    });

    test('a charset name gives a codec that decodes bytes', () {
      for (final name in _iana.keys) {
        expect(Codecs.getByName(name), isA<Charset>(), reason: name);
      }
    });

    test('returns null for an unknown name or null', () {
      expect(Codecs.getByName(null), isNull);
      expect(Codecs.getByName(''), isNull);
      expect(Codecs.getByName('utf-7'), isNull);
      expect(Codecs.getByName('base 64'), isNull);
      expect(Codecs.getByName(' utf-8'), isNull);
    });
  });

  group('Codecs rejection', () {
    test('invalid input throws the FormatException of the codec', () {
      expect(() => Codecs.hex.decode('zz'), throwsFormatException);
      expect(() => Codecs.base64.decode('Zm9v!'), throwsFormatException);
      expect(() => Codecs.utf8.decode([0xFF]), throwsFormatException);
      expect(() => Codecs.ascii.encode('é'), throwsFormatException);
      expect(() => Codecs.ascii.decode([0x80]), throwsFormatException);
      expect(() => Codecs.latin1.encode('€'), throwsFormatException);
      expect(() => Codecs.utf16le.decode([0x41]), throwsFormatException);
      expect(() => Codecs.imapUtf7.decode('&Jjo'), throwsFormatException);
      expect(
        () => Codecs.base85Ipv6.encode(Uint8List(15)),
        throwsWith<FormatException>(contains('not 16 bytes')),
      );
      expect(
          () => Codecs.bech32.decode('hi1q0cse3x3sx'), throwsFormatException);
      expect(
          () => Codecs.bech32m.decode('hi1q0cse3x3ss'), throwsFormatException);
      expect(
          () => Codecs.segwit.decode('hi1q0cse3x3ss'), throwsFormatException);
      expect(() => Codecs.bigInt.encode(const []), throwsFormatException);
      expect(
          () => Codecs.bigInt.decode(BigInt.from(-1)), throwsFormatException);
      expect(() => Codecs.crypt.decode('sha256'), throwsFormatException);
    });

    test('invalid data throws an ArgumentError', () {
      expect(() => Codecs.bech32.encode(const Bech32Data('hi', [32])),
          throwsArgumentError);
      expect(() => Codecs.segwit.encode(const SegwitAddress('bc', 0, [1, 2])),
          throwsArgumentError);
      expect(() => Codecs.crypt.encode(const CryptData('No Caps')),
          throwsArgumentError);
    });

    test('a code unit outside ASCII throws, or is skipped where documented',
        () {
      // Above a byte, non-ASCII, lone surrogates, and a surrogate pair.
      const bad = [0x80, 0xFF, 0x100, 0x20AC, 0xD800, 0xDC00, 0xFFFF];
      final inserts = [...bad.map(String.fromCharCode), '\u{1F600}'];
      for (final value in Codecs.values) {
        if (value is! Codecs<List<int>, String>) continue;
        final bytes = randomBytes(value == Codecs.base85Ipv6 ? 16 : 8);
        final text = value.encode(bytes);
        for (int p = 0; p <= text.length; p++) {
          for (final insert in inserts) {
            final s = text.substring(0, p) + insert + text.substring(p);
            final reason = '${value.name}: ${insert.codeUnits} at $p';
            if (value == Codecs.base64Mime || value == Codecs.base64Pem) {
              // RFC 2045, section 6.8: characters outside the alphabet are
              // ignored.
              expect(value.decode(s), bytes, reason: reason);
            } else if (value.codec is QuotedPrintableCodec &&
                insert.codeUnitAt(0) <= 0xFF) {
              // Quoted-printable keeps any other character as its code.
              expect(value.decode(s), contains(insert.codeUnitAt(0)),
                  reason: reason);
            } else {
              expect(() => value.decode(s), throwsFormatException,
                  reason: reason);
            }
          }
        }
      }
    });

    test('an input of the wrong type throws a TypeError', () {
      final Codecs<Object?, Object?> hex = Codecs.hex;
      final Codecs<Object?, Object?> utf8 = Codecs.utf8;
      expect(() => hex.encode('abc'), throwsA(isA<TypeError>()));
      expect(() => hex.decode(const [1, 2]), throwsA(isA<TypeError>()));
      expect(() => utf8.encode(const [1, 2]), throwsA(isA<TypeError>()));
      expect(() => utf8.decode('abc'), throwsA(isA<TypeError>()));
    });
  });
}
