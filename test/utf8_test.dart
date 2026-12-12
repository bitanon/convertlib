// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:convert';
import 'dart:typed_data';

import 'package:convertlib/src/codecs/utf8/utf8.dart';
import 'package:convertlib/src/utf8.dart';
import 'package:test/test.dart';

import 'utils.dart';

void main() {
  group('UTF-8 known answers', () {
    test('ππππππππ', () {
      var test = r"ππππππππ";
      var actual = Utf8Encoder().convert(test);
      var mine = toUtf8(test);
      expect(mine, equals(actual));
      var decoded = fromUtf8(mine);
      expect(decoded, equals(test));
    });

    test('2-byte sequences where continuation payload bits are zero', () {
      // Regression for a missing `& 0x3F` in the 2-byte decoder path:
      // C4 80 must decode to U+0100, not U+0180. Expected values verified
      // against RFC-3629 and `dart:convert`.
      expect(
        fromUtf8(Uint8List.fromList([0xC4, 0x80])),
        String.fromCharCodes([0x100]),
      );
      expect(
        toUtf8(String.fromCharCodes([0x100])),
        [0xC4, 0x80],
      );
      // Cover both sides of every flag-bit boundary in the 2-byte range.
      for (var cp in [0x80, 0xA9, 0xFF, 0x100, 0x141, 0x180, 0x7C0, 0x7FF]) {
        var s = String.fromCharCodes([cp]);
        var enc = Utf8Encoder().convert(s);
        expect(toUtf8(s), equals(enc), reason: 'U+${cp.toRadixString(16)}');
        expect(fromUtf8(enc), equals(s), reason: 'U+${cp.toRadixString(16)}');
      }
    });

    test('ASCII characters', () {
      var test = "Hello, World!";
      var actual = Utf8Encoder().convert(test);
      var mine = toUtf8(test);
      expect(mine, equals(actual));
      var decoded = fromUtf8(mine);
      expect(decoded, equals(test));
    });

    test('2-byte UTF-8 characters', () {
      var test = "éüçñ";
      var actual = Utf8Encoder().convert(test);
      var mine = toUtf8(test);
      expect(mine, equals(actual));
      var decoded = fromUtf8(mine);
      expect(decoded, equals(test));
    });

    test('3-byte UTF-8 characters', () {
      var test = "हिन्दी中文";
      var actual = Utf8Encoder().convert(test);
      var mine = toUtf8(test);
      expect(mine, equals(actual));
      var decoded = fromUtf8(mine);
      expect(decoded, equals(test));
    });

    test('4-byte UTF-8 characters (emoji)', () {
      var test = "😀💡🦄";
      var actual = Utf8Encoder().convert(test);
      var mine = toUtf8(test);
      expect(mine, equals(actual));
      var decoded = fromUtf8(mine);
      expect(decoded, equals(test));
    });

    test('Maximum valid code point (0x10FFFF) encodes/decodes correctly', () {
      var test = String.fromCharCodes([0x10FFFF]);
      var actual = Utf8Encoder().convert(test);
      var mine = toUtf8(test);
      expect(mine, equals(actual));
      var decoded = fromUtf8(mine);
      expect(decoded, equals(test));
    });

    test('Boundary values for each UTF-8 range', () {
      var codePoints = [0x7F, 0x80, 0x7FF, 0x800, 0xFFFF, 0x10000, 0x10FFFF];
      for (var cp in codePoints) {
        var test = String.fromCharCodes([cp]);
        var actual = Utf8Encoder().convert(test);
        var mine = toUtf8(test);
        expect(mine, equals(actual), reason: 'Encoding: $cp');
        var decoded = fromUtf8(mine);
        expect(decoded, equals(test), reason: 'Decoding: $cp');
      }
    });

    test('Empty string', () {
      var test = "";
      var actual = Utf8Encoder().convert(test);
      var mine = toUtf8(test);
      expect(mine, equals(actual));
      var decoded = fromUtf8(mine);
      expect(decoded, equals(test));
    });

    test('Surrogate pairs are encoded/decoded correctly', () {
      // Dart uses UTF-16, so surrogate pairs for emoji
      var test = String.fromCharCodes([0xD83D, 0xDE00]); // 😀
      var actual = Utf8Encoder().convert(test);
      var mine = toUtf8(test);
      expect(mine, equals(actual));
      var decoded = fromUtf8(mine);
      expect(decoded, equals(test));
    });

    test('a leading byte order mark EF BB BF is kept as U+FEFF', () {
      // The decoder does no signature handling, so the BOM is an ordinary
      // character, as in Python: b'\xef\xbb\xbfA'.decode('utf-8') is
      // '﻿A' (only 'utf-8-sig' strips it). `dart:convert` strips it,
      // so the short-input shortcut must not see it. Lengths 3 to 127 took
      // that shortcut; 128 did not.
      const bom = [0xEF, 0xBB, 0xBF];
      var tails = {
        '': <int>[],
        'é': [0xC3, 0xA9],
        'A' * 124: List.filled(124, 0x41),
        'A' * 125: List.filled(125, 0x41),
      };
      tails.forEach((text, tail) {
        var bytes = Uint8List.fromList([...bom, ...tail]);
        var reason = 'length ${bytes.length}';
        expect(fromUtf8(bytes), '﻿$text', reason: reason);
        expect(
          fromUtf8(bytes, allowMalformed: true),
          '﻿$text',
          reason: reason,
        );
      });
    });
  });

  group('UTF-8 encoder', () {
    final encoder = UTF8Codec.standard.encoder;

    // `convert` takes code points and has its own loop, separate from
    // `encode`, which reads a String. Expected bytes are from dart:convert.
    test('convert encodes code points of every length', () {
      for (final s in [
        '',
        'AZ',
        'Aé',
        'A中',
        'A\u{1F600}Z',
        'The quick brown fox, café 日本 \u{1F600}.'
      ]) {
        expect(encoder.convert(s.runes.toList()), utf8.encode(s), reason: s);
      }
    });

    test('encoder source', () {
      expect(encoder.source, 32);
    });

    test('encoder target', () {
      expect(encoder.target, 8);
    });

    test('Negative code unit throws FormatException', () {
      expect(
        () => encoder.convert([-1]),
        throwsWith<FormatException>('FormatException: Negative code -1 at 0'),
      );
    });

    test('with unpaired low surrogate', () {
      expect(
        () => encoder.convert([0xDC00]),
        throwsWith<FormatException>(
            'FormatException: Unpaired low surrogate 56320 at 0'),
      );
    });

    test('with unpaired high surrogate', () {
      expect(
        () => encoder.convert([0xD801]),
        throwsWith<FormatException>(
            'FormatException: Unpaired high surrogate 55297 at 0'),
      );
    });

    test('with invalid surrogate pair with low value', () {
      expect(
        () => encoder.convert([0xD805, 0xDB00]),
        throwsWith<FormatException>(
            'FormatException: Invalid surrogate pair (55301, 56064) at 1'),
      );
    });

    test('with invalid surrogate pair with high value', () {
      expect(
        () => encoder.convert([0xD805, 0xEFFF]),
        throwsWith<FormatException>(
            'FormatException: Invalid surrogate pair (55301, 61439) at 1'),
      );
    });

    test('with value exceeding range', () {
      expect(
        () => encoder.convert([0x110000]),
        throwsWith<FormatException>(
            'FormatException: Invalid code 1114112 at 0'),
      );
    });

    test('with empty input for decoder returns empty list', () {
      expect(encoder.convert([]), isEmpty);
    });

    // Regression: the 3-byte branch used to lack an upper bound, so a scalar
    // code point >= U+10000 fed to `convert` (a documented `source: 32`
    // input) was force-fit into 3 bytes and produced invalid UTF-8 (e.g.
    // U+1F600 emitted the byte 0xFF). The 4-byte path was only reachable via
    // a UTF-16 surrogate pair, never a scalar astral value. The external
    // oracle here is `dart:convert`'s `utf8.encode`.
    group('scalar code point >= U+10000 uses the 4-byte form', () {
      const scalars = <int>[
        0x10000, // first 4-byte scalar
        0x1F600, // 😀, whose broken output contained the invalid byte 0xFF
        0x1D11E, // 𝄞 musical symbol G clef
        0x10FFFF, // last valid code point
      ];
      for (final cp in scalars) {
        test('U+${cp.toRadixString(16)}', () {
          final expected = utf8.encode(String.fromCharCode(cp));
          expect(encoder.convert([cp]), equals(expected));
          // And it must round-trip back to the same scalar.
          expect(
            UTF8Codec.standard.decoder.convert(encoder.convert([cp])),
            equals([cp]),
          );
        });
      }
    });
  });

  group('UTF-8 decoder', () {
    final decoder = UTF8Codec.standard.decoder;

    test('source', () {
      expect(decoder.source, 8);
    });

    test('target', () {
      expect(decoder.target, 32);
    });

    // decode() skips a leading ASCII run byte by byte for the first 8 bytes,
    // then through an aligned Uint32List or Uint64List view (on the VM, and
    // on wasm from 256 bytes). Cover views at every 8-byte alignment, short
    // and long lengths, and a non-ASCII sequence (or an invalid byte) at
    // every position in them, against dart:convert.
    group('ASCII prefix scan', () {
      final lengths = [
        for (int n = 0; n <= 40; n++) n,
        for (int n = 56; n <= 72; n++) n, // the short-input loop ends at 64
        for (int n = 248; n <= 300; n++) n,
      ];

      Uint8List viewAt(List<int> bytes, int offset) {
        final buf = Uint8List(bytes.length + offset + 4);
        buf.setRange(offset, offset + bytes.length, bytes);
        return Uint8List.view(buf.buffer, offset, bytes.length);
      }

      test('all ASCII, every offset and length', () {
        for (int off = 0; off < 8; off++) {
          for (final n in lengths) {
            final bytes = List<int>.generate(n, (i) => 0x20 + (i % 0x5F));
            final v = viewAt(bytes, off);
            expect(decoder.decode(v), utf8.decode(bytes),
                reason: 'offset $off length $n');
          }
        }
      });
      test('one non-ASCII sequence at every position', () {
        for (final seq in [
          [0xC3, 0xA9], // U+00E9
          [0xE2, 0x82, 0xAC], // U+20AC
          [0xF0, 0x9F, 0x98, 0x80], // U+1F600
          [0x80], // stray continuation byte: invalid
          [0xFF], // never valid in UTF-8
        ]) {
          for (int off = 0; off < 8; off++) {
            for (final at in lengths) {
              final bytes = [
                ...List<int>.filled(at, 0x61),
                ...seq,
                ...List<int>.filled(3, 0x62),
              ];
              final v = viewAt(bytes, off);
              String? want, got;
              try {
                want = utf8.decode(bytes);
              } on FormatException {
                want = null;
              }
              try {
                got = decoder.decode(v);
              } on FormatException {
                got = null;
              }
              expect(got, want, reason: '$seq at $at, offset $off');
            }
          }
        }
      });
    });

    // Regression: a plain List<int> used to go through Uint8List.fromList,
    // which clips each element to its low 8 bits, so [0x141] decoded as "A".
    // dart:convert rejects every one of these inputs.
    group('rejects elements outside 0..255', () {
      for (final (input, message) in [
        ([0x141], 'FormatException: Invalid byte 321 at 0'),
        ([0x100], 'FormatException: Invalid byte 256 at 0'),
        ([-1], 'FormatException: Invalid byte -1 at 0'),
        // 0x1C3 clips to 0xC3, a valid lead byte
        ([0x41, 0x1C3, 0xA9], 'FormatException: Invalid byte 451 at 1'),
      ]) {
        test('$input', () {
          expect(() => utf8.decode(input), throwsFormatException);
          expect(() => fromUtf8(input), throwsWith<FormatException>(message));
          expect(() => decoder.convert(input),
              throwsWith<FormatException>(message));
          expect(() => decoder.decode(input),
              throwsWith<FormatException>(message));
          expect(tryFromUtf8(input), isNull);
        });
      }
      test('plain List<int> within range still decodes (ASCII prefix)', () {
        expect(fromUtf8(List<int>.filled(40, 0x41)), 'A' * 40);
      });
      test('plain List<int> within range still decodes', () {
        expect(fromUtf8(<int>[0x41, 0xC3, 0xA9]), 'Aé');
        expect(decoder.convert(<int>[0x41, 0xC3, 0xA9]), [0x41, 0xE9]);
      });
    });

    // Each input ends with the offending byte, so its position is the last
    // index. The cases reach it after each kind of run in `convert`.
    void rejectsLast(String message, List<List<int>> inputs) {
      for (final input in inputs) {
        final x = input.last, p = input.length - 1;
        test('$input', () {
          expect(() => utf8.decode(input), throwsFormatException);
          expect(
            () => decoder.convert(input),
            throwsWith<FormatException>('FormatException: $message $x at $p'),
          );
          expect(
            () => decoder.decode(input),
            throwsWith<FormatException>('FormatException: $message $x at $p'),
          );
          expect(tryFromUtf8(input), isNull);
        });
      }
    }

    // A continuation byte (0x80..0xBF) is never a valid lead byte
    // (RFC 3629, section 3).
    group('rejects an unexpected continuation byte', () {
      rejectsLast('Unexpected continuation byte', [
        [0x80], // at the start
        [0xBF], // top of the range
        [0x41, 0x80], // after ASCII
        [0xC3, 0xA9, 0x80], // after "é" (2-byte)
        [0xE4, 0xB8, 0xAD, 0xBF], // after "中" (3-byte)
        [0xF0, 0x9F, 0x98, 0x80, 0x80], // after "😀" (4-byte)
      ]);
    });

    // 0xF8..0xFF never appear in UTF-8 (RFC 3629, section 1): 0xF8..0xFD were
    // RFC 2279's 5- and 6-byte leads, and 0xFE/0xFF were never valid.
    group('rejects an invalid lead byte', () {
      rejectsLast('Invalid lead byte', [
        [0xF8], // old 5-byte lead
        [0xFB],
        [0xFC], // old 6-byte lead
        [0xFD],
        [0xFE], // never valid
        [0xFF],
        [0x41, 0xF8], // after ASCII
        [0xC3, 0xA9, 0xFC], // after "é" (2-byte)
        [0xE4, 0xB8, 0xAD, 0xFE], // after "中" (3-byte)
        [0xF0, 0x9F, 0x98, 0x80, 0xFF], // after "😀" (4-byte)
      ]);
    });

    // The decoder has a fast path for all but the last 3 bytes and a
    // checked loop for the rest. These sequences end in the last 3 bytes,
    // so the checked loop decodes or rejects them. Expected values come
    // from dart:convert.
    group('sequences in the last 3 bytes', () {
      for (final input in [
        [0x41, 0x42, 0xC3, 0xA9], // "ABé"
        [0x41, 0xE4, 0xB8, 0xAD], // "A中"
        [0x41, 0x42, 0x43, 0xC3, 0xA9], // "ABCé"
      ]) {
        test('decodes $input', () {
          final expected = utf8.decode(input);
          expect(decoder.decode(input), expected);
          expect(decoder.convert(input), expected.runes.toList());
        });
      }
      for (final input in [
        [0x41, 0x42, 0x43, 0xC3], // 2-byte, 1 of 2
        [0x41, 0x42, 0x43, 0xE4], // 3-byte, 1 of 3
        [0x41, 0x42, 0xE4, 0xB8], // 3-byte, 2 of 3
        [0x41, 0x42, 0x43, 0xF0], // 4-byte, 1 of 4
        [0x41, 0x42, 0xF0, 0x9F], // 4-byte, 2 of 4
        [0x41, 0xF0, 0x9F, 0x98], // 4-byte, 3 of 4
      ]) {
        test('rejects truncated $input', () {
          expect(() => utf8.decode(input), throwsFormatException);
          expect(
              () => decoder.decode(input),
              throwsWith<FormatException>(
                  'FormatException: Insufficient input'));
          expect(
              () => decoder.convert(input),
              throwsWith<FormatException>(
                  'FormatException: Insufficient input'));
        });
      }
    });

    // The fast path stops at an invalid sequence and the checked loop
    // reports it, so a rejection must carry the same message wherever the
    // sequence sits. U+110000 (0xF4 0x90 0x80 0x80) is above the Unicode
    // range (RFC 3629, section 3).
    test('rejects U+110000 with the same message at any position', () {
      for (final prefix in [
        <int>[],
        [0x41],
        List<int>.filled(40, 0x41),
        [0xC3, 0xA9, 0x41],
      ]) {
        final input = [...prefix, 0xF4, 0x90, 0x80, 0x80, 0x41, 0x41];
        final at = prefix.length + 3;
        expect(() => utf8.decode(input), throwsFormatException);
        for (final f in <Object Function()>[
          () => decoder.convert(input),
          () => decoder.decode(input),
        ]) {
          expect(
            f,
            throwsWith<FormatException>(
                'FormatException: Above U+10FFFF at $at'),
          );
        }
      }
    });

    test('convert decodes pure ASCII to code points', () {
      // Exercises the ASCII branch and the `n == len` fast return.
      expect(decoder.convert('AB'.codeUnits), equals([0x41, 0x42]));
    });

    test('convert decodes mixed multi-byte sequences to code points', () {
      // "A" (1) + "é" (2) + "中" (3) + "😀" (4); the output is shorter than
      // the input, exercising the `sublist(0, n)` return.
      expect(decoder.convert(toUtf8('Aé中😀')),
          equals([0x41, 0xE9, 0x4E2D, 0x1F600]));
    });

    test(
        'convert with insufficient input after the first 4-byte '
        'continuation', () {
      expect(
        () => decoder.convert([0xF0, 0x90]),
        throwsWith<FormatException>('FormatException: Insufficient input'),
      );
    });

    test('with insufficient input for 2-byte sequence', () {
      expect(
        () => decoder.convert([0xC2]),
        throwsWith<FormatException>('FormatException: Insufficient input'),
      );
    });

    test('with invalid continuation byte at 1 for 2-byte sequence', () {
      expect(
        () => decoder.convert([0xC2, 0xC2]),
        throwsWith<FormatException>(
            'FormatException: Invalid continuation byte 194 at 1'),
      );
    });

    test('with insufficient input for 3-byte sequence', () {
      expect(
        () => decoder.convert([0xE1, 0x80]),
        throwsWith<FormatException>('FormatException: Insufficient input'),
      );
    });

    test('with invalid continuation byte at 1 for 3-byte sequence', () {
      expect(
        () => decoder.convert([0xE1, 0x41, 0x80]),
        throwsWith<FormatException>(
            'FormatException: Invalid continuation byte 65 at 1'),
      );
    });

    test('with invalid continuation byte at 2 for 3-byte sequence', () {
      expect(
        () => decoder.convert([0xE1, 0x80, 0x41]),
        throwsWith<FormatException>(
            'FormatException: Invalid continuation byte 65 at 2'),
      );
    });

    test('with overlong 3-byte sequence', () {
      expect(
        () => decoder.convert([0xE0, 0x80, 0xAF]),
        throwsWith<FormatException>(
            'FormatException: Overlong 3-byte sequence at 0'),
      );
    });

    test('with invalid surrogate for 3-byte', () {
      expect(
        () => decoder.convert([0xED, 0xA1, 0x80]),
        throwsWith<FormatException>(
            'FormatException: Invalid surrogate 55360 at 0'),
      );
    });

    test('with insufficient input for 4-byte sequence', () {
      expect(
        () => decoder.convert([0xF0, 0x90, 0x80]),
        throwsWith<FormatException>('FormatException: Insufficient input'),
      );
    });

    test('with invalid 4-byte lead', () {
      expect(
        () => decoder.convert([0xF5, 0x80, 0x80, 0x80]),
        throwsWith<FormatException>(
            'FormatException: Invalid 4-byte lead 245 at 0'),
      );
    });

    test('with overlong 4-byte sequence', () {
      expect(
        () => decoder.convert([0xF0, 0x8F, 0x80, 0x80]),
        throwsWith<FormatException>(
            'FormatException: Overlong 4-byte sequence at 0'),
      );
    });

    test('with invalid continuation byte at 1 for 4-byte sequence', () {
      expect(
        () => decoder.convert([0xF0, 0x41, 0x80, 0x80]),
        throwsWith<FormatException>(
            'FormatException: Invalid continuation byte 65 at 1'),
      );
    });

    test('with invalid continuation byte at 2 for 4-byte sequence', () {
      expect(
        () => decoder.convert([0xF0, 0x90, 0x41, 0x80]),
        throwsWith<FormatException>(
            'FormatException: Invalid continuation byte 65 at 2'),
      );
    });

    test('with invalid continuation byte at 3 for 4-byte sequence', () {
      expect(
        () => decoder.convert([0xF0, 0x90, 0x80, 0x41]),
        throwsWith<FormatException>(
            'FormatException: Invalid continuation byte 65 at 3'),
      );
    });

    test('with value above U+10FFFF', () {
      expect(
        () => decoder.convert([0xF4, 0x90, 0x80, 0x80]),
        throwsWith<FormatException>('FormatException: Above U+10FFFF at 3'),
      );
    });

    test('with invalid UTF-8 sequence throws FormatException', () {
      // Invalid continuation byte (should start with 10xxxxxx)
      var invalid = [0xC2, 0x41];
      expect(
        () => decoder.convert(invalid),
        throwsWith<FormatException>(
            'FormatException: Invalid continuation byte 65 at 1'),
      );
    });

    test('with overlong encoding is rejected', () {
      // Overlong encoding for ASCII 'A' (should be 0x41, not 0xC1 0x81)
      var overlong = [0xC1, 0x81];
      expect(
        () => decoder.convert(overlong),
        throwsWith<FormatException>(
            'FormatException: Overlong 2-byte sequence at 0'),
      );
    });

    test('with code points above Unicode range are rejected', () {
      // 0x11FFFF is above valid Unicode range
      var invalid = [0xF4, 0x90, 0x80, 0x80];
      expect(
        () => decoder.convert(invalid),
        throwsWith<FormatException>('FormatException: Above U+10FFFF at 3'),
      );
    });

    test('with 5 or more bytes', () {
      expect(
        () => decoder.convert([0xF8]),
        throwsWith<FormatException>(
            'FormatException: Invalid lead byte 248 at 0'),
      );
    });
  });

  group('UTF-8 RFC 3629 and Kuhn stress-test known answers', () {
    // Canonical known-answer vectors. Valid encodings are taken from
    // RFC 3629 (https://www.rfc-editor.org/rfc/rfc3629) and Markus Kuhn's
    // UTF-8 decoder capability and stress test
    // (https://www.cl.cam.ac.uk/~mgk25/ucs/examples/UTF-8-test.txt). The
    // expected byte sequences are the canonical UTF-8 encodings; the
    // malformed sequences below MUST be rejected.

    // Well-known single-character encodings (code point -> canonical bytes).
    final validVectors = <String, List<int>>{
      'U+0024 DOLLAR SIGN': [0x24],
      'U+00A3 POUND SIGN': [0xC2, 0xA3],
      'U+20AC EURO SIGN': [0xE2, 0x82, 0xAC],
      'U+0939 DEVANAGARI LETTER HA': [0xE0, 0xA4, 0xB9],
      'U+D55C HANGUL SYLLABLE HAN': [0xED, 0x95, 0x9C],
      'U+10348 GOTHIC LETTER HWAIR': [0xF0, 0x90, 0x8D, 0x88],
    };
    final validCodePoints = <String, int>{
      'U+0024 DOLLAR SIGN': 0x24,
      'U+00A3 POUND SIGN': 0xA3,
      'U+20AC EURO SIGN': 0x20AC,
      'U+0939 DEVANAGARI LETTER HA': 0x0939,
      'U+D55C HANGUL SYLLABLE HAN': 0xD55C,
      'U+10348 GOTHIC LETTER HWAIR': 0x10348,
    };
    validVectors.forEach((name, bytes) {
      test('$name encodes to canonical bytes', () {
        var text = String.fromCharCodes([validCodePoints[name]!]);
        expect(toUtf8(text), equals(bytes));
      });
      test('$name decodes from canonical bytes', () {
        expect(
          fromUtf8(Uint8List.fromList(bytes)),
          equals(String.fromCharCodes([validCodePoints[name]!])),
        );
      });
    });

    test('Kuhn "κόσμε" round-trips against canonical bytes', () {
      // κ U+03BA, ό U+1F79, σ U+03C3, μ U+03BC, ε U+03B5.
      const codePoints = [0x03BA, 0x1F79, 0x03C3, 0x03BC, 0x03B5];
      const bytes = [
        0xCE, 0xBA, //
        0xE1, 0xBD, 0xB9, //
        0xCF, 0x83, //
        0xCE, 0xBC, //
        0xCE, 0xB5,
      ];
      var text = String.fromCharCodes(codePoints);
      expect(toUtf8(text), equals(bytes));
      expect(fromUtf8(Uint8List.fromList(bytes)), equals(text));
    });

    // RFC 3629 sequence-length boundaries: the first and last code point of
    // each of the four UTF-8 sequence lengths, with explicit byte vectors.
    final boundaryVectors = <String, List<int>>{
      'U+0000 (first 1-byte)': [0x00],
      'U+007F (last 1-byte)': [0x7F],
      'U+0080 (first 2-byte)': [0xC2, 0x80],
      'U+07FF (last 2-byte)': [0xDF, 0xBF],
      'U+0800 (first 3-byte)': [0xE0, 0xA0, 0x80],
      'U+FFFF (last 3-byte)': [0xEF, 0xBF, 0xBF],
      'U+10000 (first 4-byte)': [0xF0, 0x90, 0x80, 0x80],
      'U+10FFFF (last 4-byte)': [0xF4, 0x8F, 0xBF, 0xBF],
    };
    final boundaryCodePoints = <String, int>{
      'U+0000 (first 1-byte)': 0x0000,
      'U+007F (last 1-byte)': 0x007F,
      'U+0080 (first 2-byte)': 0x0080,
      'U+07FF (last 2-byte)': 0x07FF,
      'U+0800 (first 3-byte)': 0x0800,
      'U+FFFF (last 3-byte)': 0xFFFF,
      'U+10000 (first 4-byte)': 0x10000,
      'U+10FFFF (last 4-byte)': 0x10FFFF,
    };
    boundaryVectors.forEach((name, bytes) {
      test('$name has canonical byte encoding', () {
        var text = String.fromCharCodes([boundaryCodePoints[name]!]);
        expect(toUtf8(text), equals(bytes));
        expect(
          fromUtf8(Uint8List.fromList(bytes)),
          equals(text),
        );
      });
    });

    // Malformed sequences from Kuhn's stress test that MUST be rejected.
    // [0xE0,0x80,0xAF] (overlong '/') is omitted here as it is already
    // asserted verbatim in the Decoder / decodeToString groups.
    final malformed = <String, (List<int>, String)>{
      "overlong 2-byte '/' (0xC0 0xAF)": (
        [0xC0, 0xAF],
        'Overlong 2-byte sequence at 0'
      ),
      "overlong 4-byte '/' (0xF0 0x80 0x80 0xAF)": (
        [0xF0, 0x80, 0x80, 0xAF],
        'Overlong 4-byte sequence at 0'
      ),
      'overlong NUL (0xC0 0x80)': (
        [0xC0, 0x80],
        'Overlong 2-byte sequence at 0'
      ),
      'lone 2-byte start byte (0xC0)': (
        [0xC0],
        'Overlong 2-byte sequence at 0'
      ),
      'lone 3-byte start byte (0xE0)': ([0xE0], 'Insufficient input'),
      'lone 4-byte start byte (0xF0)': ([0xF0], 'Insufficient input'),
      'max overlong 2-byte (0xC1 0xBF)': (
        [0xC1, 0xBF],
        'Overlong 2-byte sequence at 0'
      ),
      'max overlong 3-byte (0xE0 0x9F 0xBF)': (
        [0xE0, 0x9F, 0xBF],
        'Overlong 3-byte sequence at 0'
      ),
      'max overlong 4-byte (0xF0 0x8F 0xBF 0xBF)': (
        [0xF0, 0x8F, 0xBF, 0xBF],
        'Overlong 4-byte sequence at 0'
      ),
      'UTF-16 surrogate U+D800 (0xED 0xA0 0x80)': (
        [0xED, 0xA0, 0x80],
        'Invalid surrogate 55296 at 0'
      ),
      'UTF-16 surrogate U+DFFF (0xED 0xBF 0xBF)': (
        [0xED, 0xBF, 0xBF],
        'Invalid surrogate 57343 at 0'
      ),
    };
    malformed.forEach((name, input) {
      final (bytes, message) = input;
      test('$name is rejected', () {
        expect(
          () => fromUtf8(Uint8List.fromList(bytes)),
          throwsWith<FormatException>('FormatException: $message'),
        );
      });
    });
  });

  group('UTF-8 round trip', () {
    test('encoding <-> decoding', () {
      for (int i = 0; i < 100; ++i) {
        var b = randomCodePoints(i);
        var test = String.fromCharCodes(b);
        var actual = Utf8Encoder().convert(test);
        var mine = toUtf8(test);
        expect(mine, equals(actual), reason: 'Encoding: #$i');
        var decoded = fromUtf8(mine);
        expect(decoded, equals(test), reason: 'Decoding: #$i');
      }
    });
  });

  group('UTF-8 paths agree', () {
    test('input types agree: fromUtf8(b, allowMalformed: true)', () {
      expectInputTypesAgree((b) => fromUtf8(b, allowMalformed: true));
    });

    test('input types agree: toUtf8 of random code points', () {
      for (int n = 0; n < 40; n++) {
        final s = String.fromCharCodes(randomCodePoints(n));
        expect(toUtf8(s), UTF8Codec.standard.encoder.convert(s.runes.toList()),
            reason: s);
      }
    });
  });

  group('UTF-8 decodeToString', () {
    // Mirrors the Decoder malformed-input tests through `fromUtf8`, which
    // uses `decodeToString` instead of `convert`. Each bad sequence is
    // placed both in the bulk region (surrounded by ASCII, so a full
    // 4-byte read is in range) and at the very end (the checked tail).
    const ascii = [0x41, 0x42, 0x43, 0x44, 0x45, 0x46, 0x47, 0x48];
    // The bad sequence starts at index 8 (after the ASCII prefix). In the
    // bulk region a trailing ASCII byte follows, so a truncated multi-byte
    // sequence reports the following ASCII byte as an invalid continuation;
    // at the tail the same sequence runs out of input instead.
    final badSequences = {
      'truncated 2-byte sequence': _BadSeq(
        [0xC2],
        'Invalid continuation byte 65 at 9',
        'Insufficient input',
      ),
      'invalid continuation byte for 2-byte sequence': _BadSeq(
        [0xC2, 0xC2],
        'Invalid continuation byte 194 at 9',
        'Invalid continuation byte 194 at 9',
      ),
      'overlong 2-byte sequence': _BadSeq(
        [0xC1, 0x81],
        'Overlong 2-byte sequence at 8',
        'Overlong 2-byte sequence at 8',
      ),
      'lone continuation byte': _BadSeq(
        [0x80],
        'Unexpected continuation byte 128 at 8',
        'Unexpected continuation byte 128 at 8',
      ),
      'truncated 3-byte sequence': _BadSeq(
        [0xE1, 0x80],
        'Invalid continuation byte 65 at 10',
        'Insufficient input',
      ),
      'invalid continuation byte at 1 for 3-byte sequence': _BadSeq(
        [0xE1, 0x41, 0x80],
        'Invalid continuation byte 65 at 9',
        'Invalid continuation byte 65 at 9',
      ),
      'invalid continuation byte at 2 for 3-byte sequence': _BadSeq(
        [0xE1, 0x80, 0x41],
        'Invalid continuation byte 65 at 10',
        'Invalid continuation byte 65 at 10',
      ),
      'overlong 3-byte sequence': _BadSeq(
        [0xE0, 0x80, 0xAF],
        'Overlong 3-byte sequence at 8',
        'Overlong 3-byte sequence at 8',
      ),
      'surrogate in 3-byte sequence': _BadSeq(
        [0xED, 0xA1, 0x80],
        'Invalid surrogate 55360 at 8',
        'Invalid surrogate 55360 at 8',
      ),
      'truncated 4-byte sequence': _BadSeq(
        [0xF0, 0x90, 0x80],
        'Invalid continuation byte 65 at 11',
        'Insufficient input',
      ),
      'invalid 4-byte lead': _BadSeq(
        [0xF5, 0x80, 0x80, 0x80],
        'Invalid 4-byte lead 245 at 8',
        'Invalid 4-byte lead 245 at 8',
      ),
      'overlong 4-byte sequence': _BadSeq(
        [0xF0, 0x8F, 0x80, 0x80],
        'Overlong 4-byte sequence at 8',
        'Overlong 4-byte sequence at 8',
      ),
      'invalid continuation byte at 1 for 4-byte sequence': _BadSeq(
        [0xF0, 0x41, 0x80, 0x80],
        'Invalid continuation byte 65 at 9',
        'Invalid continuation byte 65 at 9',
      ),
      'invalid continuation byte at 2 for 4-byte sequence': _BadSeq(
        [0xF0, 0x90, 0x41, 0x80],
        'Invalid continuation byte 65 at 10',
        'Invalid continuation byte 65 at 10',
      ),
      'invalid continuation byte at 3 for 4-byte sequence': _BadSeq(
        [0xF0, 0x90, 0x80, 0x41],
        'Invalid continuation byte 65 at 11',
        'Invalid continuation byte 65 at 11',
      ),
      'above U+10FFFF': _BadSeq(
        [0xF4, 0x90, 0x80, 0x80],
        'Above U+10FFFF at 11',
        'Above U+10FFFF at 11',
      ),
      '5 or more byte lead': _BadSeq(
        [0xF8],
        'Invalid lead byte 248 at 8',
        'Invalid lead byte 248 at 8',
      ),
    };
    badSequences.forEach((name, bad) {
      test('$name in bulk region', () {
        var input = [...ascii, ...bad.seq, ...ascii];
        expect(
          () => fromUtf8(Uint8List.fromList(input)),
          throwsWith<FormatException>('FormatException: ${bad.bulkMessage}'),
        );
      });
      test('$name at the tail', () {
        var input = [...ascii, ...bad.seq];
        expect(
          () => fromUtf8(Uint8List.fromList(input)),
          throwsWith<FormatException>('FormatException: ${bad.tailMessage}'),
        );
      });
    });

    test('multi-byte sequences crossing the bulk/tail boundary', () {
      for (int pad = 0; pad < 8; pad++) {
        var text = '${'a' * pad}😀é中';
        expect(fromUtf8(toUtf8(text)), equals(text), reason: 'pad: $pad');
      }
    });

    test('long input beyond the scratch buffer', () {
      var codes = List<int>.generate(
        10000,
        (i) => [0x41 + (i % 26), 0xE9, 0x4E00, 0x1F600][i & 3],
      );
      var text = String.fromCharCodes(codes);
      expect(fromUtf8(toUtf8(text)), equals(text));
      expect(toUtf8(text), equals(Utf8Encoder().convert(text)));
    });

    test('long pure-ASCII input', () {
      var text = 'z' * 10000;
      expect(fromUtf8(toUtf8(text)), equals(text));
    });

    test('codec decodeToString decodes to a String', () {
      // Exercises the `UTF8Codec.decodeToString` convenience method.
      var text = 'Aé中😀';
      expect(UTF8Codec.standard.decoder.decode(toUtf8(text)), equals(text));
    });
  });

  group('UTF-8 encodeString', () {
    // Mirrors the Encoder surrogate tests through `toUtf8`, which uses
    // `encodeString` instead of `convert`.
    test('unpaired low surrogate throws', () {
      var text = String.fromCharCodes([0x41, 0xDC00, 0x42]);
      expect(
        () => toUtf8(text),
        throwsWith<FormatException>(
            'FormatException: Unpaired low surrogate 56320 at 1'),
      );
    });

    test('unpaired high surrogate in the middle throws', () {
      var text = String.fromCharCodes([0x41, 0xD801, 0x42]);
      expect(
        () => toUtf8(text),
        throwsWith<FormatException>(
            'FormatException: Invalid surrogate pair (55297, 66) at 2'),
      );
    });

    test('unpaired high surrogate at the end throws', () {
      var text = String.fromCharCodes([0x41, 0xD801]);
      expect(
        () => toUtf8(text),
        throwsWith<FormatException>(
            'FormatException: Unpaired high surrogate 55297 at 1'),
      );
    });

    test('invalid surrogate pair with low value throws', () {
      var text = String.fromCharCodes([0xD805, 0xDB00]);
      expect(
        () => toUtf8(text),
        throwsWith<FormatException>(
            'FormatException: Invalid surrogate pair (55301, 56064) at 1'),
      );
    });

    test('invalid surrogate pair with high value throws', () {
      var text = String.fromCharCodes([0xD805, 0xEFFF]);
      expect(
        () => toUtf8(text),
        throwsWith<FormatException>(
            'FormatException: Invalid surrogate pair (55301, 61439) at 1'),
      );
    });

    test('codec encodeString matches encoder convert', () {
      for (int i = 0; i < 100; ++i) {
        var text = String.fromCharCodes(randomCodePoints(i));
        expect(UTF8Codec.standard.encoder.encode(text),
            equals(UTF8Codec.standard.encoder.convert(text.codeUnits)),
            reason: '#$i');
      }
    });
  });

  // With `allowMalformed`, ill-formed input decodes instead of throwing.
  // Elements outside 0..255 are clipped to their low 8 bits, then the bytes
  // decode exactly as `dart:convert` does with `allowMalformed: true`: one
  // U+FFFD per maximal subpart (Unicode 15.0, section 3.9).
  group('UTF-8 allowMalformed', () {
    const lenient = UTF8Codec.lenient;

    // The reference: clip like `Uint8List.fromList`, then `dart:convert`,
    // which strips a leading BOM that this codec keeps as U+FEFF.
    String reference(List<int> input) {
      final bytes = Uint8List.fromList(input);
      final text = utf8.decode(bytes, allowMalformed: true);
      final bom = bytes.length >= 3 &&
          bytes[0] == 0xEF &&
          bytes[1] == 0xBB &&
          bytes[2] == 0xBF;
      return bom ? '﻿$text' : text;
    }

    group('parameter overrides', () {
      test('allowMalformed selects the lenient codec', () {
        expect(fromUtf8([0x80], allowMalformed: true), '�');
        expect(tryFromUtf8([0x80], allowMalformed: true), '�');
        expect(
            () => fromUtf8([0x80]),
            throwsWith<FormatException>(
                'FormatException: Unexpected continuation byte 128 at 0'));
        expect(tryFromUtf8([0x80]), isNull);
      });
      test('codec beats allowMalformed', () {
        expect(
          () =>
              fromUtf8([0x80], allowMalformed: true, codec: UTF8Codec.standard),
          throwsWith<FormatException>(
              'FormatException: Unexpected continuation byte 128 at 0'),
        );
        expect(fromUtf8([0x80], codec: lenient), '�');
      });
      test('the lenient decoder reports allowMalformed', () {
        expect(lenient.decoder.allowMalformed, isTrue);
        expect(UTF8Codec.standard.decoder.allowMalformed, isFalse);
        expect(const UTF8Decoder().allowMalformed, isFalse);
      });
    });

    group('clips elements outside 0..255', () {
      for (final c in <List<Object>>[
        [
          <int>[0x141],
          'A'
        ], // 0x141 & 0xFF == 0x41
        [
          <int>[0x100],
          '\u0000'
        ],
        [
          <int>[-1],
          '�'
        ], // 0xFF, never valid in UTF-8
        [
          <int>[0x41, 0x1C3, 0xA9],
          'Aé'
        ], // 0x1C3 -> 0xC3, "é"
      ]) {
        final input = c[0] as List<int>;
        test('$input', () {
          expect(reference(input), c[1]);
          expect(fromUtf8(input, allowMalformed: true), c[1]);
          expect(lenient.decoder.convert(input), (c[1] as String).runes);
        });
      }
      test('valid input is unchanged', () {
        final s = 'Aé中\u{1F600}';
        expect(fromUtf8(toUtf8(s).toList(), allowMalformed: true), s);
        expect(fromUtf8(toUtf8(s), allowMalformed: true), s);
      });
    });

    // Unicode 15.0, section 3.9, Table 3-8: "U+FFFD for Non-Shortest Form
    // Sequences" and the maximal subpart example.
    test('Unicode Table 3-8 example', () {
      const input = [
        0x61, 0xF1, 0x80, 0x80, 0xE1, 0x80, 0xC2, //
        0x62, 0x80, 0x63, 0x80, 0xBF, 0x64,
      ];
      const expected = 'a���b�c��d';
      expect(reference(input), expected);
      expect(fromUtf8(input, allowMalformed: true), expected);
      expect(lenient.decoder.convert(input), expected.runes);
    });

    test('known answers match dart:convert', () {
      for (final c in <List<Object>>[
        [
          <int>[0x80],
          1
        ], // lone continuation byte
        [
          <int>[0xC0, 0x80],
          2
        ], // overlong: no valid subpart
        [
          <int>[0xE0, 0x80, 0x80],
          3
        ], // overlong 3-byte
        [
          <int>[0xED, 0xA0, 0x80],
          3
        ], // surrogate U+D800
        [
          <int>[0xF4, 0x90, 0x80, 0x80],
          4
        ], // above U+10FFFF
        [
          <int>[0xE4, 0xB8],
          1
        ], // truncated 3-byte: one subpart
        [
          <int>[0xF0, 0x9F, 0x98],
          1
        ], // truncated 4-byte: one subpart
        [
          <int>[0xFF],
          1
        ], // never valid
      ]) {
        final input = c[0] as List<int>;
        final expected = '�' * (c[1] as int);
        expect(reference(input), expected, reason: '$input');
        for (final prefix in [<int>[], List.filled(9, 0x41)]) {
          for (final suffix in [<int>[], List.filled(9, 0x42)]) {
            final full = [...prefix, ...input, ...suffix];
            final want = 'A' * prefix.length + expected + 'B' * suffix.length;
            expect(fromUtf8(full, allowMalformed: true), want, reason: '$full');
            expect(lenient.decoder.convert(full), want.runes.toList(),
                reason: '$full');
          }
        }
      }
    });

    // Differential: random and edge-case inputs against dart:convert, through
    // both `decode` and `convert`, as `Uint8List` and plain `List<int>`.
    test('agrees with dart:convert on random and edge-case bytes', () {
      const edge = [
        0x00, 0x41, 0x7F, 0x80, 0x8F, 0x90, 0x9F, 0xA0, 0xBF, 0xC0, 0xC1, //
        0xC2, 0xDF, 0xE0, 0xE1, 0xED, 0xEF, 0xF0, 0xF1, 0xF4, 0xF5, 0xFF,
      ];
      void check(List<int> input) {
        final expected = reference(input);
        final u = Uint8List.fromList(input);
        expect(lenient.decoder.decode(u), expected, reason: '$input');
        expect(lenient.decoder.decode(input), expected, reason: '$input');
        expect(lenient.decoder.convert(u), expected.runes.toList(),
            reason: '$input');
      }

      // Every 1 to 3 edge byte sequence, after 0, 1 and 5 ASCII bytes, so
      // both the fast loop and the tail see it.
      for (final pre in [0, 1, 5]) {
        final p = List.filled(pre, 0x41);
        for (final a in edge) {
          check([...p, a]);
          for (final b in edge) {
            check([...p, a, b]);
            for (final c in edge) {
              check([...p, a, b, c]);
            }
          }
        }
      }
      // A leading BOM, which `dart:convert` strips and this codec keeps.
      check([0xEF, 0xBB, 0xBF, 0x81, 0x67, 0xD1, 0x6E]);
      // Random bytes, biased towards high bytes so that sequences start often.
      for (int i = 0; i < 2000; i++) {
        final input = randomNumbers(i % 40, start: 0x60, stop: 0xFF);
        check(input);
      }
    });
  });
}

/// A malformed UTF-8 byte sequence together with the exact [FormatException]
/// message it should produce when placed in the bulk region (followed by more
/// bytes) versus at the tail of the input.
class _BadSeq {
  final List<int> seq;
  final String bulkMessage;
  final String tailMessage;
  const _BadSeq(this.seq, this.bulkMessage, this.tailMessage);
}
