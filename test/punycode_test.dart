import 'dart:math';

import 'package:convertlib/convertlib.dart';
import 'package:test/test.dart';

import './utils.dart';

// Expected values: the sample strings of RFC 3492 section 7.1 (vendored
// below; no Dart package implements Punycode), the output of Python's
// `punycode` and `idna` codecs, and the reference implementation of
// RFC 3492 appendix C, transcribed in `_refEncode` and `_refDecode`.

const _alphabet = 'abcdefghijklmnopqrstuvwxyz0123456789';

// RFC 3492, "7.1 Sample strings", the Punycode and its code points. The
// uppercase `D` of (I) is mixed-case annotation (appendix A), which this
// codec does not write.
const _annotated = 'b1abfaaepdrnnbgefbaDotcwatmq2g4l';
const _rfc3492 = <String, List<int>>{
  // (A) Arabic (Egyptian)
  'egbpdaj6bu4bxfgehfvwxn': [
    0x0644, 0x064A, 0x0647, 0x0645, 0x0627, 0x0628, 0x062A, 0x0643, 0x0644, //
    0x0645, 0x0648, 0x0634, 0x0639, 0x0631, 0x0628, 0x064A, 0x061F,
  ],
  // (B) Chinese (simplified)
  'ihqwcrb4cv8a8dqg056pqjye': [
    0x4ED6, 0x4EEC, 0x4E3A, 0x4EC0, 0x4E48, 0x4E0D, 0x8BF4, 0x4E2D, 0x6587, //
  ],
  // (C) Chinese (traditional)
  'ihqwctvzc91f659drss3x8bo0yb': [
    0x4ED6, 0x5011, 0x7232, 0x4EC0, 0x9EBD, 0x4E0D, 0x8AAA, 0x4E2D, 0x6587, //
  ],
  // (D) Czech
  'Proprostnemluvesky-uyb24dma41a': [
    0x0050, 0x0072, 0x006F, 0x010D, 0x0070, 0x0072, 0x006F, 0x0073, 0x0074, //
    0x011B, 0x006E, 0x0065, 0x006D, 0x006C, 0x0075, 0x0076, 0x00ED, 0x010D,
    0x0065, 0x0073, 0x006B, 0x0079,
  ],
  // (E) Hebrew
  '4dbcagdahymbxekheh6e0a7fei0b': [
    0x05DC, 0x05DE, 0x05D4, 0x05D4, 0x05DD, 0x05E4, 0x05E9, 0x05D5, 0x05D8, //
    0x05DC, 0x05D0, 0x05DE, 0x05D3, 0x05D1, 0x05E8, 0x05D9, 0x05DD, 0x05E2,
    0x05D1, 0x05E8, 0x05D9, 0x05EA,
  ],
  // (F) Hindi (Devanagari)
  'i1baa7eci9glrd9b2ae1bj0hfcgg6iyaf8o0a1dig0cd': [
    0x092F, 0x0939, 0x0932, 0x094B, 0x0917, 0x0939, 0x093F, 0x0928, 0x094D, //
    0x0926, 0x0940, 0x0915, 0x094D, 0x092F, 0x094B, 0x0902, 0x0928, 0x0939,
    0x0940, 0x0902, 0x092C, 0x094B, 0x0932, 0x0938, 0x0915, 0x0924, 0x0947,
    0x0939, 0x0948, 0x0902,
  ],
  // (G) Japanese (kanji and hiragana)
  'n8jok5ay5dzabd5bym9f0cm5685rrjetr6pdxa': [
    0x306A, 0x305C, 0x307F, 0x3093, 0x306A, 0x65E5, 0x672C, 0x8A9E, 0x3092, //
    0x8A71, 0x3057, 0x3066, 0x304F, 0x308C, 0x306A, 0x3044, 0x306E, 0x304B,
  ],
  // (H) Korean (Hangul syllables)
  '989aomsvi5e83db1d2a355cv1e0vak1dwrv93d5xbh15a0dt30a5jpsd879ccm6fea98c': [
    0xC138, 0xACC4, 0xC758, 0xBAA8, 0xB4E0, 0xC0AC, 0xB78C, 0xB4E4, 0xC774, //
    0xD55C, 0xAD6D, 0xC5B4, 0xB97C, 0xC774, 0xD574, 0xD55C, 0xB2E4, 0xBA74,
    0xC5BC, 0xB9C8, 0xB098, 0xC88B, 0xC744, 0xAE4C,
  ],
  // (I) Russian (Cyrillic)
  _annotated: [
    0x043F, 0x043E, 0x0447, 0x0435, 0x043C, 0x0443, 0x0436, 0x0435, 0x043E, //
    0x043D, 0x0438, 0x043D, 0x0435, 0x0433, 0x043E, 0x0432, 0x043E, 0x0440,
    0x044F, 0x0442, 0x043F, 0x043E, 0x0440, 0x0443, 0x0441, 0x0441, 0x043A,
    0x0438,
  ],
  // (J) Spanish
  'PorqunopuedensimplementehablarenEspaol-fmd56a': [
    0x0050, 0x006F, 0x0072, 0x0071, 0x0075, 0x00E9, 0x006E, 0x006F, 0x0070, //
    0x0075, 0x0065, 0x0064, 0x0065, 0x006E, 0x0073, 0x0069, 0x006D, 0x0070,
    0x006C, 0x0065, 0x006D, 0x0065, 0x006E, 0x0074, 0x0065, 0x0068, 0x0061,
    0x0062, 0x006C, 0x0061, 0x0072, 0x0065, 0x006E, 0x0045, 0x0073, 0x0070,
    0x0061, 0x00F1, 0x006F, 0x006C,
  ],
  // (K) Vietnamese
  'TisaohkhngthchnitingVit-kjcr8268qyxafd2f1b9g': [
    0x0054, 0x1EA1, 0x0069, 0x0073, 0x0061, 0x006F, 0x0068, 0x1ECD, 0x006B, //
    0x0068, 0x00F4, 0x006E, 0x0067, 0x0074, 0x0068, 0x1EC3, 0x0063, 0x0068,
    0x1EC9, 0x006E, 0x00F3, 0x0069, 0x0074, 0x0069, 0x1EBF, 0x006E, 0x0067,
    0x0056, 0x0069, 0x1EC7, 0x0074,
  ],
  // (L) 3<nen>B<gumi><kinpachi><sensei>
  '3B-ww4c5e180e575a65lsy2b': [
    0x0033, 0x5E74, 0x0042, 0x7D44, 0x91D1, 0x516B, 0x5148, 0x751F, //
  ],
  // (M) <amuro><namie>-with-SUPER-MONKEYS
  '-with-SUPER-MONKEYS-pc58ag80a8qai00g7n9n': [
    0x5B89, 0x5BA4, 0x5948, 0x7F8E, 0x6075, 0x002D, 0x0077, 0x0069, 0x0074, //
    0x0068, 0x002D, 0x0053, 0x0055, 0x0050, 0x0045, 0x0052, 0x002D, 0x004D,
    0x004F, 0x004E, 0x004B, 0x0045, 0x0059, 0x0053,
  ],
  // (N) Hello-Another-Way-<sorezore><no><basho>
  'Hello-Another-Way--fc4qua05auwb3674vfr0b': [
    0x0048, 0x0065, 0x006C, 0x006C, 0x006F, 0x002D, 0x0041, 0x006E, 0x006F, //
    0x0074, 0x0068, 0x0065, 0x0072, 0x002D, 0x0057, 0x0061, 0x0079, 0x002D,
    0x305D, 0x308C, 0x305E, 0x308C, 0x306E, 0x5834, 0x6240,
  ],
  // (O) <hitotsu><yane><no><shita>2
  '2-u9tlzr9756bt3uc0v': [
    0x3072, 0x3068, 0x3064, 0x5C4B, 0x6839, 0x306E, 0x4E0B, 0x0032, //
  ],
  // (P) Maji<de>Koi<suru>5<byou><mae>
  'MajiKoi5-783gue6qz075azm5e': [
    0x004D, 0x0061, 0x006A, 0x0069, 0x3067, 0x004B, 0x006F, 0x0069, 0x3059, //
    0x308B, 0x0035, 0x79D2, 0x524D,
  ],
  // (Q) <pafii>de<runba>
  'de-jg4avhby1noc0d': [
    0x30D1, 0x30D5, 0x30A3, 0x30FC, 0x0064, 0x0065, 0x30EB, 0x30F3, 0x30D0, //
  ],
  // (R) <sono><supiido><de>
  'd9juau41awczczp': [
    0x305D, 0x306E, 0x30B9, 0x30D4, 0x30FC, 0x30C9, 0x3067, //
  ],
  // (S) -> $1.00 <-
  r'-> $1.00 <--': [
    0x002D, 0x003E, 0x0020, 0x0024, 0x0031, 0x002E, 0x0030, 0x0030, 0x0020, //
    0x003C, 0x002D,
  ],
};

// Python 3.10: `s.encode('punycode')`.
const _python = <String, String>{
  '': '',
  'a': 'a-',
  'abc': 'abc-',
  '\u0080': 'a',
  'ü': 'tda',
  'ÿ': 'wda',
  'bücher': 'bcher-kva',
  'münchen': 'mnchen-3ya',
  'faß': 'fa-hia',
  'mañana': 'maana-pta',
  '\u{1F600}': 'e28h',
  'a\u{1F600}b': 'ab-no82a',
  '\u{10FFFF}': 'dn32g',
  'пример': 'e1afmkfd',
  '例え': 'r8jz45g',
  'テスト': 'zckzah',
};

// Python 3.10: `s.encode('idna')`.
const _pythonIdna = <String, String>{
  'münchen.de': 'xn--mnchen-3ya.de',
  'bücher.example': 'xn--bcher-kva.example',
  'mañana.com': 'xn--maana-pta.com',
  'example.com': 'example.com',
  'παράδειγμα.'
      'δοκιμή': 'xn--hxajbheg2az3al.xn--jxalpdlp',
  '例え.テスト': 'xn--r8jz45g.xn--zckzah',
  'пример.'
      'испытание': 'xn--e1afmkfd.xn--80akhbyknj4f',
};

// RFC 3492, appendix C "Punycode sample implementation": `punycode_encode`
// and `punycode_decode`, transcribed without case flags. `maxint` is the
// unsigned 32-bit maximum; null stands for a failure.
const int _maxint = 0xFFFFFFFF;

int _adapt(int delta, int numpoints, bool firsttime) {
  int k;
  delta = firsttime ? delta ~/ 700 : delta ~/ 2;
  delta += delta ~/ numpoints;
  for (k = 0; delta > ((36 - 1) * 26) ~/ 2; k += 36) {
    delta ~/= 36 - 1;
  }
  return k + (36 - 1 + 1) * delta ~/ (delta + 38);
}

// encode_digit: 0..25 map to a..z, 26..35 map to 0..9.
int _encodeDigit(int d) => d + 22 + (d < 26 ? 75 : 0);

// decode_digit: the digit value of a code point, or 36 if it has none.
int _decodeDigit(int cp) => cp >= 48 && cp - 48 < 10
    ? cp - 22
    : cp >= 65 && cp - 65 < 26
        ? cp - 65
        : cp >= 97 && cp - 97 < 26
            ? cp - 97
            : 36;

String? _refEncode(List<int> input) {
  int n = 0x80, delta = 0, bias = 72, h, b, j, m, q, k, t;
  final output = <int>[];
  for (j = 0; j < input.length; ++j) {
    if (input[j] < 0x80) output.add(input[j]);
  }
  h = b = output.length;
  if (b > 0) output.add(0x2D);
  while (h < input.length) {
    m = _maxint;
    for (j = 0; j < input.length; ++j) {
      if (input[j] >= n && input[j] < m) m = input[j];
    }
    if (m - n > (_maxint - delta) ~/ (h + 1)) return null;
    delta += (m - n) * (h + 1);
    n = m;
    for (j = 0; j < input.length; ++j) {
      if (input[j] < n) {
        if (++delta > _maxint) return null;
      }
      if (input[j] == n) {
        q = delta;
        for (k = 36;; k += 36) {
          t = k <= bias
              ? 1
              : k >= bias + 26
                  ? 26
                  : k - bias;
          if (q < t) break;
          output.add(_encodeDigit(t + (q - t) % (36 - t)));
          q = (q - t) ~/ (36 - t);
        }
        output.add(_encodeDigit(q));
        bias = _adapt(delta, h + 1, h == b);
        delta = 0;
        ++h;
      }
    }
    ++delta;
    ++n;
  }
  return String.fromCharCodes(output);
}

List<int>? _refDecode(String input) {
  int n = 0x80, i = 0, bias = 72, b, j, inp, oldi, w, k, digit, t;
  final output = <int>[];
  b = 0;
  for (j = 0; j < input.length; ++j) {
    if (input.codeUnitAt(j) == 0x2D) b = j;
  }
  for (j = 0; j < b; ++j) {
    if (input.codeUnitAt(j) >= 0x80) return null;
    output.add(input.codeUnitAt(j));
  }
  for (inp = b > 0 ? b + 1 : 0; inp < input.length;) {
    oldi = i;
    w = 1;
    for (k = 36;; k += 36) {
      if (inp >= input.length) return null;
      digit = _decodeDigit(input.codeUnitAt(inp++));
      if (digit >= 36) return null;
      if (digit > (_maxint - i) ~/ w) return null;
      i += digit * w;
      t = k <= bias
          ? 1
          : k >= bias + 26
              ? 26
              : k - bias;
      if (digit < t) break;
      if (w > _maxint ~/ (36 - t)) return null;
      w *= (36 - t);
    }
    bias = _adapt(i - oldi, output.length + 1, oldi == 0);
    if (i ~/ (output.length + 1) > _maxint - n) return null;
    n += i ~/ (output.length + 1);
    i %= (output.length + 1);
    output.insert(i++, n);
  }
  return output;
}

/// Random code points: ASCII (with `-`) half of the time, so that the basic
/// part, the delimiter and the deltas all vary.
List<int> _mixed(Random rng, int n) => List.generate(n, (_) {
      if (rng.nextBool()) return rng.nextInt(0x80);
      for (;;) {
        final c = 0x80 + rng.nextInt(0x110000 - 0x80);
        if (c < 0xD800 || c > 0xDFFF) return c;
      }
    });

void main() {
  group('Test punycode', () {
    test('parameter overrides', () {
      const s = 'münchen.de';
      expect(toPunycode(s, domain: true, codec: PunycodeCodec.standard),
          PunycodeCodec.standard.encoder.convert(s));
      expect(toPunycode(s, codec: PunycodeCodec.domain), 'xn--mnchen-3ya.de');
      expect(toPunycode(s), isNot('xn--mnchen-3ya.de'));
      expect(toPunycode(s, domain: true), 'xn--mnchen-3ya.de');
      expect(fromPunycode('xn--mnchen-3ya.de', codec: PunycodeCodec.domain), s);
      expect(
          fromPunycode('mnchen-3ya',
              domain: true, codec: PunycodeCodec.standard),
          'münchen');
      expect(fromPunycode('xn--mnchen-3ya.de', domain: true), s);
      expect(tryFromPunycode('xn--mnchen-3ya.de', domain: true), s);
      expect(tryFromPunycode('mnchen-3ya', codec: PunycodeCodec.domain),
          'mnchen-3ya');
    });

    group('encoding <-> decoding', () {
      test('standard, random code points', () {
        for (int i = 0; i < 100; ++i) {
          final s = String.fromCharCodes(randomCodePoints(i));
          expect(fromPunycode(toPunycode(s)), s, reason: '[size: $i]');
        }
      });
      test('standard, mixed with ASCII', () {
        final rng = Random();
        for (int i = 0; i < 100; ++i) {
          final s = String.fromCharCodes(_mixed(rng, i));
          expect(fromPunycode(toPunycode(s)), s, reason: '[size: $i]');
        }
      });
      test('domain, random labels', () {
        final rng = Random();
        for (int i = 0; i < 100; ++i) {
          final labels = List.generate(1 + rng.nextInt(4), (_) {
            final cps = rng.nextBool()
                ? List.generate(
                    1 + rng.nextInt(10), (_) => 0x61 + rng.nextInt(26))
                : _mixed(rng, 1 + rng.nextInt(10))
                    .map((c) => c == 0x2E ? 0x61 : c)
                    .toList();
            return String.fromCharCodes(cps);
          });
          final s = labels.join('.');
          final e = toPunycode(s, domain: true);
          expect(e.codeUnits.every((c) => c < 0x80), isTrue, reason: s);
          expect(fromPunycode(e, domain: true), s, reason: '[round: $i] $e');
        }
      });
      test('every code point from U+0080 to U+10FFFF in steps', () {
        for (int c = 0x80; c <= 0x10FFFF; c += 0x3FF) {
          if (c >= 0xD800 && c <= 0xDFFF) continue;
          final s = 'a${String.fromCharCode(c)}b';
          expect(fromPunycode(toPunycode(s)), s, reason: '$c');
        }
      });
    });

    group('encoding', () {
      for (final e in _rfc3492.entries) {
        final want = e.key == _annotated ? e.key.toLowerCase() : e.key;
        test('RFC 3492 $want', () {
          expect(toPunycode(String.fromCharCodes(e.value)), want);
        });
      }
      for (final e in _python.entries) {
        test('python ${e.value}', () {
          expect(toPunycode(e.key), e.value);
        });
      }
      for (final e in _pythonIdna.entries) {
        test('idna ${e.value}', () {
          expect(toPunycode(e.key, domain: true), e.value);
        });
      }
      test('domain: the dots of RFC 3490 are written as full stops', () {
        expect(toPunycode('例え。テスト', domain: true), 'xn--r8jz45g.xn--zckzah');
        expect(toPunycode('münchen．de｡', domain: true), 'xn--mnchen-3ya.de.');
      });
      // RFC 3492 (B): 9 characters, 24 in Punycode, so the output grows when
      // the ASCII label after it is copied.
      test('domain: a label that encodes longer than it is', () {
        final b = String.fromCharCodes(_rfc3492['ihqwcrb4cv8a8dqg056pqjye']!);
        expect(toPunycode('$b.${'a' * 50}', domain: true),
            'xn--ihqwcrb4cv8a8dqg056pqjye.${'a' * 50}');
      });
      test('domain: ASCII labels and empty labels are kept as they are', () {
        expect(toPunycode('', domain: true), '');
        expect(toPunycode('.', domain: true), '.');
        expect(toPunycode('Example..COM.', domain: true), 'Example..COM.');
        expect(toPunycode('.münchen', domain: true), '.xn--mnchen-3ya');
      });
    });

    group('decoding', () {
      for (final e in _rfc3492.entries) {
        test('RFC 3492 ${e.key}', () {
          expect(fromPunycode(e.key), String.fromCharCodes(e.value));
        });
        test('RFC 3492 ${e.key.toUpperCase()}', () {
          // The digits may be in either case; the basic code points keep it.
          final want = String.fromCharCodes(e.value
              .map((c) => c >= 0x61 && c <= 0x7A ? c - 0x20 : c)
              .toList());
          expect(fromPunycode(e.key.toUpperCase()), want);
        });
      }
      for (final e in _python.entries) {
        test('python ${e.value}', () {
          expect(fromPunycode(e.value), e.key);
        });
      }
      for (final e in _pythonIdna.entries) {
        test('idna ${e.value}', () {
          expect(fromPunycode(e.value, domain: true), e.key);
        });
      }
      test('domain: the ACE prefix in any case', () {
        expect(fromPunycode('XN--MNCHEN-3YA.DE', domain: true), 'MüNCHEN.DE');
        expect(fromPunycode('Xn--mnchen-3ya.de.', domain: true), 'münchen.de.');
      });
      test('domain: other labels are kept as they are', () {
        expect(fromPunycode('', domain: true), '');
        expect(fromPunycode('..', domain: true), '..');
        expect(fromPunycode('xn-.xn-a.xn', domain: true), 'xn-.xn-a.xn');
        expect(fromPunycode('a-.bcher-kva', domain: true), 'a-.bcher-kva');
      });
      test('without a delimiter, everything is deltas', () {
        expect(fromPunycode(''), '');
        expect(fromPunycode('a'), '\u0080');
      });
      // Python 3.10: ('\U0001F600' * 40).encode('punycode'). The 40
      // surrogate pairs are longer than their 43 characters, so the output
      // grows when the ASCII label after them is copied.
      test('domain: a label that decodes longer than it is', () {
        final e = 'e28h${'a' * 39}', s = '\u{1F600}' * 40;
        expect(toPunycode(s), e);
        expect(fromPunycode(e), s);
        expect(fromPunycode('xn--$e.${'a' * 100}', domain: true),
            '$s.${'a' * 100}');
      });
    });

    group('invalid input', () {
      void fails(String input, String message, {bool domain = false}) {
        expect(
            () => fromPunycode(input, domain: domain),
            throwsA(isA<FormatException>()
                .having((e) => e.message, 'message', message)));
        expect(tryFromPunycode(input, domain: domain), isNull);
      }

      test('a non-ASCII character before the last delimiter', () {
        fails('ü-tda', 'Invalid character 252 at 0');
        fails('abü-', 'Invalid character 252 at 2');
      });
      test('a character that is not a digit', () {
        fails('a-!', 'Invalid character 33 at 2');
        fails('a-ü', 'Invalid character 252 at 2');
        fails('ab-c d', 'Invalid character 32 at 4');
      });
      // RFC 3492 section 6.2: the delimiter is consumed only after at least
      // one basic code point, so a leading one is read as a digit.
      test('a delimiter with nothing before it', () {
        fails('-', 'Invalid character 45 at 0');
        fails('-tda', 'Invalid character 45 at 0');
      });
      test('a number that does not end', () {
        fails('a-b', 'Incomplete input: missing digit at 3');
        fails('zz', 'Incomplete input: missing digit at 2');
      });
      test('an integer above 32 bits', () {
        for (final s in ['99999999', 'ab9999999999999']) {
          expect(_refDecode(s), isNull);
        }
        fails('99999999', 'Overflow at 7: integer above 4294967295');
        fails('ab9999999999999', 'Overflow at 11: integer above 4294967295');
      });
      test('a code point above U+10FFFF', () {
        // The reference encodes U+110000; no Unicode string holds it.
        expect(_refEncode([0x110000]), 'en32g');
        fails('en32g', 'Invalid code point at 5: above U+10FFFF');
        expect(_refDecode('9999999a')![0], greaterThan(0x10FFFF));
        fails('9999999a', 'Invalid code point at 8: above U+10FFFF');
      });
      test('a surrogate code point', () {
        expect(_refEncode([0xD800]), 'ib9b');
        fails('ib9b', 'Invalid code point 55296 at 4: a surrogate');
        expect(_refDecode('9b9b9b9b9b9b'), contains(0xD81B));
        fails('9b9b9b9b9b9b', 'Invalid code point 55323 at 4: a surrogate');
      });
      test('domain: a non-ASCII input', () {
        fails('münchen.de', 'Invalid character 252 at 1', domain: true);
        fails('xn--tda.ü', 'Invalid character 252 at 8', domain: true);
      });
      test('domain: an invalid label', () {
        fails('de.xn--a-!', 'Invalid character 33 at 9', domain: true);
        fails('xn--zz.de', 'Incomplete input: missing digit at 6',
            domain: true);
      });
      // RFC 3490 section 4.1: ToASCII adds the prefix only to labels that
      // are not ASCII, so such a label is not the output of any.
      test('domain: a label that decodes to ASCII', () {
        fails('xn--abc-.com', 'Invalid label at 0: decodes to ASCII',
            domain: true);
        fails('a.xn--', 'Invalid label at 2: decodes to ASCII', domain: true);
      });

      test('encoding: an unpaired surrogate', () {
        for (final e in {
          '\uD800': 'Unpaired surrogate 55296 at 0',
          'a\uDC00': 'Unpaired surrogate 56320 at 1',
          'a\uD800b': 'Unpaired surrogate 55296 at 1',
          'a\uDBFF': 'Unpaired surrogate 56319 at 1',
          '\uDC00\uD800': 'Unpaired surrogate 56320 at 0',
        }.entries) {
          expect(
              () => toPunycode(e.key),
              throwsA(isA<FormatException>()
                  .having((x) => x.message, 'message', e.value)));
        }
        expect(
            () => toPunycode('de.mü\uD800', domain: true),
            throwsA(isA<FormatException>().having(
                (x) => x.message, 'message', 'Unpaired surrogate 55296 at 5')));
      });
      // RFC 3492 section 6.4, with the 32-bit maxint of appendix C.
      test('encoding: a delta above 32 bits', () {
        final overflow = throwsA(isA<FormatException>().having(
            (x) => x.message, 'message', 'Overflow: delta above 4294967295'));
        // (0x10FFFF - 0x80) * 5001 is above 2^32.
        final a = '${'a' * 5000}\u{10FFFF}';
        expect(_refEncode(a.runes.toList()), isNull);
        expect(() => toPunycode(a), overflow);
        // (0xFFC80 - 0x80) * 4100 fits, but the 4099 increments do not.
        final b = '${'a' * 4099}\u{FFC80}';
        expect(_refEncode(b.runes.toList()), isNull);
        expect(() => toPunycode(b), overflow);
        // One less basic code point fits.
        final c = '${'a' * 4098}\u{FFC80}';
        expect(fromPunycode(toPunycode(c)), c);
      });
    });

    group('differential', () {
      // RFC 3492, section 5: a-z are 0 to 25 and 0-9 are 26 to 35. The first
      // delta of U+0080 + v is v, so its first digit is digit v.
      test('every digit vs the alphabet string', () {
        final s = String.fromCharCodes(List.generate(36,
            (v) => toPunycode(String.fromCharCode(0x80 + v)).codeUnitAt(0)));
        expect(s, _alphabet);
      });
      test('random input vs the RFC 3492 reference', () {
        final rng = Random();
        for (int i = 0; i < 300; ++i) {
          final cps = _mixed(rng, rng.nextInt(40));
          final want = _refEncode(cps)!;
          final s = String.fromCharCodes(cps);
          expect(toPunycode(s), want, reason: '$cps');
          expect(fromPunycode(want), s, reason: want);
          expect(_refDecode(want), cps, reason: want);
        }
      });
      test('random strings vs the RFC 3492 reference decoder', () {
        // Random digit strings: both accept or both reject, and agree when
        // they accept (the reference allows surrogates; this codec not).
        final rng = Random();
        const chars = 'abcdefghijklmnopqrstuvwxyzABZ0123456789-';
        for (int i = 0; i < 2000; ++i) {
          final s = String.fromCharCodes(List.generate(rng.nextInt(12),
              (_) => chars.codeUnitAt(rng.nextInt(chars.length))));
          final want = _refDecode(s);
          final valid = want != null &&
              want.every((c) => c <= 0x10FFFF && (c < 0xD800 || c > 0xDFFF));
          final got = tryFromPunycode(s);
          expect(got, valid ? String.fromCharCodes(want) : isNull, reason: s);
        }
      });
    });
  });
}
