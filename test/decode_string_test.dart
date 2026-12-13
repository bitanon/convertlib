// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:convertlib/convertlib.dart';
import 'package:test/test.dart';

import 'utils.dart';

/// Characters to insert: ASCII outside most alphabets, padding, white space,
/// and code units outside ASCII, a byte and the Basic Multilingual Plane.
const _inserts = [
  '!', '~', '=', ' ', '\n', '%', '_', 'z', //
  'é', 'Ā', '\uD800', '\u{1F600}',
];

/// The bytes of [f], or the message of its [FormatException].
String _outcome(Uint8List Function() f) {
  try {
    return f().join(',');
  } on FormatException catch (e) {
    return 'FormatException: ${e.message}';
  }
}

/// Texts to decode from the valid [text]: itself, every prefix, and each of
/// [_inserts] at up to 48 positions spread over it, both ends included.
Iterable<String> _variants(String text) sync* {
  yield text;
  yield text.toLowerCase();
  yield text.toUpperCase();
  for (int k = 0; k < text.length; k++) {
    yield text.substring(0, k);
  }
  final n = text.length;
  final step = n <= 48 ? 1 : n ~/ 48;
  for (int p = 0; p <= n; p += step) {
    for (final insert in _inserts) {
      yield text.substring(0, p) + insert + text.substring(p);
    }
  }
  for (final insert in _inserts) {
    yield text + insert;
  }
}

void main() {
  group('ByteDecoder.decode', () {
    test('agrees with convert of the code units, for every codec', () {
      for (final value in Codecs.values) {
        final codec = value.codec;
        if (codec is! IterableCodec) continue;
        final decoder = codec.decoder;
        if (decoder is! ByteDecoder) continue;
        final lengths = value == Codecs.base85Ipv6
            ? const [16]
            : [for (int n = 0; n <= 12; n++) n, 31, 64];
        for (final n in lengths) {
          final bytes = randomBytes(value == Codecs.z85 ? n & ~3 : n);
          final text = String.fromCharCodes(codec.encode(bytes));
          for (final s in _variants(text)) {
            expect(
              _outcome(() => decoder.decode(s)),
              _outcome(() => decoder.convert(s.codeUnits)),
              reason: '${value.name}: "$s" ${s.codeUnits}',
            );
          }
        }
      }
    });

    test('decodes valid text to its bytes, for every codec', () {
      for (final value in Codecs.values) {
        final codec = value.codec;
        if (codec is! IterableCodec || codec.decoder is! ByteDecoder) continue;
        final decoder = codec.decoder as ByteDecoder;
        for (int n = 0; n < 100; n++) {
          final size = value == Codecs.base85Ipv6
              ? 16
              : (value == Codecs.z85 ? n & ~3 : n);
          final bytes = randomBytes(size);
          final text = String.fromCharCodes(codec.encode(bytes));
          expect(decoder.decode(text), bytes, reason: '${value.name}: $text');
        }
      }
    });

    test('the default is convert of the code units', () {
      const decoder = AlphabetDecoder(
        bits: 4,
        alphabet: [
          -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, //
          -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1,
          -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1,
          0, 1, 2, 3, 4, 5, 6, 7, 8, 9,
        ],
      );
      expect(decoder.decode('0918'), [0x09, 0x18]);
      expect(() => decoder.decode('0A'), throwsFormatException);
    });
  });
}
