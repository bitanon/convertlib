// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:convert' as cvt;

import 'package:convertlib/convertlib.dart';
import 'package:test/test.dart';

import 'fixtures/imap_utf7_vectors.dart';

import 'utils.dart';

String _units((List<int>, String) v) => String.fromCharCodes(v.$1);

/// A model of RFC 3501, section 5.1.3, built on `dart:convert`'s Base-64,
/// independent of the codec: printable ASCII stands for itself, `&` is `&-`,
/// and each run of other code units is `&`, the unpadded Base-64 of its
/// UTF-16BE bytes with `,` for `/`, and `-`.
String model(String s) {
  final out = StringBuffer();
  final run = <int>[];
  void flush() {
    if (run.isEmpty) return;
    final b64 = cvt.base64.encode(run).replaceAll('=', '').replaceAll('/', ',');
    out.write('&$b64-');
    run.clear();
  }

  for (final u in s.codeUnits) {
    if (u >= 0x20 && u <= 0x7E) {
      flush();
      out.write(u == 0x26 ? '&-' : String.fromCharCode(u));
    } else {
      run
        ..add(u >> 8)
        ..add(u & 0xFF);
    }
  }
  flush();
  return out.toString();
}

void main() {
  // U+00E9, U+53F0 and U+5317, U+65E5, U+672C and U+8A9E, and U+1F600
  final eAcute = String.fromCharCode(0xE9);
  final taipei = String.fromCharCodes([0x53F0, 0x5317]);
  final nihongo = String.fromCharCodes([0x65E5, 0x672C, 0x8A9E]);
  final emoji = String.fromCharCodes([0xD83D, 0xDE00]);

  group('IMAP UTF-7 encoding known answers', () {
    test('RFC 3501, section 5.1.3 example', () {
      expect(toImapUtf7('~peter/mail/$taipei/$nihongo'),
          '~peter/mail/&U,BTFw-/&ZeVnLIqe-');
    });

    test('matches the reference', () {
      for (final v in imapUtf7Vectors) {
        expect(toImapUtf7(_units(v)), v.$2, reason: '${v.$1}');
      }
    });

    test('& is &-, and runs are merged and closed', () {
      expect(toImapUtf7('&'), '&-');
      expect(toImapUtf7('a&b'), 'a&-b');
      expect(toImapUtf7('$eAcute$eAcute'), '&AOkA6Q-');
      expect(toImapUtf7('$eAcute&'), '&AOk-&-');
      expect(toImapUtf7(emoji), '&2D3eAA-');
    });
  });

  group('IMAP UTF-7 decoding known answers', () {
    test('RFC 3501, section 5.1.3 example', () {
      expect(fromImapUtf7('~peter/mail/&U,BTFw-/&ZeVnLIqe-'),
          '~peter/mail/$taipei/$nihongo');
    });

    test('matches the reference', () {
      for (final v in imapUtf7Vectors) {
        expect(fromImapUtf7(v.$2), _units(v), reason: v.$2);
        expect(fromImapUtf7(v.$2, lenient: true), _units(v), reason: v.$2);
      }
    });

    // The forms an encoder must not write. Each run decodes as Python 3
    // decodes ('+' + run + '-').decode('utf-7'): `AGE` to `a`, `AOk` to `é`.
    // Each maps to the lenient output and the strict error.
    final lenientOnly = {
      // printable ASCII encoded
      '&AGE-': ('a', 'Printable ASCII 97 encoded at 0'),
      // two runs in a row
      '&AOk-&AOk-': (
        '$eAcute$eAcute',
        'Encoded run right after another at 5',
      ),
      // no closing -
      '&AOk': (eAcute, 'Encoded run without its - at 0'),
      // the run ends at the first other character
      '&AOk.x': ('$eAcute.x', 'Encoded run without its - at 0'),
      // an & that starts nothing is kept
      'a& b': ('a& b', 'Invalid & at 1'),
      'a&': ('a&', 'Invalid & at 1'),
      // raw non-ASCII
      'caf$eAcute': ('caf$eAcute', 'Invalid character 233 at 3'),
      // a control character
      'a\tb': ('a\tb', 'Invalid character 9 at 1'),
    };
    lenientOnly.forEach((input, expected) {
      final (output, message) = expected;
      test('lenient accepts ${cvt.jsonEncode(input)}', () {
        expect(fromImapUtf7(input, lenient: true), output);
        expect(() => fromImapUtf7(input),
            throwsWith<FormatException>('FormatException: $message'));
      });
    });
  });

  group('IMAP UTF-7 round trip', () {
    for (final codec in [ImapUtf7Codec.standard, ImapUtf7Codec.lenient]) {
      test(codec == ImapUtf7Codec.standard ? 'standard' : 'lenient', () {
        for (int n = 0; n < 100; n++) {
          final s = String.fromCharCodes(randomCodePoints(n));
          final encoded = toImapUtf7(s, codec: codec);
          expect(fromImapUtf7(encoded, codec: codec), s, reason: '$n');
        }
      });
    }

    test('names of printable ASCII, & and other characters', () {
      final pool = [0x20, 0x26, 0x2D, 0x41, 0x7E, 0x09, 0xE9, 0x53F0];
      for (int n = 0; n < 300; n++) {
        final s = String.fromCharCodes([
          for (int k = 0; k < n % 12; k++) pool[(n * 7 + k * 3) % pool.length]
        ]);
        expect(fromImapUtf7(toImapUtf7(s)), s, reason: '$n');
      }
    });
  });

  group('IMAP UTF-7 paths agree', () {
    test('codec: beats lenient', () {
      expect(
        tryFromImapUtf7('&AGE-', lenient: true, codec: ImapUtf7Codec.standard),
        isNull,
      );
      expect(fromImapUtf7('&AGE-', codec: ImapUtf7Codec.lenient), 'a');
      expect(toImapUtf7(eAcute, codec: ImapUtf7Codec.lenient), '&AOk-');
    });

    test('lenient chooses the codec', () {
      expect(fromImapUtf7('&AGE-', lenient: true), 'a');
      expect(tryFromImapUtf7('&AGE-'), isNull);
    });
  });

  group('IMAP UTF-7 rejection', () {
    // Neither decoder can decode these. Python 3's UTF-7 codec rejects the
    // first four runs too (a partial character, non-zero padding bits). It
    // keeps unpaired surrogates, but they are not text, so both decoders
    // reject them.
    // Each maps to why, then the error, and the lenient error when it differs.
    final undecodable = {
      '&AO-': (
        'an odd number of bytes',
        'Encoded run with extra characters at 0',
        null
      ),
      '&AOkA-': (
        'an odd number of bytes, with zero bits',
        'Encoded run with extra characters at 0',
        null
      ),
      '&AOkA6QDpA-': (
        'an extra character of zero bits',
        'Encoded run with extra characters at 0',
        null
      ),
      '&AOl-': (
        'non-zero leftover bits',
        'Encoded run with non-zero leftover bits at 0',
        null,
      ),
      '&2D0-': (
        'an unpaired high surrogate',
        'Unpaired surrogate 55357 in the run at 0',
        null
      ),
      '&3gA-': (
        'an unpaired low surrogate',
        'Unpaired surrogate 56832 in the run at 0',
        null
      ),
      '&2D3YPQ-': (
        'a high surrogate not followed by a low one',
        'Unpaired surrogate 55357 in the run at 0',
        null
      ),
      '&2D0-&3gA-': (
        'a pair split between two runs',
        'Unpaired surrogate 55357 in the run at 0',
        null
      ),
      'a&b': (
        'an & before a character run that cannot be decoded',
        'Encoded run without its - at 1',
        'Encoded run with extra characters at 1',
      ),
    };
    undecodable.forEach((input, expected) {
      final (why, message, lenientMessage) = expected;
      test('${cvt.jsonEncode(input)}: $why', () {
        expect(() => fromImapUtf7(input),
            throwsWith<FormatException>('FormatException: $message'));
        expect(
            () => fromImapUtf7(input, lenient: true),
            throwsWith<FormatException>(
                'FormatException: ${lenientMessage ?? message}'));
        expect(tryFromImapUtf7(input, lenient: true), isNull);
      });
    });

    test('the encoder rejects an unpaired surrogate', () {
      for (final (units, message) in [
        ([0xD83D], 'Unpaired surrogate 55357 at 0'),
        ([0xDE00], 'Unpaired surrogate 56832 at 0'),
        ([0xD83D, 0x41], 'Unpaired surrogate 55357 at 0'),
        ([0x41, 0xD83D], 'Unpaired surrogate 55357 at 1'),
      ]) {
        expect(() => toImapUtf7(String.fromCharCodes(units)),
            throwsWith<FormatException>('FormatException: $message'),
            reason: '$units');
      }
    });
  });
}
