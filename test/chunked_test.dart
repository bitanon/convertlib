// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:async';
import 'dart:convert' as cvt;
import 'dart:math';
import 'dart:typed_data';

import 'package:convertlib/convertlib.dart';
import 'package:convertlib/src/core/chunked.dart';
import 'package:test/test.dart';

import 'utils.dart';

class _Collect implements Sink<Iterable<int>> {
  final List<int> out = [];
  bool closed = false;

  @override
  void add(Iterable<int> data) => out.addAll(data);

  @override
  void close() => closed = true;
}

/// Converts [input] with a chunked conversion, cutting it into chunks of
/// random length (empty ones included), each a `Uint8List` if [bytes].
List<int> streamed(
  cvt.Converter<Iterable<int>, Iterable<int>> converter,
  List<int> input,
  Random random, {
  bool bytes = false,
  int maxChunk = 9,
}) {
  final collect = _Collect();
  final sink = converter.startChunkedConversion(collect);
  int i = 0;
  while (i < input.length) {
    final k = min(random.nextInt(maxChunk + 1), input.length - i);
    final chunk = input.sublist(i, i + k);
    sink.add(bytes ? Uint8List.fromList(chunk) : chunk);
    i += k;
  }
  sink.close();
  expect(collect.closed, isTrue);
  return collect.out;
}

/// The output of [f], or the type of the exception it throws.
Object outcome(Iterable<int> Function() f) {
  try {
    return f().toList();
  } on FormatException {
    return FormatException;
  }
}

/// Character codes to corrupt an encoded input with.
const _noise = [
  0x00, 0x20, 0x0a, 0x25, 0x2b, 0x3c, 0x3d, 0x3e, 0x41, 0x7a, 0x7e, //
  0x80, 0xC2, 0xE0, 0xED, 0xF0, 0xF4, 0xFF, 0x1C3, -1,
];

/// Inserts or replaces a few random elements of [input] with [_noise].
List<int> corrupt(List<int> input, Random random) {
  final out = List<int>.of(input);
  final n = random.nextInt(3) + 1;
  for (int j = 0; j < n; j++) {
    final x = _noise[random.nextInt(_noise.length)];
    final at = random.nextInt(out.length + 1);
    if (at < out.length && random.nextBool()) {
      out[at] = x;
    } else {
      out.insert(at, x);
    }
  }
  return out;
}

/// The codecs whose encoder and decoder both stream in whole groups.
final _codecs = <String, IterableCodec>{
  'Base2Codec.standard': Base2Codec.standard,
  'Base16Codec.upper': Base16Codec.upper,
  'Base16Codec.lower': Base16Codec.lower,
  'Base32Codec.standard': Base32Codec.standard,
  'Base32Codec.standardNoPadding': Base32Codec.standardNoPadding,
  'Base32Codec.lowercase': Base32Codec.lowercase,
  'Base32Codec.lowercaseNoPadding': Base32Codec.lowercaseNoPadding,
  'Base32Codec.hex': Base32Codec.hex,
  'Base32Codec.hexLower': Base32Codec.hexLower,
  'Base32Codec.crockford': Base32Codec.crockford,
  'Base32Codec.geohash': Base32Codec.geohash,
  'Base32Codec.z': Base32Codec.z,
  'Base32Codec.wordSafe': Base32Codec.wordSafe,
  'Base45Codec.standard': Base45Codec.standard,
  'Base64Codec.standard': Base64Codec.standard,
  'Base64Codec.standardNoPadding': Base64Codec.standardNoPadding,
  'Base64Codec.urlSafe': Base64Codec.urlSafe,
  'Base64Codec.urlSafeNoPadding': Base64Codec.urlSafeNoPadding,
  'Base64Codec.bcrypt': Base64Codec.bcrypt,
  'Base64Codec.imap': Base64Codec.imap,
  'Base64Codec.mime': Base64Codec.mime,
  'Base64Codec.pem': Base64Codec.pem,
  'Base64Codec.wrapped(8)': Base64Codec.wrapped(8, lineSeparator: '\n'),
  'Base64Codec.wrapped(4, "")': Base64Codec.wrapped(4, lineSeparator: ''),
  'Base8Codec.standard': Base8Codec.standard,
  'Base85Codec.standard': Base85Codec.standard,
  'Base85Codec.z85': Base85Codec.z85,
  'Base85Codec.git': Base85Codec.git,
  'PercentCodec.standard': PercentCodec.standard,
  'PercentCodec.component': PercentCodec.component,
  'PercentCodec.form': PercentCodec.form,
  'QuotedPrintableCodec.standard': QuotedPrintableCodec.standard,
  'QuotedPrintableCodec.binary': QuotedPrintableCodec.binary,
  'QuotedPrintableCodec.header': QuotedPrintableCodec.header,
  'UTF8Codec.standard': UTF8Codec.standard,
  'UTF8Codec.lenient': UTF8Codec.lenient,
  'UTF16Codec.standard': UTF16Codec.standard,
  'UTF16Codec.bigEndian': UTF16Codec.bigEndian,
  'UTF16Codec.littleEndian': UTF16Codec.littleEndian,
  'UTF16Codec(littleEndian, bom, allowMalformed)':
      UTF16Codec(littleEndian: true, bom: true, allowMalformed: true),
  'UTF32Codec.standard': UTF32Codec.standard,
  'UTF32Codec.littleEndian': UTF32Codec.littleEndian,
  'UTF32Codec(littleEndian, bom, allowMalformed)':
      UTF32Codec(littleEndian: true, bom: true, allowMalformed: true),
};

/// Whether the encoder of [codec] takes code points instead of bytes.
bool _text(IterableCodec codec) =>
    codec is UTF8Codec || codec is UTF16Codec || codec is UTF32Codec;

/// Whether a streamed decoder rejects an input of [length] that `convert`
/// accepts: hex and binary put a partial group first.
bool _rejectsPartial(IterableCodec codec, int length) {
  if (codec == Base2Codec.standard) return length % 8 != 0;
  if (codec == Base16Codec.upper || codec == Base16Codec.lower) {
    return length.isOdd;
  }
  return false;
}

void main() {
  final seed = DateTime.now().microsecondsSinceEpoch;
  final random = Random(seed);
  final reason = 'seed $seed';

  group('chunked: a stream equals the whole', () {
    _codecs.forEach((name, codec) {
      test('$name encoder', () {
        for (int n = 0; n < 100; n++) {
          final input = _text(codec) ? randomCodePoints(n) : randomBytes(n);
          final whole = outcome(() => codec.encoder.convert(input));
          for (final bytes in [false, true]) {
            if (bytes && _text(codec)) continue;
            expect(
              outcome(
                () => streamed(codec.encoder, input, random, bytes: bytes),
              ),
              whole,
              reason: '$reason, length $n',
            );
          }
        }
      });

      test('$name decoder', () {
        for (int n = 0; n < 100; n++) {
          final m = codec == Base85Codec.z85 ? n & ~3 : n;
          final input = _text(codec) ? randomCodePoints(m) : randomBytes(m);
          final encoded = codec.encoder.convert(input).toList();
          expect(
            streamed(codec.decoder, encoded, random),
            codec.decoder.convert(encoded).toList(),
            reason: '$reason, length $n',
          );
        }
      });

      test('$name decoder on corrupted input', () {
        for (int n = 0; n < 200; n++) {
          final m = n % 40;
          final input = randomBytes(codec == Base85Codec.z85 ? m & ~3 : m);
          final encoded = _text(codec)
              ? input
              : corrupt(codec.encoder.convert(input).toList(), random);
          final bad = _text(codec) ? corrupt(input, random) : encoded;
          if (_rejectsPartial(codec, bad.length)) continue;
          expect(
            outcome(() => streamed(codec.decoder, bad, random)),
            outcome(() => codec.decoder.convert(bad)),
            reason: '$reason, input $bad',
          );
        }
      });
    });

    test('UTF-8, UTF-16 and UTF-32 encoders with surrogates', () {
      final units = <int>[];
      for (final encoder in <cvt.Converter<Iterable<int>, Iterable<int>>>[
        UTF8Codec.standard.encoder,
        UTF16Codec.standard.encoder,
        UTF16Codec.littleEndian.encoder,
        UTF32Codec.standard.encoder,
      ]) {
        for (int n = 0; n < 200; n++) {
          final s = String.fromCharCodes(randomCodePoints(n % 20));
          units
            ..clear()
            ..addAll(s.codeUnits);
          if (n.isOdd) units.addAll(corrupt(const [], random));
          expect(
            outcome(() => streamed(encoder, units, random)),
            outcome(() => encoder.convert(units)),
            reason: '$reason, input $units',
          );
        }
      }
    });

    test('UTF-16 and UTF-32 byte order marks split across chunks', () {
      const marked = <IterableCodec>[
        UTF16Codec.standard,
        UTF16Codec(littleEndian: true, bom: true),
        UTF32Codec.standard,
        UTF32Codec(littleEndian: true, bom: true, allowMalformed: true),
      ];
      for (final codec in marked) {
        final orders = codec is UTF16Codec
            ? <IterableCodec>[UTF16Codec.bigEndian, UTF16Codec.littleEndian]
            : <IterableCodec>[UTF32Codec.bigEndian, UTF32Codec.littleEndian];
        for (final points in [
          <int>[],
          [0x61],
          [0x61, 0x1F600, 0x62],
          [0xFEFF, 0x61],
        ]) {
          for (final order in orders) {
            // the text after a byte order mark, and without one
            for (final input in [
              order.encoder.convert([0xFEFF, ...points]),
              order.encoder.convert(points),
            ]) {
              expect(
                outcome(
                    () => streamed(codec.decoder, input, random, maxChunk: 3)),
                outcome(() => codec.decoder.convert(input)),
                reason: '$reason, input $input',
              );
            }
          }
          expect(
            streamed(codec.encoder, points, random, maxChunk: 2),
            codec.encoder.convert(points),
            reason: '$reason, points $points',
          );
        }
      }
    });

    test('Ascii85 with frames and whitespace', () {
      for (int n = 0; n < 300; n++) {
        final input = randomBytes(n % 30);
        var encoded = Base85Codec.standard.encoder.convert(input).toList();
        if (random.nextBool()) encoded = [0x3c, 0x7e, ...encoded];
        if (random.nextBool()) encoded = [...encoded, 0x7e, 0x3e];
        for (int j = random.nextInt(4); j > 0; j--) {
          encoded.insert(random.nextInt(encoded.length + 1), 0x20);
        }
        if (n % 3 == 0) encoded = corrupt(encoded, random);
        expect(
          outcome(
              () => streamed(Base85Codec.standard.decoder, encoded, random)),
          outcome(() => Base85Codec.standard.decoder.convert(encoded)),
          reason: '$reason, input $encoded',
        );
      }
    });

    test('quoted-printable text with line breaks and spaces', () {
      // Spaces, CRLF, `=` and `.` exercise the look-ahead of the encoder,
      // and the column it keeps between chunks.
      const pool = [0x61, 0x20, 0x09, 0x2E, 0x3D, 0x0D, 0x0A, 0xE9];
      for (final codec in [
        QuotedPrintableCodec.standard,
        QuotedPrintableCodec.binary,
        QuotedPrintableCodec.header,
      ]) {
        for (int n = 0; n < 300; n++) {
          final input = [
            for (int i = 0; i < n; i++) pool[random.nextInt(pool.length)]
          ];
          final encoded = codec.encoder.convert(input).toList();
          expect(
            streamed(codec.encoder, input, random, maxChunk: 1 + n % 90),
            encoded,
            reason: '$reason, input $input',
          );
          // decoding also sees spaces before line breaks and soft breaks
          final noisy = corrupt(encoded, random);
          expect(
            outcome(() => streamed(codec.decoder, noisy, random)),
            outcome(() => codec.decoder.convert(noisy)),
            reason: '$reason, input $noisy',
          );
        }
      }
    });

    test('Ascii85 frame edge cases, one character per chunk', () {
      for (final s in [
        '',
        ' ',
        '<',
        '<~',
        '<~>',
        '<~~>',
        '~>',
        ' <~ ~> ',
        '<~z~>',
        'z',
        '<~!!~>',
        '<~ ! ! ~ >',
        '<~!!!!!~>!',
        '!!!~>!!',
        '<~ <~!!~>',
        '!!!!z!!!!!',
        '!z!!!',
        '<~87cURD]i,"Ebo80~>',
        '87cURD]i,"Ebo80',
      ]) {
        final codes = s.codeUnits;
        expect(
          outcome(
            () => streamed(Base85Codec.standard.decoder, codes, random,
                maxChunk: 1),
          ),
          outcome(() => Base85Codec.standard.decoder.convert(codes)),
          reason: '"$s"',
        );
      }
    });
  });

  test('wrapped Base-64 emits complete groups before the line fills', () {
    // RFC 4648 section 10. Only the final partial group needs padding.
    final out = _Collect();
    final sink = Base64Codec.wrapped(1024).encoder.startChunkedConversion(out);
    sink.add('fo'.codeUnits);
    expect(out.out, isEmpty);
    sink.add('ob'.codeUnits);
    expect(out.out, 'Zm9v'.codeUnits);
    sink.close();
    expect(out.out, 'Zm9vYg=='.codeUnits);
  });

  test('wrapped Base-64 keeps separators between lines at every cut', () {
    for (final width in [4, 8, 12, 76]) {
      final encoder = Base64Codec.wrapped(width).encoder;
      for (final n in [57, 58, 59, 60]) {
        final input = Uint8List.fromList(List.generate(n, (i) => i));
        final text = cvt.base64.encode(input);
        final expected = [
          for (var i = 0; i < text.length; i += width)
            text.substring(i, min(i + width, text.length)),
        ].join('\r\n');
        for (var cut = 0; cut <= n; cut++) {
          final out = _Collect();
          encoder.startChunkedConversion(out)
            ..add(input.take(cut))
            ..add(const [])
            ..add(Uint8List.sublistView(input, cut))
            ..close();
          expect(String.fromCharCodes(out.out), expected,
              reason: 'width=$width, n=$n, cut=$cut');
        }
      }
    }
  });

  test('Ascii85 keeps bounded state across ignored whitespace', () {
    final out = _Collect();
    final sink =
        Base85Codec.standard.decoder.startChunkedConversion(out) as ChunkedSink;
    sink.add('<~!!'.codeUnits);
    for (var i = 0; i < 50; i++) {
      sink.add(List.filled(100, 0x20));
    }
    // At most six digits and one separator per gap, including the ends.
    expect(sink.join(const []).length, lessThanOrEqualTo(13));
    sink.add('!!!~>'.codeUnits);
    sink.close();
    expect(out.out, [0, 0, 0, 0]); // Five zero digits in Ascii85.
    expect(sink.join(const []), isEmpty);
  });

  test('quoted-printable rejects excess whitespace before retaining it', () {
    final decoder = QuotedPrintableCodec.withWhitespaceLimit(3).decoder;
    for (final prefix in ['', '=']) {
      final sink = decoder.startChunkedConversion(_Collect()) as ChunkedSink;
      sink.add('$prefix \t'.codeUnits);
      sink.add(const []);
      sink.add([32]);
      expect(
          () => sink.add([9]),
          throwsWith<FormatException>(
              'FormatException: Whitespace run exceeds 3 characters'));
      expect(sink.join(const []), '$prefix \t '.codeUnits);
      sink.close();
      expect(sink.join(const []), isEmpty);
    }
  });

  group('chunked: a long wrapped Base-64 line, one byte per chunk', () {
    // A wrapped encoder converts whole lines. Each chunk used to copy the
    // part of the line held so far, so a line sent one byte at a time took
    // time quadratic in its length: a line of 2^17 characters took about a
    // minute. The output must equal the conversion of the whole.
    test('two and a bit lines of 2^17 characters', () {
      final codec = Base64Codec.wrapped(1 << 17, lineSeparator: '\n');
      final input = randomBytes(2 * 98304 + 1000);
      const limit = Duration(seconds: 20);
      final out = _Collect();
      final sink = codec.encoder.startChunkedConversion(out);
      final watch = Stopwatch()..start();
      for (int i = 0; i < input.length; i++) {
        sink.add([input[i]]);
        if (i % 4096 == 0 && watch.elapsed > limit) {
          fail('$i bytes took more than $limit');
        }
      }
      sink.close();
      expect(out.out, codec.encoder.convert(input));
      expect(out.closed, isTrue);
    });
  });

  group('chunked: long whitespace runs, one element per chunk', () {
    // A decoder holds a run of whitespace until it sees what follows. Each
    // chunk used to copy and rescan the run held so far, so a run sent one
    // element at a time took time quadratic in its length: 40,000 spaces
    // took seconds, and these runs minutes. The output must equal the
    // conversion of the whole.
    const n = 200000;
    final spaces = List.filled(n, 0x20);
    final mixed = List.generate(n, (i) => i.isEven ? 0x20 : 0x09);
    // The adds run without a pause, where a test timeout can not fire, so
    // the loop checks the time itself.
    const limit = Duration(seconds: 20);
    List<int> oneByOne(
        cvt.Converter<Iterable<int>, Iterable<int>> c, List<int> input) {
      final out = _Collect();
      final sink = c.startChunkedConversion(out);
      final watch = Stopwatch()..start();
      for (int i = 0; i < input.length; i++) {
        sink.add([input[i]]);
        if (i % 4096 == 0 && watch.elapsed > limit) {
          fail('$i elements took more than $limit');
        }
      }
      sink.close();
      return out.out;
    }

    test('quoted-printable', () {
      final decoder = QuotedPrintableCodec.standard.decoder;
      for (final run in [spaces, mixed]) {
        for (final input in [
          [...run, 0x61], // kept: text follows
          [...run, 0x0D, 0x0A, 0x61], // dropped: the line ends
          [...run], // dropped: the input ends
          [0x3D, ...run, 0x0D, 0x0A, 0x61], // a soft line break
          [0x3D, ...run], // a soft line break at the end
          [0x3D, ...run, 0x61], // a `=` kept as it is
        ]) {
          expect(oneByOne(decoder, input), decoder.convert(input),
              reason: 'starts ${input.take(2)}, ends ${input.last}');
        }
      }
    });

    test('Ascii85', () {
      final decoder = Base85Codec.standard.decoder;
      final group = '87cURD]i,"Ebo80'.codeUnits;
      for (final run in [spaces, mixed]) {
        for (final input in [
          [...run, ...group], // before the first group
          [...group.take(2), ...run, ...group.skip(2)], // inside a group
          [0x3C, 0x7E, ...group, ...run, 0x7E, 0x3E], // before `~>`
        ]) {
          expect(oneByOne(decoder, input), decoder.convert(input),
              reason: 'starts ${input.take(2)}');
        }
        // `~` and `>` apart are not the end of a frame, in both.
        final apart = [...group, 0x7E, ...run, 0x3E];
        expect(outcome(() => oneByOne(decoder, apart)),
            outcome(() => decoder.convert(apart)));
      }
    });
  });

  group('chunked known answers, one element per chunk', () {
    List<int> oneByOne(
        cvt.Converter<Iterable<int>, Iterable<int>> c, List<int> input) {
      final collect = _Collect();
      final sink = c.startChunkedConversion(collect);
      for (final x in input) {
        sink.add([x]);
      }
      sink.close();
      return collect.out;
    }

    String text(List<int> codes) => String.fromCharCodes(codes);
    final foobar = 'foobar'.codeUnits;

    test('Base-64 encodes foobar (RFC 4648)', () {
      expect(text(oneByOne(Base64Codec.standard.encoder, foobar)), 'Zm9vYmFy');
      expect(
        text(oneByOne(Base64Codec.standard.encoder, 'fooba'.codeUnits)),
        'Zm9vYmE=',
      );
    });

    test('Base-64 decodes Zm9vYmE= (RFC 4648)', () {
      expect(
        oneByOne(Base64Codec.standard.decoder, 'Zm9vYmE='.codeUnits),
        'fooba'.codeUnits,
      );
    });

    test('Base-32 encodes foobar (RFC 4648)', () {
      expect(
        text(oneByOne(Base32Codec.standard.encoder, foobar)),
        'MZXW6YTBOI======',
      );
    });

    test('hex decodes 666f6f', () {
      expect(oneByOne(Base16Codec.lower.decoder, '666f6f'.codeUnits),
          'foo'.codeUnits);
    });

    test('percent decodes an escape split across chunks', () {
      expect(oneByOne(PercentCodec.form.decoder, 'a%20b+c'.codeUnits),
          'a b c'.codeUnits);
    });

    test('UTF-8 decodes sequences split across chunks', () {
      final s = 'a©€\u{1F600}';
      expect(oneByOne(UTF8Codec.standard.decoder, cvt.utf8.encode(s)),
          s.runes.toList());
    });

    test('UTF-8 encodes a surrogate pair split across chunks', () {
      final s = 'a\u{1F600}b';
      expect(oneByOne(UTF8Codec.standard.encoder, s.codeUnits),
          cvt.utf8.encode(s));
    });

    test('Ascii85 decodes a framed group', () {
      // https://en.wikipedia.org/wiki/Ascii85#Example_for_Ascii85
      expect(
        oneByOne(Base85Codec.standard.decoder, '<~9jqo^~>'.codeUnits),
        'Man '.codeUnits,
      );
    });

    test('Base-64 matches dart:convert on a random stream', () {
      final input = randomBytes(1000);
      expect(
        text(streamed(Base64Codec.standard.encoder, input, random)),
        cvt.base64.encode(input),
        reason: reason,
      );
    });
  });

  group('chunked partial groups and padding', () {
    void feed(cvt.Converter<Iterable<int>, Iterable<int>> c, List<String> s) {
      final sink = c.startChunkedConversion(_Collect());
      for (final x in s) {
        sink.add(x.codeUnits);
      }
      sink.close();
    }

    test('hex rejects an odd length that convert accepts', () {
      expect(fromHex('abc'), [0x0a, 0xbc]);
      expect(() => feed(Base16Codec.lower.decoder, ['ab', 'c']),
          throwsWith<FormatException>('FormatException: Invalid length: odd'));
    });

    test('binary rejects a length that is not a multiple of 8', () {
      expect(
          () => feed(Base2Codec.standard.decoder, ['0101']),
          throwsWith<FormatException>(
              'FormatException: Invalid length: not a multiple of 8'));
    });

    test('octal converts a partial group at the end', () {
      final collect = _Collect();
      final sink = Base8Codec.standard.encoder.startChunkedConversion(collect);
      sink.add([1]);
      sink.add([2, 3, 4]);
      sink.close();
      expect(String.fromCharCodes(collect.out), toOctal([1, 2, 3, 4]));
    });

    test('octal encodes foo held across byte and plain chunks', () {
      // 0x666f6f = 011 001 100 110 111 101 101 111
      final collect = _Collect();
      final sink = Base8Codec.standard.encoder.startChunkedConversion(collect);
      sink.add(Uint8List.fromList([0x66]));
      sink.add(const <int>[]);
      sink.add([0x6f].map((x) => x));
      sink.add(Uint8List.fromList([0x6f]));
      sink.close();
      expect(String.fromCharCodes(collect.out), '31467557');
    });

    test('octal holds values outside a byte as convert sees them', () {
      for (final wide in const [0x1C3, -1, 0x100, 0x130, 0x137]) {
        final input = [0x30, 0x31, wide, 0x32, 0x33, 0x37];
        final whole = outcome(() => Base8Codec.standard.decoder.convert(input));
        for (final cut in const [0, 1, 2]) {
          final collect = _Collect();
          final sink =
              Base8Codec.standard.decoder.startChunkedConversion(collect);
          expect(
            outcome(() {
              sink.add(Uint8List.fromList(input.sublist(0, cut)));
              sink.add(input.sublist(cut, 4));
              sink.add(Uint8List.fromList(input.sublist(4)));
              sink.close();
              return collect.out;
            }),
            whole,
            reason: 'value $wide, cut at $cut',
          );
        }
      }
    });

    test('Base-64 accepts more padding after padding', () {
      final collect = _Collect();
      final sink = Base64Codec.standard.decoder.startChunkedConversion(collect);
      sink.add('Zg=='.codeUnits);
      sink.add('=='.codeUnits);
      sink.add(<int>{0x3d}); // not a List
      sink.close();
      expect(collect.out, [0x66]);
    });

    test('Base-64 rejects data after padding', () {
      expect(
          () => feed(Base64Codec.standard.decoder, ['Zg==', 'AAAA']),
          throwsWith<FormatException>(
              'FormatException: Invalid character after padding'));
      expect(
          () => feed(Base64Codec.standard.decoder, ['Zg==A']),
          throwsWith<FormatException>(
              'FormatException: Invalid character after padding'));
    });

    test('Z85 rejects a partial group at the end', () {
      expect(() => feed(Base85Codec.z85.decoder, ['HelloWo']),
          throwsWith<FormatException>('FormatException: Invalid length'));
    });
  });

  group('chunked rejection', () {
    for (final c in <cvt.Converter<Iterable<int>, Iterable<int>>>[
      Base36Codec.standard.encoder,
      Base36Codec.standard.decoder,
      Base58Codec.standard.encoder,
      Base58Codec.standard.decoder,
      Base62Codec.standard.encoder,
      Base62Codec.standard.decoder,
      Base85Codec.ipv6.encoder,
      Base85Codec.ipv6.decoder,
    ]) {
      test('${c.runtimeType} throws', () {
        expect(
            () => c.startChunkedConversion(_Collect()),
            throwsWith<UnsupportedError>(startsWith('Unsupported operation: '
                'This converter does not support chunked conversions')));
      });
    }
  });

  group('chunked Stream', () {
    test('bind encodes a stream of byte chunks', () async {
      final input = randomBytes(500);
      final chunks = <Uint8List>[];
      for (int i = 0; i < input.length; i += 37) {
        chunks.add(Uint8List.sublistView(input, i, min(i + 37, input.length)));
      }
      final out = await Base64Codec.standard.encoder
          .bind(Stream.fromIterable(chunks))
          .expand((x) => x)
          .toList();
      expect(String.fromCharCodes(out), toBase64(input));
    });

    test('bind reports a FormatException as a stream error', () async {
      final stream = Base64Codec.standard.decoder
          .bind(Stream.fromIterable(['Zg==', '!'].map((s) => s.codeUnits)));
      await expectLater(
          stream.toList(),
          throwsWith<FormatException>(
              'FormatException: Invalid character after padding'));
    });

    test('fuse decodes what it encodes', () async {
      final input = randomBytes(300);
      final fused =
          Base32Codec.standard.encoder.fuse(Base32Codec.standard.decoder);
      final out = await fused
          .bind(Stream.fromIterable([input.sublist(0, 7), input.sublist(7)]))
          .expand((x) => x)
          .toList();
      expect(out, input);
    });
  });
}
