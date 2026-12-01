// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

// Differential tests: every property here checks convertlib against an
// expected value produced OUTSIDE this package — `dart:convert`, the
// `base_codecs`, `base32`, `convert`, `hex`, and `pointycastle` packages,
// integer arithmetic, a reference algorithm transcribed from its spec
// (BIP-173, RFC 3492), `dart:core`'s `Uri`, or an alphabet
// string from the governing spec (RFC-4648, RFC-3629, or the Wikipedia
// Base32/Base64 articles). Round-trip checks alone cannot catch a codec that
// is consistently wrong (e.g. a miscopied alphabet table); these can.

import 'dart:convert' as cvt;
import 'dart:math';
import 'dart:typed_data';

import 'package:base32/base32.dart' as b32pkg;
import 'package:base_codecs/base_codecs.dart' as bc;
import 'package:base_x/base_x.dart' as bx;
import 'package:convert/convert.dart' as cvtpkg;
import 'package:convertlib/convertlib.dart';
import 'package:hex/hex.dart' as hexpkg;
// pointycastle exposes its BigInt byte helpers only from src/.
// ignore: implementation_imports
import 'package:pointycastle/src/utils.dart' as pc;
import 'package:test/test.dart';

// Fixed seed keeps failures reproducible; bump [rounds] for deeper sweeps.
const int seed = 1;
const int rounds = 500;

final rng = Random(seed);

Uint8List rndBytes(int n) =>
    Uint8List.fromList(List.generate(n, (_) => rng.nextInt(256)));

/// Random valid code points across the full range, surrogates excluded.
List<int> rndCodePoints(int n) => List.generate(n, (_) {
      for (;;) {
        var c = rng.nextInt(0x110000);
        if (c < 0xD800 || c > 0xDFFF) return c;
      }
    });

String hexRef(List<int> b) =>
    b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();

void main() {
  group('differential (seed=$seed)', () {
    test('hex vs toRadixString', () {
      for (int i = 0; i < rounds; ++i) {
        var b = rndBytes(rng.nextInt(65));
        var expected = hexRef(b);
        expect(toHex(b), expected, reason: 'round=$i input=$b');
        expect(fromHex(expected), b, reason: 'round=$i');
      }
    });

    test('hex vs package:convert and package:hex', () {
      for (int i = 0; i < rounds; ++i) {
        var b = rndBytes(rng.nextInt(65));
        var lower = cvtpkg.hex.encode(b);
        expect(toHex(b), lower, reason: 'round=$i input=$b');
        expect(toHex(b), hexpkg.HEX.encode(b), reason: 'round=$i input=$b');
        expect(toHex(b, upper: true), lower.toUpperCase(),
            reason: 'round=$i input=$b');
        var upper = toHex(b, upper: true);
        expect(fromHex(lower), cvtpkg.hex.decode(lower), reason: 'round=$i');
        expect(fromHex(upper), cvtpkg.hex.decode(upper), reason: 'round=$i');
        expect(fromHex(upper), hexpkg.HEX.decode(upper), reason: 'round=$i');
      }
    });

    test('base64 vs dart:convert', () {
      for (int i = 0; i < rounds; ++i) {
        var b = rndBytes(rng.nextInt(65));
        expect(toBase64(b), cvt.base64.encode(b), reason: 'round=$i input=$b');
        expect(toBase64(b, url: true), cvt.base64Url.encode(b),
            reason: 'round=$i input=$b');
        expect(fromBase64(cvt.base64.encode(b)), b, reason: 'round=$i');
      }
    });

    test('base64 imap vs dart:convert', () {
      // RFC 3501: standard Base-64 with `,` for `/` and no padding.
      for (int i = 0; i < rounds; ++i) {
        var b = rndBytes(rng.nextInt(65));
        var ref = cvt.base64.encode(b).replaceAll('/', ',').replaceAll('=', '');
        expect(toBase64(b, codec: Base64Codec.imap), ref,
            reason: 'round=$i input=$b');
        expect(fromBase64(ref, codec: Base64Codec.imap), b, reason: 'round=$i');
      }
    });

    test('base32 vs base_codecs and package:base32', () {
      for (int i = 0; i < rounds; ++i) {
        var b = rndBytes(rng.nextInt(65));
        expect(toBase32(b), bc.base32RfcEncode(b), reason: 'round=$i input=$b');
        expect(toBase32(b), b32pkg.base32.encode(Uint8List.fromList(b)),
            reason: 'round=$i input=$b');
        expect(fromBase32(bc.base32RfcEncode(b)), b, reason: 'round=$i');
      }
    });

    test('base32hex vs base_codecs', () {
      for (int i = 0; i < rounds; ++i) {
        var b = rndBytes(rng.nextInt(65));
        expect(toBase32(b, codec: Base32Codec.hex), bc.base32RfcHexEncode(b),
            reason: 'round=$i input=$b');
      }
    });

    test('crockford vs base_codecs', () {
      for (int i = 0; i < rounds; ++i) {
        var b = rndBytes(rng.nextInt(65));
        expect(toBase32(b, codec: Base32Codec.crockford),
            bc.base32CrockfordEncode(b),
            reason: 'round=$i input=$b');
      }
    });

    test('base58 vs base_codecs', () {
      for (int i = 0; i < rounds; ++i) {
        var b = rndBytes(rng.nextInt(65));
        // Leading zero bytes encode as leading first characters.
        if (i.isEven) b.fillRange(0, rng.nextInt(b.length + 1), 0);
        for (final c in [
          [Base58Codec.standard, bc.base58BitcoinEncode],
          [Base58Codec.flickr, bc.base58FlickrEncode],
          [Base58Codec.ripple, bc.base58RippleEncode],
        ]) {
          var codec = c[0] as Base58Codec;
          var expected = (c[1] as String Function(Uint8List))(b);
          expect(toBase58(b, codec: codec), expected,
              reason: 'round=$i input=$b');
          expect(fromBase58(expected, codec: codec), b, reason: 'round=$i');
        }
      }
    });

    // No package implements Base-36 or Base-62; the reference is BigInt:
    // the digits of the big-endian number, after one '0' per leading zero
    // byte. For Base-36 that is BigInt.toRadixString(36) itself.
    String radixRef(Uint8List b, String alphabet) {
      int z = 0;
      while (z < b.length && b[z] == 0) {
        z++;
      }
      var v = BigInt.zero;
      for (final x in b) {
        v = (v << 8) | BigInt.from(x);
      }
      final r = BigInt.from(alphabet.length);
      final out = StringBuffer();
      final digits = <String>[];
      for (; v > BigInt.zero; v ~/= r) {
        digits.add(alphabet[(v % r).toInt()]);
      }
      out.write('0' * z);
      out.writeAll(digits.reversed);
      return out.toString();
    }

    test('base36 vs BigInt.toRadixString(36)', () {
      for (int i = 0; i < rounds; ++i) {
        var b = rndBytes(rng.nextInt(65));
        if (i.isEven) b.fillRange(0, rng.nextInt(b.length + 1), 0);
        int z = 0;
        while (z < b.length && b[z] == 0) {
          z++;
        }
        var v = BigInt.zero;
        for (final x in b) {
          v = (v << 8) | BigInt.from(x);
        }
        var expected = '0' * z + (z == b.length ? '' : v.toRadixString(36));
        expect(toBase36(b), expected, reason: 'round=$i input=$b');
        expect(toBase36(b, upper: true), expected.toUpperCase(),
            reason: 'round=$i input=$b');
        expect(fromBase36(expected), b, reason: 'round=$i');
        expect(fromBase36(expected.toUpperCase()), b, reason: 'round=$i');
      }
    });

    test('base62 vs BigInt and base_x', () {
      const standard =
          '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz';
      const lowerFirst =
          '0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ';
      for (int i = 0; i < rounds; ++i) {
        var b = rndBytes(rng.nextInt(65));
        if (i.isEven) b.fillRange(0, rng.nextInt(b.length + 1), 0);
        var e1 = radixRef(b, standard), e2 = radixRef(b, lowerFirst);
        expect(toBase62(b), e1, reason: 'round=$i input=$b');
        expect(toBase62(b, lowerFirst: true), e2, reason: 'round=$i input=$b');
        expect(fromBase62(e1), b, reason: 'round=$i');
        expect(fromBase62(e2, lowerFirst: true), b, reason: 'round=$i');
        expect(e1, bx.BaseXCodec(standard).encode(b), reason: 'round=$i');
        expect(e2, bx.BaseXCodec(lowerFirst).encode(b), reason: 'round=$i');
      }
    });

    // RFC 9285, section 4: no package implements Base-45, so the formula
    // itself, with `%` and `~/` over the alphabet string.
    test('base45 vs the RFC 9285 formula', () {
      const a = r'0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ $%*+-./:';
      for (int i = 0; i < rounds; ++i) {
        var b = rndBytes(rng.nextInt(65));
        var want = StringBuffer();
        int k;
        for (k = 0; k + 1 < b.length; k += 2) {
          final n = b[k] * 256 + b[k + 1];
          want.write('${a[n % 45]}${a[n ~/ 45 % 45]}${a[n ~/ 2025]}');
        }
        if (k < b.length) want.write('${a[b[k] % 45]}${a[b[k] ~/ 45]}');
        expect(toBase45(b), want.toString(), reason: 'round=$i input=$b');
        expect(fromBase45(want.toString()), b, reason: 'round=$i');
      }
    });

    // BIP-173, "Checksum": no package implements Bech32, so the reference
    // polymod itself, with its five conditional XORs.
    test('bech32 and bech32m vs the BIP-173 reference', () {
      const a = 'qpzry9x8gf2tvdw0s3jn54khce6mua7l';
      const g = [0x3b6a57b2, 0x26508e6d, 0x1ea119fa, 0x3d4233dd, 0x2a1462b3];
      String ref(String hrp, List<int> words, int constant) {
        int chk = 1;
        final values = [
          ...hrp.codeUnits.map((c) => c >> 5),
          0,
          ...hrp.codeUnits.map((c) => c & 31),
          ...words,
          0,
          0,
          0,
          0,
          0,
          0,
        ];
        for (final v in values) {
          final b = chk >> 25;
          chk = (chk & 0x1ffffff) << 5 ^ v;
          for (int i = 0; i < 5; i++) {
            if ((b >> i) & 1 == 1) chk ^= g[i];
          }
        }
        chk ^= constant;
        final sum = List.generate(6, (i) => (chk >> (5 * (5 - i))) & 31);
        return '${hrp}1${[...words, ...sum].map((w) => a[w]).join()}';
      }

      for (int i = 0; i < rounds; ++i) {
        final hrp = String.fromCharCodes(
                List.generate(1 + rng.nextInt(10), (_) => 33 + rng.nextInt(94)))
            .toLowerCase();
        final words = List.generate(rng.nextInt(60), (_) => rng.nextInt(32));
        final d = Bech32Data(hrp, words);
        final want = ref(hrp, words, 1), wantM = ref(hrp, words, 0x2bc830a3);
        expect(Bech32Codec.bech32.encoder.convert(d), want, reason: 'round=$i');
        expect(Bech32Codec.bech32m.encoder.convert(d), wantM,
            reason: 'round=$i');
        expect(Bech32Codec.bech32.decoder.convert(want).words, words);
        expect(Bech32Codec.bech32m.decoder.convert(wantM).words, words);
      }
    });

    // RFC 3492, appendix C: no package implements Punycode, so the
    // `punycode_encode` of the sample implementation (no case flags; the
    // inputs are too short to overflow).
    test('punycode vs the RFC 3492 sample encoder', () {
      int adapt(int delta, int numpoints, bool firsttime) {
        int k = 0;
        delta = firsttime ? delta ~/ 700 : delta ~/ 2;
        delta += delta ~/ numpoints;
        for (; delta > ((36 - 1) * 26) ~/ 2; k += 36) {
          delta ~/= 36 - 1;
        }
        return k + (36 - 1 + 1) * delta ~/ (delta + 38);
      }

      int digit(int d) => d + 22 + (d < 26 ? 75 : 0);

      String ref(List<int> input) {
        int n = 0x80, delta = 0, bias = 72, h, b, m, q, k, t;
        final out = [...input.where((c) => c < 0x80)];
        h = b = out.length;
        if (b > 0) out.add(0x2D);
        while (h < input.length) {
          m = input.where((c) => c >= n).reduce(min);
          delta += (m - n) * (h + 1);
          n = m;
          for (final c in input) {
            if (c < n) ++delta;
            if (c != n) continue;
            q = delta;
            for (k = 36;; k += 36) {
              t = k <= bias
                  ? 1
                  : k >= bias + 26
                      ? 26
                      : k - bias;
              if (q < t) break;
              out.add(digit(t + (q - t) % (36 - t)));
              q = (q - t) ~/ (36 - t);
            }
            out.add(digit(q));
            bias = adapt(delta, h + 1, h == b);
            delta = 0;
            ++h;
          }
          ++delta;
          ++n;
        }
        return String.fromCharCodes(out);
      }

      for (int i = 0; i < rounds; ++i) {
        final cps = rndCodePoints(rng.nextInt(30))
            .map((c) => rng.nextBool() ? c % 0x80 : c)
            .toList();
        final s = String.fromCharCodes(cps), want = ref(cps);
        expect(toPunycode(s), want, reason: 'round=$i input=$cps');
        expect(fromPunycode(want), s, reason: 'round=$i');
        expect(fromPunycode(want.toUpperCase()).toLowerCase(), s.toLowerCase(),
            reason: 'round=$i');
      }
    });

    // `dart:core`: with the latin1 encoding, `Uri.encodeQueryComponent`
    // writes any bytes with the characters of `PercentCodec.form`, and
    // `Uri.encodeComponent` the UTF-8 of a string with those of
    // `PercentCodec.component`.
    test('percent vs Uri.encodeQueryComponent and Uri.encodeComponent', () {
      for (int i = 0; i < rounds; ++i) {
        final b = rndBytes(rng.nextInt(65));
        final latin = String.fromCharCodes(b);
        final want = Uri.encodeQueryComponent(latin, encoding: cvt.latin1);
        expect(toPercent(b, form: true), want, reason: 'round=$i input=$b');
        expect(toPercent(b), want.replaceAll('+', '%20'),
            reason: 'round=$i input=$b');
        expect(fromPercent(want, form: true), b, reason: 'round=$i');
        final s = String.fromCharCodes(rndCodePoints(rng.nextInt(20)));
        final e = Uri.encodeComponent(s);
        expect(toPercent(cvt.utf8.encode(s), component: true), e,
            reason: 'round=$i input=$s');
        expect(cvt.utf8.decode(fromPercent(e)), s, reason: 'round=$i');
      }
    });

    test('quoted-printable vs the RFC 2045 rules, written out', () {
      // A slow model of RFC 2045, section 6.7, independent of the codec:
      // split the input into lines at CRLF (unless binary), write each byte
      // as a token, then fold the tokens into lines of at most 76
      // characters, the `=` of a soft line break included. A token that ends
      // its line may use the column of the `=`.
      String model(List<int> b, bool binary) {
        final lines = <List<int>>[[]];
        for (int k = 0; k < b.length; k++) {
          if (!binary && b[k] == 13 && k + 1 < b.length && b[k + 1] == 10) {
            lines.add([]);
            k++;
          } else {
            lines.last.add(b[k]);
          }
        }
        String esc(int x) =>
            '=${x.toRadixString(16).toUpperCase().padLeft(2, '0')}';
        final out = <String>[];
        for (final line in lines) {
          final tokens = <String>[];
          for (int k = 0; k < line.length; k++) {
            final x = line[k];
            final last = k == line.length - 1;
            if (x == 0x2E && line.length == 1) {
              tokens.add(esc(x)); // a line of a single `.`
            } else if (x > 32 && x < 127 && x != 0x3D) {
              tokens.add(String.fromCharCode(x));
            } else if ((x == 32 || x == 9) && !last) {
              tokens.add(String.fromCharCode(x));
            } else {
              tokens.add(esc(x));
            }
          }
          var current = '';
          for (int k = 0; k < tokens.length; k++) {
            final t = tokens[k];
            final fits = current.length + t.length <= 75 ||
                (k == tokens.length - 1 && current.length + t.length <= 76);
            if (!fits) {
              out.add('$current=');
              current = '';
            }
            current += t;
          }
          out.add(current);
        }
        return out.join('\r\n');
      }

      const text = [0x61, 0x20, 0x09, 0x2E, 0x3D, 0x0D, 0x0A, 0xE9];
      for (int i = 0; i < rounds; ++i) {
        final b = i.isEven
            ? rndBytes(rng.nextInt(200))
            : [
                for (int k = rng.nextInt(200); k > 0; k--)
                  text[rng.nextInt(text.length)]
              ];
        for (final binary in [false, true]) {
          final want = model(b, binary);
          expect(toQuotedPrintable(b, binary: binary), want,
              reason: 'round=$i binary=$binary input=$b');
          expect(fromQuotedPrintable(want), b, reason: 'round=$i');
        }
      }
    });

    test('multibase base8 and base10 vs bit strings and BigInt', () {
      for (int i = 0; i < rounds; ++i) {
        final b = rndBytes(rng.nextInt(40));
        final bits = b.map((x) => x.toRadixString(2).padLeft(8, '0')).join();
        final padded = bits.padRight((bits.length + 2) ~/ 3 * 3, '0');
        final octal = [
          for (int k = 0; k < padded.length; k += 3)
            int.parse(padded.substring(k, k + 3), radix: 2)
        ].join();
        int zeros = 0;
        while (zeros < b.length && b[zeros] == 0) {
          zeros++;
        }
        final rest = b.sublist(zeros);
        final decimal = '0' * zeros +
            (rest.isEmpty
                ? ''
                : BigInt.parse(hexRef(rest), radix: 16).toString());
        expect(toMultibase(b, Multibase.base8), '7$octal', reason: 'round=$i');
        expect(toMultibase(b, Multibase.base10), '9$decimal',
            reason: 'round=$i');
        expect(fromMultibase('7$octal'), b, reason: 'round=$i');
        expect(fromMultibase('9$decimal'), b, reason: 'round=$i');
      }
    });

    test('imap utf-7 vs a dart:convert model of RFC 3501', () {
      // Printable ASCII stands for itself, `&` is `&-`, and each run of
      // other code units is `&` + unpadded Base-64 of its UTF-16BE, with `,`
      // for `/`, + `-`.
      String model(String s) {
        final out = StringBuffer();
        final run = <int>[];
        void flush() {
          if (run.isEmpty) return;
          out.write('&');
          out.write(
              cvt.base64.encode(run).replaceAll('=', '').replaceAll('/', ','));
          out.write('-');
          run.clear();
        }

        for (final u in s.codeUnits) {
          if (u >= 0x20 && u <= 0x7E) {
            flush();
            out.write(u == 0x26 ? '&-' : String.fromCharCode(u));
          } else {
            run.addAll([u >> 8, u & 0xFF]);
          }
        }
        flush();
        return out.toString();
      }

      for (int i = 0; i < rounds; ++i) {
        final s = String.fromCharCodes(rndCodePoints(rng.nextInt(20)));
        final want = model(s);
        expect(toImapUtf7(s), want, reason: 'round=$i');
        expect(fromImapUtf7(want), s, reason: 'round=$i $want');
      }
    });

    test('utf16 and utf32 vs String.codeUnits and String.runes', () {
      List<int> octets(Iterable<int> units, int size, bool le) => [
            for (final u in units)
              for (int k = 0; k < size; k++)
                (u >> (8 * (le ? k : size - 1 - k))) & 0xFF
          ];
      for (int i = 0; i < rounds; ++i) {
        final s = String.fromCharCodes(rndCodePoints(rng.nextInt(30)));
        for (final le in [false, true]) {
          final u16 = octets(s.codeUnits, 2, le);
          final u32 = octets(s.runes, 4, le);
          expect(toUtf16(s, littleEndian: le), u16, reason: 'round=$i $s');
          expect(toUtf32(s, littleEndian: le), u32, reason: 'round=$i $s');
          expect(fromUtf16(u16, littleEndian: le), s, reason: 'round=$i');
          expect(fromUtf32(u32, littleEndian: le), s, reason: 'round=$i');
        }
      }
    });

    test('base85 z85 and ipv6 vs base_codecs', () {
      for (int i = 0; i < rounds; ++i) {
        var b = rndBytes(rng.nextInt(17) * 4);
        var want = bc.base85ZEncode(b);
        expect(toBase85(b, codec: Base85Codec.z85), want,
            reason: 'round=$i input=$b');
        expect(fromBase85(want, codec: Base85Codec.z85), b, reason: 'round=$i');
        b = rndBytes(16);
        want = bc.base85IPv6Encode(b);
        expect(toBase85(b, codec: Base85Codec.ipv6), want,
            reason: 'round=$i input=$b');
        expect(fromBase85(want, codec: Base85Codec.ipv6), b,
            reason: 'round=$i');
      }
    });

    test('utf8 vs dart:convert over the full code-point range', () {
      for (int i = 0; i < rounds; ++i) {
        var s = String.fromCharCodes(rndCodePoints(rng.nextInt(33)));
        // `utf8.encode` returns `List<int>` on Dart 2.19 (only `Uint8List` on
        // Dart 3+); wrap it so `fromUtf8`, which takes a `Uint8List`, compiles
        // on the 2.19 CI as well.
        var ref = Uint8List.fromList(cvt.utf8.encode(s));
        expect(toUtf8(s), ref, reason: 'round=$i cps=${s.runes}');
        expect(fromUtf8(ref), s, reason: 'round=$i cps=${s.runes}');
      }
    });

    test('utf8 decoder agrees with dart:convert on random bytes', () {
      for (int i = 0; i < rounds; ++i) {
        var b = rndBytes(rng.nextInt(17));
        String? ref;
        try {
          ref = cvt.utf8.decode(b); // allowMalformed: false
        } on FormatException {
          ref = null;
        }
        if (ref != null) {
          expect(fromUtf8(b), ref, reason: 'round=$i input=$b');
        } else {
          expect(
            () => fromUtf8(b),
            throwsFormatException,
            reason: 'round=$i input=$b',
          );
        }
      }
    });

    test('bigint vs BigInt.parse on hex', () {
      for (int i = 0; i < rounds; ++i) {
        var b = rndBytes(1 + rng.nextInt(64));
        var expected = BigInt.parse(hexRef(b), radix: 16);
        expect(toBigInt(b, msbFirst: true), expected,
            reason: 'round=$i input=$b');
        expect(toBigInt(b.reversed.toList()), expected,
            reason: 'round=$i input=$b');
      }
    });

    test('bigint vs pointycastle', () {
      for (int i = 0; i < rounds; ++i) {
        var b = rndBytes(1 + rng.nextInt(64));
        var expected = pc.decodeBigIntWithSign(1, b);
        expect(toBigInt(b, msbFirst: true), expected,
            reason: 'round=$i input=$b');
        expect(fromBigInt(expected, msbFirst: true),
            pc.encodeBigIntAsUnsigned(expected),
            reason: 'round=$i value=$expected');
      }
    });
  });

  group('alphabet strings match the governing spec', () {
    // Encoding each word value once yields the alphabet in order. Expected
    // strings: RFC-4648 for standard/hex variants; Wikipedia "Base32" for
    // crockford, geohash, z-base-32, word-safe; RFC-4648, the OpenBSD
    // bcrypt alphabet, and RFC-3501 (imap) for Base64. Keep these in sync with README.md.
    String alpha32(Base32Codec c) => String.fromCharCodes(
        List.generate(32, (v) => c.encoder.convert([v << 3])[0]));
    String alpha64(Base64Codec c) => String.fromCharCodes(
        List.generate(64, (v) => c.encoder.convert([v << 2])[0]));

    test('base32 standard', () {
      expect(alpha32(Base32Codec.standard), 'ABCDEFGHIJKLMNOPQRSTUVWXYZ234567');
    });
    test('base32 lowercase', () {
      expect(
          alpha32(Base32Codec.lowercase), 'abcdefghijklmnopqrstuvwxyz234567');
    });
    test('base32 hex', () {
      expect(alpha32(Base32Codec.hex), '0123456789ABCDEFGHIJKLMNOPQRSTUV');
    });
    test('base32 hexLower', () {
      expect(alpha32(Base32Codec.hexLower), '0123456789abcdefghijklmnopqrstuv');
    });
    test('base32 crockford', () {
      expect(
          alpha32(Base32Codec.crockford), '0123456789ABCDEFGHJKMNPQRSTVWXYZ');
    });
    test('base32 geohash', () {
      expect(alpha32(Base32Codec.geohash), '0123456789bcdefghjkmnpqrstuvwxyz');
    });
    test('base32 z-base-32', () {
      expect(alpha32(Base32Codec.z), 'ybndrfg8ejkmcpqxot1uwisza345h769');
    });
    test('base32 word-safe', () {
      expect(alpha32(Base32Codec.wordSafe), '23456789CFGHJMPQRVWXcfghjmpqrvwx');
    });
    test('base64 standard', () {
      expect(
          alpha64(Base64Codec.standard),
          'ABCDEFGHIJKLMNOPQRSTUVWXYZ'
          'abcdefghijklmnopqrstuvwxyz0123456789+/');
    });
    test('base64 urlSafe', () {
      expect(
          alpha64(Base64Codec.urlSafe),
          'ABCDEFGHIJKLMNOPQRSTUVWXYZ'
          'abcdefghijklmnopqrstuvwxyz0123456789-_');
    });
    test('base64 bcrypt', () {
      expect(
          alpha64(Base64Codec.bcrypt),
          './ABCDEFGHIJKLMNOPQRSTUVWXYZ'
          'abcdefghijklmnopqrstuvwxyz0123456789');
    });
    test('base64 imap', () {
      expect(
          alpha64(Base64Codec.imap),
          'ABCDEFGHIJKLMNOPQRSTUVWXYZ'
          'abcdefghijklmnopqrstuvwxyz0123456789+,');
    });
    test('base64 mime and pem', () {
      for (final c in [Base64Codec.mime, Base64Codec.pem]) {
        expect(
            alpha64(c),
            'ABCDEFGHIJKLMNOPQRSTUVWXYZ'
            'abcdefghijklmnopqrstuvwxyz0123456789+/');
      }
    });

    // A single byte below 58 encodes to the one digit of that value.
    // Expected strings: draft-msporny-base58-03 for Bitcoin, Wikipedia
    // "Binary-to-text encoding" for Flickr, and the XRP Ledger documentation
    // for Ripple.
    String alpha58(Base58Codec c) => String.fromCharCodes(
        List.generate(58, (v) => c.encoder.convert([v])[0]));

    // The last character of the group 85^4 + v is digit v; the group is never
    // zero, so Ascii85 does not shorten it to `z`. Expected strings: the
    // Wikipedia "Ascii85" page, ZeroMQ RFC 32, and RFC 1924.
    String alpha85(Base85Codec c) =>
        String.fromCharCodes(List.generate(85, (v) {
          final n = 52200625 + v; // 85^4 + v
          final group = [n ~/ 0x1000000, n ~/ 0x10000, n ~/ 0x100, n]
              .map((x) => x & 0xFF)
              .toList();
          return c.encoder.convert(group)[4];
        }));

    test('base85 ascii85', () {
      expect(alpha85(Base85Codec.standard),
          String.fromCharCodes(List.generate(85, (i) => 33 + i)));
    });
    test('base85 z85', () {
      expect(alpha85(Base85Codec.z85),
          r'0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ.-:+=^!/*?&<>()[]{}@%$#');
    });
    test('base85 git (RFC 1924 alphabet)', () {
      expect(alpha85(Base85Codec.git),
          r'0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz!#$%&()*+-;<=>?@^_`{|}~');
    });

    // A single byte v below 45 encodes to digit v, then `0`. Expected string:
    // RFC 9285, section 4.2.
    test('base45', () {
      expect(
          String.fromCharCodes(List.generate(
              45, (v) => Base45Codec.standard.encoder.convert([v])[0])),
          r'0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ $%*+-./:');
    });

    // The data part of the words 0 to 31 is the alphabet. Expected string:
    // BIP-173, "Bech32".
    test('bech32', () {
      final s = Bech32Codec.bech32.encoder
          .convert(Bech32Data('a', List.generate(32, (i) => i)));
      expect(s.substring(2, 34), 'qpzry9x8gf2tvdw0s3jn54khce6mua7l');
    });

    // The first delta of U+0080 + v is v, so its first digit is digit v.
    // Expected string: RFC 3492, section 5.
    test('punycode', () {
      final s = String.fromCharCodes(List.generate(
          36, (v) => toPunycode(String.fromCharCode(0x80 + v)).codeUnitAt(0)));
      expect(s, 'abcdefghijklmnopqrstuvwxyz0123456789');
    });

    // The bytes each codec writes as they are. Expected strings: RFC 3986,
    // section 2.3, and `Uri.encodeComponent`, in ASCII order.
    String keptBy(PercentCodec codec) => String.fromCharCodes([
          for (int c = 0; c < 256; c++)
            if (String.fromCharCodes(codec.encoder.convert([c])) ==
                String.fromCharCode(c))
              c,
        ]);
    test('percent standard and form (RFC 3986 unreserved)', () {
      const want =
          '-.0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ_abcdefghijklmnopqrstuvwxyz~';
      expect(keptBy(PercentCodec.standard), want);
      expect(keptBy(PercentCodec.form), want);
    });
    // The bytes each quoted-printable codec writes as they are, followed by
    // `a`, so a space is inside a line and `.` is not a line of its own.
    // Expected strings: RFC 2045, section 6.7, rules (2) and (3), and
    // RFC 2047, section 5 (3), in ASCII order.
    String keptByQP(QuotedPrintableCodec codec) => String.fromCharCodes([
          for (int c = 0; c < 256; c++)
            if (String.fromCharCodes(codec.encoder.convert([c, 0x61])) ==
                String.fromCharCodes([c, 0x61]))
              c,
        ]);
    test('quoted-printable standard and binary', () {
      const want = '\t '
          r"""!"#$%&'()*+,-./0123456789:;<>?@ABCDEFGHIJKLMNOPQRSTUVWXYZ"""
          r"""[\]^_`abcdefghijklmnopqrstuvwxyz{|}~""";
      expect(keptByQP(QuotedPrintableCodec.standard), want);
      expect(keptByQP(QuotedPrintableCodec.binary), want);
    });
    test('quoted-printable header', () {
      expect(keptByQP(QuotedPrintableCodec.header),
          '!*+-/0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz');
    });
    test('percent component', () {
      expect(keptBy(PercentCodec.component),
          "!'()*-.0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ_abcdefghijklmnopqrstuvwxyz~");
    });

    test('base58 bitcoin', () {
      expect(alpha58(Base58Codec.standard),
          '123456789ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz');
    });
    test('base58 flickr', () {
      expect(alpha58(Base58Codec.flickr),
          '123456789abcdefghijkmnopqrstuvwxyzABCDEFGHJKLMNPQRSTUVWXYZ');
    });
    test('base58 ripple', () {
      expect(alpha58(Base58Codec.ripple),
          'rpshnaf39wBUDNEGHJKLM4PQRST7VWXYZ2bcdeCg65jkm8oFqi1tuvAxyz');
    });

    // A single byte below the radix encodes to the one digit of that value.
    // Expected strings: Wikipedia "Base36" and "Base62".
    String alphaOf(RadixEncoder e, int radix) =>
        String.fromCharCodes(List.generate(radix, (v) => e.convert([v])[0]));

    test('base36 lowercase', () {
      expect(alphaOf(Base36Codec.standard.encoder, 36),
          '0123456789abcdefghijklmnopqrstuvwxyz');
    });
    test('base36 uppercase', () {
      expect(alphaOf(Base36Codec.upper.encoder, 36),
          '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ');
    });
    test('base62 standard', () {
      expect(alphaOf(Base62Codec.standard.encoder, 62),
          '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz');
    });
    test('base62 lower-first', () {
      expect(alphaOf(Base62Codec.lowerFirst.encoder, 62),
          '0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ');
    });
  });

  group('word-safe base32 known answers', () {
    // Regression: the word-safe tables used to be a copy of z-base-32.
    // Vectors generated by mapping RFC-4648 base32 output through the
    // word-safe alphabet from Wikipedia "Base32" (word-safe[i] = value i).
    test('empty', () {
      expect(toBase32([], codec: Base32Codec.wordSafe), '');
    });
    test('single zero byte', () {
      // 0x00 -> values [0, 0] -> "22", padded to 8 chars
      expect(toBase32([0], codec: Base32Codec.wordSafe), '22======');
      expect(fromBase32('22======', codec: Base32Codec.wordSafe), [0]);
    });
    test('0xFF', () {
      // 0xFF -> values [31, 28] -> "xr", padded to 8 chars
      expect(toBase32([0xFF], codec: Base32Codec.wordSafe), 'xr======');
      expect(fromBase32('xr======', codec: Base32Codec.wordSafe), [0xFF]);
    });
  });
}
