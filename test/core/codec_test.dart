// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:convert' as cvt;
import 'dart:typed_data';

import 'package:convertlib/convertlib.dart';
import 'package:test/test.dart';

class PlusOneCodec extends IterableCodec {
  const PlusOneCodec();

  @override
  Iterable<int> encode(Iterable<int> input) => input.map((e) => (e + 1) & 0xFF);

  @override
  Iterable<int> decode(Iterable<int> input) => input.map((e) => (e - 1) & 0xFF);

  // Not needed for these tests.
  @override
  BitEncoder get encoder => throw UnimplementedError();

  @override
  BitDecoder get decoder => throw UnimplementedError();
}

class IdentityConverter extends BitConverter {
  @override
  final int source;

  @override
  final int target;
  const IdentityConverter(this.source, this.target);

  @override
  Iterable<int> convert(Iterable<int> input) => input;
}

void main() {
  group('IterableCodec convenience methods', () {
    const codec = PlusOneCodec();

    test('round trip with unicode', () {
      final s = String.fromCharCodes([104, 233, 0xD8, 0x3D, 0xDE, 0x42]);
      final enc = codec.encode(s.codeUnits).toList();
      final dec = codec.decode(enc).toList();
      expect(String.fromCharCodes(dec), s);
    });

    test('encodeBuffer works', () {
      final bytes = Uint8List.fromList([0, 1, 254, 255]);
      final out = codec.encodeBuffer(bytes.buffer).toList();
      expect(out, [1, 2, 255, 0]); // wrapped by & 0xFF
    });

    test('decodeBuffer works', () {
      final bytes = Uint8List.fromList([1, 2, 0]);
      final out = codec.decodeBuffer(bytes.buffer).toList();
      expect(out, [0, 1, 255]);
    });

    test('empty inputs', () {
      expect(codec.encode([]).toList(), isEmpty);
      expect(codec.decode(const <int>[]).toList(), isEmpty);
    });
  });

  group('IterableCodec takes any Iterable', () {
    // `encode` and `decode` passed the input to converters that read a List,
    // and threw a TypeError for a Set or a lazy Iterable.
    final bytes = [0x41, 0xE9, 0x00, 0x7F, 0x2D, 0xFA];

    test('Base-64 decodes a where result as dart:convert does', () {
      final text = cvt.base64.encode(bytes); // QekAfy36
      final lazy = text.codeUnits.where((_) => true);
      expect(Base64Codec.standard.decode(lazy), cvt.base64.decode(text));
      expect(Base64Codec.standard.encode(bytes.toSet()), text.codeUnits);
    });

    for (final (name, codec) in <(String, IterableCodec)>[
      ('ASCII', ASCIICodec.standard),
      ('Base-2', Base2Codec.standard),
      ('Base-8', Base8Codec.standard),
      ('Base-16', Base16Codec.lower),
      ('Base-32', Base32Codec.standard),
      ('Base-36', Base36Codec.standard),
      ('Base-45', Base45Codec.standard),
      ('Base-58', Base58Codec.standard),
      ('Base-62', Base62Codec.standard),
      ('Base-64', Base64Codec.standard),
      ('Base-85', Base85Codec.standard),
      ('Latin-1', ISO8859Codec.standard),
      ('percent', PercentCodec.standard),
      ('quoted-printable', QuotedPrintableCodec.standard),
      ('UTF-8', UTF8Codec.standard),
      ('UTF-16', UTF16Codec.standard),
      ('UTF-32', UTF32Codec.standard),
    ]) {
      test('$name: a Set and a lazy map give what the list gives', () {
        // ASCII takes only 7-bit values; UTF-8/16/32 take code points.
        final input = name == 'ASCII' ? [0x41, 0x00, 0x7F, 0x2D] : bytes;
        final encoded = codec.encode(input).toList();
        expect(codec.encode(input.toSet()).toList(), encoded);
        expect(codec.encode(input.map((x) => x)).toList(), encoded);
        expect(codec.decode(encoded.where((_) => true)).toList(), input);
      });
    }
  });

  group('HashlibConverter base class', () {
    test('identity converter preserves data', () {
      const conv = IdentityConverter(8, 8);
      final input = [0, 1, 127, 255];
      final out = conv.convert(input).toList();
      expect(out, input);
    });

    test('source/target properties exposed', () {
      const conv = IdentityConverter(5, 7);
      expect(conv.source, 5);
      expect(conv.target, 7);
    });

    test('convert iterable laziness (multiple iterations consistent)', () {
      const conv = IdentityConverter(8, 8);
      final input = [10, 20, 30];
      final converted = conv.convert(input);
      expect(converted.toList(), [10, 20, 30]);

      input[1] = 99;
      expect(converted.toList(), [10, 99, 30]);
    });
  });
}
