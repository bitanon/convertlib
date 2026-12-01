import 'dart:convert' as cvt;

import 'package:convertlib/convertlib.dart';
import 'package:test/test.dart';

import 'utils.dart';

// A reference written from RFC 3501, section 5.1.3, with the Python
// standard library: base64 of utf-16-be for each run, and Python's
// own UTF-7 codec (RFC 2152) to decode it back. Each row is the code
// units of the name, then its encoding.
const _vectors = <List<Object>>[
  [[], ""],
  [
    [73, 78, 66, 79, 88],
    "INBOX"
  ],
  [
    [38],
    "&-"
  ],
  [
    [38, 38],
    "&-&-"
  ],
  [
    [97, 38, 98],
    "a&-b"
  ],
  [
    [233],
    "&AOk-"
  ],
  [
    [233, 233],
    "&AOkA6Q-"
  ],
  [
    [97, 233, 98],
    "a&AOk-b"
  ],
  [
    [55357, 56832],
    "&2D3eAA-"
  ],
  [
    [126],
    "~"
  ],
  [
    [32],
    " "
  ],
  [
    [0],
    "&AAA-"
  ],
  [
    [127],
    "&AH8-"
  ],
  [
    [128],
    "&AIA-"
  ],
  [
    [69, 110, 116, 119, 252, 114, 102, 101],
    "Entw&APw-rfe"
  ],
  [
    [
      71,
      101,
      108,
      246,
      115,
      99,
      104,
      116,
      101,
      32,
      79,
      98,
      106,
      101,
      107,
      116,
      101
    ],
    "Gel&APY-schte Objekte"
  ],
  [
    [21488, 21271],
    "&U,BTFw-"
  ],
  [
    [56, 55357, 56832, 72, 50],
    "8&2D3eAA-H2"
  ],
  [
    [65535, 120, 67, 114, 68, 70, 9],
    "&,,8-xCrDF&AAk-"
  ],
  [
    [60, 95, 76, 101, 42],
    "<_Le*"
  ],
  [
    [32, 33, 52, 55296, 56320, 72, 50, 108, 78, 98],
    " !4&2ADcAA-H2lNb"
  ],
  [
    [35, 51, 85, 115, 119, 123, 44, 87, 116],
    "#3Usw{,Wt"
  ],
  [
    [87, 35, 58, 51, 61, 70, 55357, 56832, 85, 108],
    "W#:3=F&2D3eAA-Ul"
  ],
  [
    [103, 45, 109],
    "g-m"
  ],
  [
    [47, 51, 112, 51, 70, 67],
    "/3p3FC"
  ],
  [
    [116, 49, 49, 58, 72, 36, 38, 39, 122],
    "t11:H\$&-'z"
  ],
  [
    [80],
    "P"
  ],
  [
    [107, 83, 98, 125, 89, 112, 76, 97, 62],
    "kSb}YpLa>"
  ],
  [
    [102, 122, 56319, 57343, 58, 51, 111, 256, 73, 101, 32],
    "fz&2,,f,w-:3o&AQA-Ie "
  ],
  [
    [123, 38, 45, 111, 38, 119, 32, 112, 9, 77],
    "{&--o&-w p&AAk-M"
  ],
  [
    [74, 108, 75, 95, 32, 41],
    "JlK_ )"
  ],
  [
    [106, 50, 122],
    "j2z"
  ],
  [
    [101, 69, 113, 38, 61, 36, 78, 58, 119, 56319, 57343],
    "eEq&-=\$N:w&2,,f,w-"
  ],
  [
    [36, 66, 65535, 111, 120, 38, 57, 95],
    "\$B&,,8-ox&-9_"
  ],
  [
    [35, 42, 52, 99],
    "#*4c"
  ],
  [
    [55, 104, 34, 101, 55296, 56320, 33, 86, 91],
    "7h\"e&2ADcAA-!V["
  ],
  [
    [110],
    "n"
  ],
];

String _units(List<Object> v) =>
    String.fromCharCodes((v[0] as List).cast<int>());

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

  group('parameter overrides', () {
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

  group('encoding <-> decoding', () {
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

  group('encoding', () {
    test('RFC 3501, section 5.1.3 example', () {
      expect(toImapUtf7('~peter/mail/$taipei/$nihongo'),
          '~peter/mail/&U,BTFw-/&ZeVnLIqe-');
    });

    test('matches the reference', () {
      for (final v in _vectors) {
        expect(toImapUtf7(_units(v)), v[1], reason: '${v[0]}');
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

  group('decoding', () {
    test('RFC 3501, section 5.1.3 example', () {
      expect(fromImapUtf7('~peter/mail/&U,BTFw-/&ZeVnLIqe-'),
          '~peter/mail/$taipei/$nihongo');
    });

    test('matches the reference', () {
      for (final v in _vectors) {
        expect(fromImapUtf7(v[1] as String), _units(v), reason: '${v[1]}');
        expect(fromImapUtf7(v[1] as String, lenient: true), _units(v),
            reason: '${v[1]}');
      }
    });

    // The forms an encoder must not write. Each run decodes as Python 3
    // decodes ('+' + run + '-').decode('utf-7'): `AGE` to `a`, `AOk` to `é`.
    final lenientOnly = {
      '&AGE-': 'a', // printable ASCII encoded
      '&AOk-&AOk-': '$eAcute$eAcute', // two runs in a row
      '&AOk': eAcute, // no closing -
      '&AOk.x': '$eAcute.x', // the run ends at the first other character
      'a& b': 'a& b', // an & that starts nothing is kept
      'a&': 'a&',
      'caf$eAcute': 'caf$eAcute', // raw non-ASCII
      'a\tb': 'a\tb', // a control character
    };
    lenientOnly.forEach((input, output) {
      test('lenient accepts ${cvt.jsonEncode(input)}', () {
        expect(fromImapUtf7(input, lenient: true), output);
        expect(() => fromImapUtf7(input), throwsFormatException);
      });
    });
  });

  group('invalid input', () {
    // Neither decoder can decode these. Python 3's UTF-7 codec rejects the
    // first four runs too (a partial character, non-zero padding bits). It
    // keeps unpaired surrogates, but they are not text, so both decoders
    // reject them.
    final undecodable = {
      '&AO-': 'an odd number of bytes',
      '&AOkA-': 'an odd number of bytes, with zero bits',
      '&AOkA6QDpA-': 'an extra character of zero bits',
      '&AOl-': 'non-zero leftover bits',
      '&2D0-': 'an unpaired high surrogate',
      '&3gA-': 'an unpaired low surrogate',
      '&2D3YPQ-': 'a high surrogate not followed by a low one',
      '&2D0-&3gA-': 'a pair split between two runs',
      'a&b': 'an & before a character run that cannot be decoded',
    };
    undecodable.forEach((input, why) {
      test('${cvt.jsonEncode(input)}: $why', () {
        expect(() => fromImapUtf7(input), throwsFormatException);
        expect(() => fromImapUtf7(input, lenient: true), throwsFormatException);
        expect(tryFromImapUtf7(input, lenient: true), isNull);
      });
    });

    test('the encoder rejects an unpaired surrogate', () {
      for (final units in [
        [0xD83D],
        [0xDE00],
        [0xD83D, 0x41],
        [0x41, 0xD83D],
      ]) {
        expect(() => toImapUtf7(String.fromCharCodes(units)),
            throwsFormatException,
            reason: '$units');
      }
    });
  });

  group('differential', () {
    test('matches a dart:convert model of RFC 3501', () {
      for (int n = 0; n < 500; n++) {
        final s = String.fromCharCodes(randomCodePoints(n % 20));
        final want = model(s);
        expect(toImapUtf7(s), want, reason: cvt.jsonEncode(s));
        expect(fromImapUtf7(want), s, reason: want);
      }
    });
  });
}
