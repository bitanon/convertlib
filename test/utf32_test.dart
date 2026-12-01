import 'dart:math';

import 'package:convertlib/convertlib.dart';
import 'package:test/test.dart';

import 'utils.dart';

List<int> _hex(String hex) => [
      for (int i = 0; i < hex.length; i += 2)
        int.parse(hex.substring(i, i + 2), radix: 16)
    ];

List<int> _codes(String? csv) =>
    csv == null || csv.isEmpty ? [] : csv.split(',').map(int.parse).toList();

/// The octets of [text], built from `String.codeUnits` (UTF-16) or
/// `String.runes` (UTF-32), independent of the codec.
List<int> reference(String text, {bool le = false}) {
  const size = 32 ~/ 8;
  final units = size == 2 ? text.codeUnits : text.runes.toList();
  return [
    for (final u in units)
      for (int k = 0; k < size; k++) (u >> (8 * (le ? k : size - 1 - k))) & 0xFF
  ];
}

// Python 3: text.encode(encoding), for the encodings `utf-32-be`
// and `utf-32-le`, and BOM + `utf-32-be` for the byte order mark.
const _encodeVectors = <List<String>>[
  ["", "", "", "0000feff"],
  ["65", "00000041", "41000000", "0000feff00000041"],
  [
    "72,105,33",
    "000000480000006900000021",
    "480000006900000021000000",
    "0000feff000000480000006900000021"
  ],
  [
    "233,116,233",
    "000000e900000074000000e9",
    "e900000074000000e9000000",
    "0000feff000000e900000074000000e9"
  ],
  [
    "8364,32,49",
    "000020ac0000002000000031",
    "ac2000002000000031000000",
    "0000feff000020ac0000002000000031"
  ],
  ["65279", "0000feff", "fffe0000", "0000feff0000feff"],
  ["65535", "0000ffff", "ffff0000", "0000feff0000ffff"],
  ["65536", "00010000", "00000100", "0000feff00010000"],
  [
    "119070,32,99,108,101,102",
    "0001d11e00000020000000630000006c0000006500000066",
    "1ed1010020000000630000006c0000006500000066000000",
    "0000feff0001d11e00000020000000630000006c0000006500000066"
  ],
  ["1114111", "0010ffff", "ffff1000", "0000feff0010ffff"],
  [
    "97,128512,98,169",
    "000000610001f60000000062000000a9",
    "6100000000f6010062000000a9000000",
    "0000feff000000610001f60000000062000000a9"
  ],
];

// Python 3: bytes.decode(encoding) and bytes.decode(encoding,
// errors='replace'), with `null` where the strict one raises. The
// columns are the input, then BE strict, BE lenient, LE strict and LE
// lenient.
const _decodeVectors = <List<String?>>[
  [
    "4110d811dffe00dfdbdf0000fedc",
    null,
    "65533,65533,65533,65533",
    null,
    "65533,65533,65533,65533"
  ],
  ["d1046af94fd3", null, "65533,65533", null, "65533,65533"],
  ["11", null, "65533", null, "65533"],
  [
    "cf036562a0f1dc299a07bf",
    null,
    "65533,65533,65533",
    null,
    "65533,65533,65533"
  ],
  [
    "fe00fe41100010ffdfd8ff41001141d81141ff41dbdc",
    null,
    "65533,65533,65533,65533,65533,65533",
    null,
    "65533,65533,65533,65533,65533,65533"
  ],
  [
    "13aadf9d7d7dadd20244259354d79d6ac28cea003125",
    null,
    "65533,65533,65533,65533,65533,65533",
    null,
    "65533,65533,65533,65533,65533,65533"
  ],
  [
    "00fedf111100dcdb10fed81100d841",
    null,
    "65533,65533,65533,65533",
    null,
    "65533,65533,65533,65533"
  ],
  ["b5fdcc52", null, "65533", null, "65533"],
  ["ffdfdbd8d8", null, "65533,65533", null, "65533,65533"],
  ["", "", "", "", ""],
  [
    "ffdc101111dcdc10ff0000",
    null,
    "65533,65533,65533",
    null,
    "65533,65533,65533"
  ],
  ["cb20dda688d5", null, "65533,65533", null, "65533,65533"],
  [
    "dfd8d8dcdb00111011dfdfff1111001111fedf11d8db",
    null,
    "65533,65533,65533,65533,65533,65533",
    null,
    "65533,65533,65533,65533,65533,65533"
  ],
  ["ccd29de802cf04c0", null, "65533,65533", null, "65533,65533"],
  [
    "dfdb111100dffe41fefe1041dfdb",
    null,
    "65533,65533,65533,65533",
    null,
    "65533,65533,65533,65533"
  ],
  [
    "23e4def53510f964686d60",
    null,
    "65533,65533,65533",
    null,
    "65533,65533,65533"
  ],
  [
    "d8ff1011feffdb00dc11db00",
    null,
    "65533,65533,65533",
    null,
    "65533,65533,65533"
  ],
  [
    "dff422053e4ae578c49339b04d111a5473",
    null,
    "65533,65533,65533,65533,65533",
    null,
    "65533,65533,65533,65533,65533"
  ],
  [
    "fe41dc41df1010d81111dc4100db11df00ff",
    null,
    "65533,65533,65533,65533,65533",
    null,
    "65533,65533,65533,65533,65533"
  ],
  [
    "362f231b778c2212623b46b83799ed6dbc0a4d",
    null,
    "65533,65533,65533,65533,65533",
    null,
    "65533,65533,65533,65533,65533"
  ],
  ["11ff", null, "65533", null, "65533"],
  [
    "54285a207366d1371b225f6eaade2e",
    null,
    "65533,65533,65533,65533",
    null,
    "65533,65533,65533,65533"
  ],
  [
    "dbfe10fedbdfdffe41dcfe",
    null,
    "65533,65533,65533",
    null,
    "65533,65533,65533"
  ],
  ["", "", "", "", ""],
  ["411141", null, "65533", null, "65533"],
  [
    "f53815e80ef4072adfc19c4926",
    null,
    "65533,65533,65533,65533",
    null,
    "65533,65533,65533,65533"
  ],
  ["ff", null, "65533", null, "65533"],
  [
    "4c958db2366b81293b0b46b08fd17a99e2c3",
    null,
    "65533,65533,65533,65533,65533",
    null,
    "65533,65533,65533,65533,65533"
  ],
  ["fedbff", null, "65533", null, "65533"],
  ["19", null, "65533", null, "65533"],
  [
    "d841dbff4100fe11fedcd8dcdc41ff11fe",
    null,
    "65533,65533,65533,65533,65533",
    null,
    "65533,65533,65533,65533,65533"
  ],
  [
    "c40eda3f100a210dc1df6b157b8a0a06d24a490a3be6",
    null,
    "65533,65533,65533,65533,65533,65533",
    null,
    "65533,65533,65533,65533,65533,65533"
  ],
  [
    "d8111111d8fe4100d800",
    null,
    "65533,65533,65533",
    null,
    "65533,65533,65533"
  ],
  ["9895b087", null, "65533", null, "65533"],
  [
    "dbfe00d8ffdfd8dcdc1000",
    null,
    "65533,65533,65533",
    null,
    "65533,65533,65533"
  ],
  ["", "", "", "", ""],
  ["db00dfdc", null, "65533", null, "65533"],
  [
    "e579f1f03f7907c476529961bf7b902709ef",
    null,
    "65533,65533,65533,65533,65533",
    null,
    "65533,65533,65533,65533,65533"
  ],
  [
    "dcfed811ff10df4110dc11",
    null,
    "65533,65533,65533",
    null,
    "65533,65533,65533"
  ],
  [
    "c864be8bdf26cf59a5c5cec82df8",
    null,
    "65533,65533,65533,65533",
    null,
    "65533,65533,65533,65533"
  ],
  ["feff10dbdf10", null, "65533,65533", null, "65533,65533"],
  [
    "a6b4cb974813b77051ef8dfdba98e3ef0118cd2b2ea9b1",
    null,
    "65533,65533,65533,65533,65533,65533",
    null,
    "65533,65533,65533,65533,65533,65533"
  ],
  [
    "11fe00111100dbdfdcdc111111",
    null,
    "65533,65533,65533,65533",
    null,
    "65533,65533,65533,65533"
  ],
  ["63a60e", null, "65533", null, "65533"],
  [
    "4100dcdf4141dcdcfe10fe11fe",
    null,
    "65533,65533,65533,65533",
    null,
    "65533,65533,65533,65533"
  ],
  [
    "589e83ce6c37b8a41135091f1bb4d1",
    null,
    "65533,65533,65533,65533",
    null,
    "65533,65533,65533,65533"
  ],
  ["dcdb4100d8db", null, "65533,65533", null, "65533,65533"],
  [
    "32c353611fa8c5e4f6ad3ce32a11",
    null,
    "65533,65533,65533,65533",
    null,
    "65533,65533,65533,65533"
  ],
  [
    "ffdbd8dcdcfffe4100fedfff11db111110dfdbd8",
    null,
    "65533,65533,65533,65533,65533",
    null,
    "65533,65533,65533,65533,65533"
  ],
  ["5db9d67a", null, "65533", null, "65533"],
  ["db00db", null, "65533", null, "65533"],
  [
    "680d6bc8c7292a528fb3663e67bdd140279775a79a5b",
    null,
    "65533,65533,65533,65533,65533,65533",
    null,
    "65533,65533,65533,65533,65533,65533"
  ],
  [
    "4110fedcdbdfdfffdbdcdf00",
    null,
    "65533,65533,65533",
    null,
    "65533,65533,65533"
  ],
  ["", "", "", "", ""],
  [
    "00db11dbd8dcfe11df001000dcdf",
    null,
    "65533,65533,65533,65533",
    null,
    "65533,65533,1048799,65533"
  ],
  [
    "8f3f04e9fa80b73dc4d5faeae30b04a77cf7e8f1d2809afd",
    null,
    "65533,65533,65533,65533,65533,65533",
    null,
    "65533,65533,65533,65533,65533,65533"
  ],
  ["dcff10d841dfff10", null, "65533,65533", null, "65533,65533"],
  ["9e7f", null, "65533", null, "65533"],
  ["00ff00db00", null, "65533,65533", null, "65533,65533"],
  ["8c", null, "65533", null, "65533"],
  ["", "", "", "", ""],
  ["00", null, "65533", null, "65533"],
  ["000000", null, "65533", null, "65533"],
  ["0000d800", null, "65533", null, "65533"],
  ["00110000", null, "65533", "4352", "4352"],
  ["ffffffff", null, "65533", null, "65533"],
  ["0010ffff", "1114111", "1114111", null, "65533"],
  ["0000feff00000041", "65279,65", "65279,65", null, "65533,65533"],
  ["fffe000041000000", null, "65533,65533", "65279,65", "65279,65"],
  ["00000041000000", null, "65,65533", null, "65533,65533"],
];

void main() {
  const bom = UTF32Codec.standard;
  const be = UTF32Codec.bigEndian;
  const le = UTF32Codec.littleEndian;
  const lenientBe = UTF32Codec(allowMalformed: true);
  const lenientLe = UTF32Codec(littleEndian: true, allowMalformed: true);

  group('parameter overrides', () {
    test('codec: beats littleEndian and bom', () {
      expect(toUtf32('A', littleEndian: true, bom: true, codec: be),
          reference('A'));
      expect(
          fromUtf32(reference('A', le: true), littleEndian: false, codec: le),
          'A');
    });

    test('codec: beats allowMalformed', () {
      final odd = [...reference('A'), 0];
      expect(tryFromUtf32(odd, allowMalformed: true, codec: be), isNull);
      expect(fromUtf32(odd, codec: lenientBe), 'A\uFFFD');
    });

    test('flags choose the codec', () {
      expect(toUtf32('A', littleEndian: true), reference('A', le: true));
      expect(toUtf32('A', bom: true), reference('\uFEFFA'));
      expect(toUtf32('A', littleEndian: true, bom: true),
          reference('\uFEFFA', le: true));
      expect(fromUtf32(reference('A', le: true), littleEndian: true), 'A');
      expect(fromUtf32(reference('\uFEFFA', le: true), bom: true), 'A');
      expect(
          fromUtf32([...reference('A'), 0], allowMalformed: true), 'A\uFFFD');
    });

    test('bit widths: code points in, octets out', () {
      expect(be.encoder.source, 32);
      expect(be.encoder.target, 8);
      expect(be.decoder.source, 8);
      expect(be.decoder.target, 32);
    });

    test('identical codecs are the same constant', () {
      expect(identical(const UTF32Codec(), be), isTrue);
      expect(identical(const UTF32Codec(bom: true), bom), isTrue);
      expect(identical(lenientBe.encoder, be.encoder), isTrue);
      expect(lenientLe.decoder.allowMalformed, isTrue);
      expect(lenientLe.decoder.littleEndian, isTrue);
      expect(bom.encoder.bom, isTrue);
    });
  });

  group('encoding <-> decoding', () {
    final codecs = {
      'standard': bom,
      'bigEndian': be,
      'littleEndian': le,
      'littleEndian with BOM': const UTF32Codec(littleEndian: true, bom: true),
      'lenient': lenientLe,
    };
    codecs.forEach((name, codec) {
      test(name, () {
        for (int n = 0; n < 100; n++) {
          final points = randomCodePoints(n);
          final bytes = codec.encoder.convert(points);
          expect(codec.decoder.convert(bytes), points, reason: 'length $n');
          final text = String.fromCharCodes(points);
          expect(fromUtf32(toUtf32(text, codec: codec), codec: codec), text);
        }
      });
    });
  });

  group('encoding', () {
    test('matches Python', () {
      for (final v in _encodeVectors) {
        final text = String.fromCharCodes(_codes(v[0]));
        expect(toUtf32(text), _hex(v[1]), reason: v[0]);
        expect(toUtf32(text, littleEndian: true), _hex(v[2]), reason: v[0]);
        expect(toUtf32(text, codec: bom), _hex(v[3]), reason: v[0]);
        expect(be.encoder.convert(_codes(v[0])), _hex(v[1]), reason: v[0]);
      }
    });

    test('a byte order mark alone for an empty input', () {
      expect(toUtf32('', codec: bom), reference('\uFEFF'));
      expect(toUtf32('', littleEndian: true, bom: true),
          reference('\uFEFF', le: true));
      expect(toUtf32(''), isEmpty);
    });

    test('a surrogate pair is one code point', () {
      expect(
          be.encoder.convert([0xD83D, 0xDE00]), be.encoder.convert([0x1F600]));
    });
  });

  group('decoding', () {
    test('matches Python, strict and lenient', () {
      for (final v in _decodeVectors) {
        final input = _hex(v[0]!);
        Object? strict(UTF32Codec c) {
          try {
            return c.decoder.convert(input);
          } on FormatException {
            return null;
          }
        }

        final reason = v[0];
        expect(strict(be), v[1] == null ? isNull : _codes(v[1]),
            reason: reason);
        expect(lenientBe.decoder.convert(input), _codes(v[2]), reason: reason);
        expect(strict(le), v[3] == null ? isNull : _codes(v[3]),
            reason: reason);
        expect(lenientLe.decoder.convert(input), _codes(v[4]), reason: reason);
      }
    });

    test('decode is String.fromCharCodes of convert', () {
      Object? run(Object Function() f) {
        try {
          return f();
        } on FormatException {
          return FormatException;
        }
      }

      for (final v in _decodeVectors) {
        final input = _hex(v[0]!);
        for (final codec in <UTF32Codec>[
          be,
          le,
          bom,
          lenientBe,
          lenientLe,
          const UTF32Codec(bom: true, allowMalformed: true),
        ]) {
          expect(
            run(() => codec.decoder.decode(input)),
            run(() => String.fromCharCodes(codec.decoder.convert(input))),
            reason: v[0],
          );
        }
      }
    });

    test('standard reads the byte order mark and removes it', () {
      expect(fromUtf32(reference('\uFEFFhi'), codec: bom), 'hi');
      expect(fromUtf32(reference('\uFEFFhi', le: true), codec: bom), 'hi');
      // without a mark, big-endian (RFC 2781, section 4.3)
      expect(fromUtf32(reference('hi'), codec: bom), 'hi');
      // only the first mark is one
      expect(fromUtf32(reference('\uFEFF\uFEFF'), codec: bom), '\uFEFF');
    });

    test('a byte order mark falls back to the default when absent', () {
      const leBom = UTF32Codec(littleEndian: true, bom: true);
      expect(fromUtf32(reference('hi', le: true), codec: leBom), 'hi');
      expect(fromUtf32(reference('\uFEFFhi'), codec: leBom), 'hi');
    });

    test('bigEndian and littleEndian keep a leading U+FEFF', () {
      expect(fromUtf32(reference('\uFEFFa')), '\uFEFFa');
      expect(fromUtf32(reference('\uFEFFa', le: true), littleEndian: true),
          '\uFEFFa');
    });

    test('lenient clips values outside 0..255', () {
      final input = reference('A').map((x) => x | 0x100).toList();
      expect(fromUtf32(input, allowMalformed: true), 'A');
    });
  });

  group('invalid input', () {
    test('a length that is not a multiple of the code unit', () {
      for (int extra = 1; extra < 32 ~/ 8; extra++) {
        final input = [...reference('A'), ...List.filled(extra, 0x41)];
        expect(() => fromUtf32(input), throwsFormatException);
        expect(tryFromUtf32(input), isNull);
      }
    });

    test('a value outside 0..255', () {
      for (final x in [-1, 0x100]) {
        final input = reference('AB')..[1] = x;
        expect(() => fromUtf32(input), throwsFormatException);
        expect(() => be.decoder.convert([...input, ...reference('C')]),
            throwsFormatException);
      }
    });

    test('unpaired surrogates', () {
      final high = 32 == 16 ? [0xD8, 0x00] : [0, 0, 0xD8, 0];
      final low = 32 == 16 ? [0xDC, 0x00] : [0, 0, 0xDC, 0];
      expect(() => fromUtf32(high), throwsFormatException);
      expect(() => fromUtf32(low), throwsFormatException);
      expect(
          () => fromUtf32([...high, ...reference('A')]), throwsFormatException);
      expect(fromUtf32(high, allowMalformed: true), '\uFFFD');
    });

    test('the encoder rejects lone surrogates and values above U+10FFFF', () {
      for (final bad in [
        [0xD800],
        [0xDC00],
        [0xD800, 0x41],
        [0x110000],
        [-1],
      ]) {
        expect(() => be.encoder.convert(bad), throwsFormatException,
            reason: '$bad');
      }
      expect(() => toUtf32(String.fromCharCode(0xD800)), throwsFormatException);
    });
  });

  group('differential', () {
    test('encoding matches String.codeUnits / String.runes', () {
      final random = Random();
      for (int n = 0; n < 200; n++) {
        final text = String.fromCharCodes(randomCodePoints(random.nextInt(40)));
        expect(toUtf32(text), reference(text));
        expect(toUtf32(text, littleEndian: true), reference(text, le: true));
        expect(fromUtf32(reference(text)), text);
        expect(fromUtf32(reference(text, le: true), littleEndian: true), text);
      }
    });
  });
}
