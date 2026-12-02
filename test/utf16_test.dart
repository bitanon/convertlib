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
  const size = 16 ~/ 8;
  final units = size == 2 ? text.codeUnits : text.runes.toList();
  return [
    for (final u in units)
      for (int k = 0; k < size; k++) (u >> (8 * (le ? k : size - 1 - k))) & 0xFF
  ];
}

// Python 3: text.encode(encoding), for the encodings `utf-16-be`
// and `utf-16-le`, and BOM + `utf-16-be` for the byte order mark.
const _encodeVectors = <List<String>>[
  ["", "", "", "feff"],
  ["65", "0041", "4100", "feff0041"],
  ["72,105,33", "004800690021", "480069002100", "feff004800690021"],
  ["233,116,233", "00e9007400e9", "e9007400e900", "feff00e9007400e9"],
  ["8364,32,49", "20ac00200031", "ac2020003100", "feff20ac00200031"],
  ["65279", "feff", "fffe", "fefffeff"],
  ["65535", "ffff", "ffff", "feffffff"],
  ["65536", "d800dc00", "00d800dc", "feffd800dc00"],
  [
    "119070,32,99,108,101,102",
    "d834dd1e00200063006c00650066",
    "34d81edd200063006c0065006600",
    "feffd834dd1e00200063006c00650066"
  ],
  ["1114111", "dbffdfff", "ffdbffdf", "feffdbffdfff"],
  [
    "97,128512,98,169",
    "0061d83dde00006200a9",
    "61003dd800de6200a900",
    "feff0061d83dde00006200a9"
  ],
];

// Python 3: bytes.decode(encoding) and bytes.decode(encoding,
// errors='replace'), with `null` where the strict one raises. The
// columns are the input, then BE strict, BE lenient, LE strict and LE
// lenient.
const _decodeVectors = <List<String?>>[
  ["df114110", null, "65533,16656", "4575,4161", "4575,4161"],
  ["96ebaaf7", "38635,43767", "38635,43767", "60310,63402", "60310,63402"],
  ["41dfff", null, "16863,65533", null, "65533,65533"],
  [
    "91fa57bba2d2d4",
    null,
    "37370,22459,41682,65533",
    null,
    "64145,47959,53922,65533"
  ],
  [
    "dcdcdffedc114111dfd8d8",
    null,
    "65533,65533,65533,16657,65533,65533",
    null,
    "65533,65247,4572,4417,65533"
  ],
  [
    "70ec001e2ab85b",
    null,
    "28908,30,10936,65533",
    null,
    "60528,7680,47146,65533"
  ],
  [
    "df10ffdffedfdc",
    null,
    "65533,65503,65247,65533",
    null,
    "4319,65533,65533,65533"
  ],
  [
    "22684f9d0904b5145df83d",
    null,
    "8808,20381,2308,46356,24056,65533",
    null,
    "26658,40271,1033,5301,63581,65533"
  ],
  [
    "00db0010db10fe11100011fe",
    null,
    "219,16,65533,65041,4096,4606",
    null,
    "65533,4096,4315,4606,16,65041"
  ],
  [
    "1a9d8784352dbe2bb40de371f197",
    "6813,34692,13613,48683,46093,58225,61847",
    "6813,34692,13613,48683,46093,58225,61847",
    "40218,33927,11573,11198,3508,29155,38897",
    "40218,33927,11573,11198,3508,29155,38897"
  ],
  [
    "1000fe11001010dc10ffdcd8dbff",
    null,
    "4096,65041,16,4316,4351,65533,65533",
    null,
    "16,4606,4096,65533,65296,65533,65499"
  ],
  ["e429", "58409", "58409", "10724", "10724"],
  [
    "10dbdcfed8fefedcd8ffdf11",
    null,
    "4315,65533,65533,65244,327441",
    null,
    "65533,65244,65240,65533,65496,4575"
  ],
  [
    "5bf517da215cea03",
    "23541,6106,8540,59907",
    "23541,6106,8540,59907",
    null,
    "62811,65533,23585,1002"
  ],
  ["11dcfe", null, "4572,65533", null, "65533,65533"],
  [
    "0856154177016ad0",
    "2134,5441,30465,27344",
    "2134,5441,30465,27344",
    "22024,16661,375,53354",
    "22024,16661,375,53354"
  ],
  [
    "dcdcdf10fedcfe11fe",
    null,
    "65533,65533,65244,65041,65533",
    null,
    "65533,4319,65533,4606,65533"
  ],
  [
    "2925a6f4432499a0",
    "10533,42740,17188,39328",
    "10533,42740,17188,39328",
    "9513,62630,9283,41113",
    "9513,62630,9283,41113"
  ],
  [
    "41fedffedcd8d8",
    null,
    "16894,65533,65533,65533",
    null,
    "65089,65247,65533"
  ],
  [
    "dabeeca45180812f",
    null,
    "65533,60580,20864,33071",
    "48858,42220,32849,12161",
    "48858,42220,32849,12161"
  ],
  ["", "", "", "", ""],
  [
    "41337ee3db2c68",
    null,
    "16691,32483,65533",
    null,
    "13121,58238,11483,65533"
  ],
  [
    "db00fffefedfd84111",
    null,
    "65533,65534,65247,65533",
    null,
    "219,65279,65533,16856,65533"
  ],
  [
    "dcdfe15e8b903b0537893e015c",
    null,
    "65533,57694,35728,15109,14217,15873,65533",
    null,
    "65533,24289,37003,1339,35127,318,65533"
  ],
  [
    "dbdc00d841dfffd810dbdcdc",
    null,
    "65533,216,16863,65496,4315,65533",
    null,
    "65533,66369,65533,868572"
  ],
  [
    "51599568e3c472c16f00532f",
    "20825,38248,58308,29377,28416,21295",
    "20825,38248,58308,29377,28416,21295",
    "22865,26773,50403,49522,111,12115",
    "22865,26773,50403,49522,111,12115"
  ],
  [
    "11db001100ffd811db00d8fed810",
    null,
    "4571,17,255,65533,65533,65533,65533",
    null,
    "65533,4352,65280,4568,219,65240,4312"
  ],
  [
    "39d8247cf9927fd8700a3cf801bd",
    "14808,9340,63890,32728,28682,15608,445",
    "14808,9340,63890,32728,28682,15608,445",
    null,
    "65533,31780,37625,65533,2672,63548,48385"
  ],
  ["d800ffdcffdc", null, "65533,65500,65500", null, "216,65533,65533"],
  [
    "ca4ef7b335bb0c4feac8fa6bf3cb",
    "51790,63411,13755,3151,60104,64107,62411",
    "51790,63411,13755,3151,60104,64107,62411",
    "20170,46071,47925,20236,51434,27642,52211",
    "20170,46071,47925,20236,51434,27642,52211"
  ],
  [
    "d841fed8d810d8dfd8dcd8dc",
    null,
    "65533,65240,65533,65533,65533,65533",
    null,
    "16856,65533,4312,65533,65533,65533"
  ],
  ["ac05307b", "44037,12411", "44037,12411", "1452,31536", "1452,31536"],
  ["", "", "", "", ""],
  [
    "fc90f8e14e779ccf",
    "64656,63713,20087,40143",
    "64656,63713,20087,40143",
    "37116,57848,30542,53148",
    "37116,57848,30542,53148"
  ],
  ["00fedf", null, "254,65533", null, "65024,65533"],
  [
    "1d7c72e6a6ffbbf68a2be0",
    null,
    "7548,29414,42751,48118,35371,65533",
    null,
    "31773,58994,65446,63163,11146,65533"
  ],
  [
    "d8dc11dbfe11d8",
    null,
    "65533,4571,65041,65533",
    null,
    "65533,65533,4606,65533"
  ],
  [
    "162ecb8f6924ed38",
    "5678,52111,26916,60728",
    "5678,52111,26916,60728",
    "11798,36811,9321,14573",
    "11798,36811,9321,14573"
  ],
  ["00d8fffe", "216,65534", "216,65534", null, "65533,65279"],
  [
    "5305aec4f11165",
    null,
    "21253,44740,61713,65533",
    null,
    "1363,50350,4593,65533"
  ],
  [
    "fe41000010df1141fe",
    null,
    "65089,0,4319,4417,65533",
    null,
    "16894,0,65533,16657,65533"
  ],
  [
    "d8a8733ef115ca",
    null,
    "65533,29502,61717,65533",
    null,
    "43224,15987,5617,65533"
  ],
  [
    "fedb10d810d8ff41dbfe",
    null,
    "65243,4312,4312,65345,65533",
    null,
    "65533,65533,65533,16895,65243"
  ],
  [
    "b4b940a301e1",
    "46265,16547,481",
    "46265,16547,481",
    "47540,41792,57601",
    "47540,41792,57601"
  ],
  ["00dfffdcdcdbdb", null, "223,65500,65533,65533", null, "65533,65533,65533"],
  [
    "362ccdcf8e3092",
    null,
    "13868,52687,36400,65533",
    null,
    "11318,53197,12430,65533"
  ],
  [
    "dfdc001011411000ffdb00fe",
    null,
    "65533,16,4417,4096,65499,254",
    null,
    "65533,4096,16657,16,65533,65024"
  ],
  ["6d", null, "65533", null, "65533"],
  [
    "d8fed800dcdbfffe",
    null,
    "65533,65755,65534",
    null,
    "65240,216,65533,65279"
  ],
  [
    "8adfc80bd7145fc7c8",
    null,
    "35551,51211,55060,24519,65533",
    null,
    "65533,3016,5335,51039,65533"
  ],
  ["ff0041d8", "65280,16856", "65280,16856", null, "255,65533"],
  [
    "e8787916a17ba82ea14f81ac73",
    null,
    "59512,30998,41339,43054,41295,33196,65533",
    null,
    "30952,5753,31649,11944,20385,44161,65533"
  ],
  [
    "10dcdfdc00fed8df",
    null,
    "4316,65533,254,65533",
    null,
    "65533,65533,65024,65533"
  ],
  [
    "e0d64c739220",
    "57558,19571,37408",
    "57558,19571,37408",
    "55008,29516,8338",
    "55008,29516,8338"
  ],
  ["dbdbfe00db", null, "65533,65024,65533", null, "65533,254,65533"],
  [
    "a6cbb1f7c553f8adc158",
    "42699,45559,50515,63661,49496",
    "42699,45559,50515,63661,49496",
    "52134,63409,21445,44536,22721",
    "52134,63409,21445,44536,22721"
  ],
  [
    "ff1010100010dc11dfdcff",
    null,
    "65296,4112,16,65533,65533,65533",
    null,
    "4351,4112,4096,4572,65533,65533"
  ],
  ["433c99", null, "17212,65533", null, "15427,65533"],
  ["1100", "4352", "4352", "17", "17"],
  [
    "0b04b14860f260",
    null,
    "2820,45384,24818,65533",
    null,
    "1035,18609,62048,65533"
  ],
  ["", "", "", "", ""],
  ["00", null, "65533", null, "65533"],
  ["d800", null, "65533", "216", "216"],
  ["dc00", null, "65533", "220", "220"],
  ["d800dc00", "65536", "65536", "216,220", "216,220"],
  ["d800d800dc00", null, "65533,65536", "216,216,220", "216,216,220"],
  ["dc00d800", null, "65533,65533", "220,216", "220,216"],
  ["d800dc", null, "65533", null, "216,65533"],
  ["d80041", null, "65533", null, "216,65533"],
  ["004100", null, "65,65533", null, "16640,65533"],
  ["fffe4100", "65534,16640", "65534,16640", "65279,65", "65279,65"],
  ["feff0041", "65279,65", "65279,65", "65534,16640", "65534,16640"],
  ["d8", null, "65533", null, "65533"],
];

void main() {
  const bom = UTF16Codec.standard;
  const be = UTF16Codec.bigEndian;
  const le = UTF16Codec.littleEndian;
  const lenientBe = UTF16Codec(allowMalformed: true);
  const lenientLe = UTF16Codec(littleEndian: true, allowMalformed: true);

  group('parameter overrides', () {
    test('codec: beats littleEndian and bom', () {
      expect(toUtf16('A', littleEndian: true, bom: true, codec: be),
          reference('A'));
      expect(
          fromUtf16(reference('A', le: true), littleEndian: false, codec: le),
          'A');
    });

    test('codec: beats allowMalformed', () {
      final odd = [...reference('A'), 0];
      expect(tryFromUtf16(odd, allowMalformed: true, codec: be), isNull);
      expect(fromUtf16(odd, codec: lenientBe), 'A\uFFFD');
    });

    test('flags choose the codec', () {
      expect(toUtf16('A', littleEndian: true), reference('A', le: true));
      expect(toUtf16('A', bom: true), reference('\uFEFFA'));
      expect(toUtf16('A', littleEndian: true, bom: true),
          reference('\uFEFFA', le: true));
      expect(fromUtf16(reference('A', le: true), littleEndian: true), 'A');
      expect(fromUtf16(reference('\uFEFFA', le: true), bom: true), 'A');
      expect(
          fromUtf16([...reference('A'), 0], allowMalformed: true), 'A\uFFFD');
    });

    test('bit widths: code points in, octets out', () {
      expect(be.encoder.source, 32);
      expect(be.encoder.target, 8);
      expect(be.decoder.source, 8);
      expect(be.decoder.target, 32);
    });

    test('identical codecs are the same constant', () {
      expect(identical(const UTF16Codec(), be), isTrue);
      expect(identical(const UTF16Codec(bom: true), bom), isTrue);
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
      'littleEndian with BOM': const UTF16Codec(littleEndian: true, bom: true),
      'lenient': lenientLe,
    };
    codecs.forEach((name, codec) {
      test(name, () {
        for (int n = 0; n < 100; n++) {
          final points = randomCodePoints(n);
          final bytes = codec.encoder.convert(points);
          expect(codec.decoder.convert(bytes), points, reason: 'length $n');
          final text = String.fromCharCodes(points);
          expect(fromUtf16(toUtf16(text, codec: codec), codec: codec), text);
        }
      });
    });
  });

  group('encoding', () {
    test('matches Python', () {
      for (final v in _encodeVectors) {
        final text = String.fromCharCodes(_codes(v[0]));
        expect(toUtf16(text), _hex(v[1]), reason: v[0]);
        expect(toUtf16(text, littleEndian: true), _hex(v[2]), reason: v[0]);
        expect(toUtf16(text, codec: bom), _hex(v[3]), reason: v[0]);
        expect(be.encoder.convert(_codes(v[0])), _hex(v[1]), reason: v[0]);
        expect(
            UTF16Codec.littleEndian.encoder.convert(_codes(v[0])), _hex(v[2]),
            reason: v[0]);
        expect(bom.encoder.convert(_codes(v[0])), _hex(v[3]), reason: v[0]);
      }
    });

    test('code points U+1F600, A, U+10FFFF (RFC 2781, section 2.1)', () {
      // U+1F600 = D83D DE00 and U+10FFFF = DBFF DFFF
      const codes = [0x1F600, 0x41, 0x10FFFF];
      expect(be.encoder.convert(codes), _hex('d83dde000041dbffdfff'));
      expect(UTF16Codec.littleEndian.encoder.convert(codes),
          _hex('3dd800de4100ffdbffdf'));
      expect(bom.encoder.convert(codes), _hex('feffd83dde000041dbffdfff'));
    });

    test('a byte order mark alone for an empty input', () {
      expect(toUtf16('', codec: bom), reference('\uFEFF'));
      expect(toUtf16('', littleEndian: true, bom: true),
          reference('\uFEFF', le: true));
      expect(toUtf16(''), isEmpty);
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
        Object? strict(UTF16Codec c) {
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
        for (final codec in <UTF16Codec>[
          be,
          le,
          bom,
          lenientBe,
          lenientLe,
          const UTF16Codec(bom: true, allowMalformed: true),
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
      expect(fromUtf16(reference('\uFEFFhi'), codec: bom), 'hi');
      expect(fromUtf16(reference('\uFEFFhi', le: true), codec: bom), 'hi');
      // without a mark, big-endian (RFC 2781, section 4.3)
      expect(fromUtf16(reference('hi'), codec: bom), 'hi');
      // only the first mark is one
      expect(fromUtf16(reference('\uFEFF\uFEFF'), codec: bom), '\uFEFF');
    });

    test('a byte order mark falls back to the default when absent', () {
      const leBom = UTF16Codec(littleEndian: true, bom: true);
      expect(fromUtf16(reference('hi', le: true), codec: leBom), 'hi');
      expect(fromUtf16(reference('\uFEFFhi'), codec: leBom), 'hi');
    });

    test('bigEndian and littleEndian keep a leading U+FEFF', () {
      expect(fromUtf16(reference('\uFEFFa')), '\uFEFFa');
      expect(fromUtf16(reference('\uFEFFa', le: true), littleEndian: true),
          '\uFEFFa');
    });

    test('lenient clips values outside 0..255', () {
      final input = reference('A').map((x) => x | 0x100).toList();
      expect(fromUtf16(input, allowMalformed: true), 'A');
    });
  });

  group('invalid input', () {
    test('a length that is not a multiple of the code unit', () {
      for (int extra = 1; extra < 16 ~/ 8; extra++) {
        final input = [...reference('A'), ...List.filled(extra, 0x41)];
        expect(() => fromUtf16(input), throwsFormatException);
        expect(tryFromUtf16(input), isNull);
      }
    });

    test('a value outside 0..255', () {
      for (final x in [-1, 0x100]) {
        final input = reference('AB')..[1] = x;
        expect(() => fromUtf16(input), throwsFormatException);
        expect(() => be.decoder.convert([...input, ...reference('C')]),
            throwsFormatException);
      }
    });

    test('a value outside 0..255 in the low surrogate of a pair', () {
      // The low 8 bits make a valid pair, so only the range check fails.
      expect(
          () => be.decoder.convert([0xD8, 0, 0x1DC, 0]), throwsFormatException);
      expect(() => be.decoder.convert([0xD8, 0, 0xDC, 0x100]),
          throwsFormatException);
      expect(lenientBe.decoder.convert([0xD8, 0, 0x1DC, 0]), [0x10000]);
    });

    test('unpaired surrogates', () {
      final high = 16 == 16 ? [0xD8, 0x00] : [0, 0, 0xD8, 0];
      final low = 16 == 16 ? [0xDC, 0x00] : [0, 0, 0xDC, 0];
      expect(() => fromUtf16(high), throwsFormatException);
      expect(() => fromUtf16(low), throwsFormatException);
      expect(
          () => fromUtf16([...high, ...reference('A')]), throwsFormatException);
      expect(fromUtf16(high, allowMalformed: true), '\uFFFD');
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
      expect(() => toUtf16(String.fromCharCode(0xD800)), throwsFormatException);
    });
  });

  group('differential', () {
    test('encoding matches String.codeUnits / String.runes', () {
      final random = Random();
      for (int n = 0; n < 200; n++) {
        final text = String.fromCharCodes(randomCodePoints(random.nextInt(40)));
        expect(toUtf16(text), reference(text));
        expect(toUtf16(text, littleEndian: true), reference(text, le: true));
        expect(fromUtf16(reference(text)), text);
        expect(fromUtf16(reference(text, le: true), littleEndian: true), text);
      }
    });
  });
}
