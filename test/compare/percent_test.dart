// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

// Percent against outside references: other packages, dart:convert and
// dart:core, or the spec's own algorithm written out.

import 'dart:convert' as cvt;

import 'package:convertlib/convertlib.dart';
import 'package:test/test.dart';

import '../utils.dart';
import 'fuzz.dart';
import 'dart:convert';

const _unreserved =
    'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~';

// The bytes 0 to 255 as a latin1 string.
String _latin1(List<int> bytes) => String.fromCharCodes(bytes);

// `Uri.encodeQueryComponent` of any bytes, with the space as `%20`. Every `+`
// of its output is a space, since a `+` byte is written as `%2B`.
String _refStandard(List<int> bytes) =>
    Uri.encodeQueryComponent(_latin1(bytes), encoding: latin1)
        .replaceAll('+', '%20');

// The characters that [codec] writes as they are, in ASCII order.
String _kept(PercentCodec codec) => String.fromCharCodes([
      for (int c = 0; c < 256; c++)
        if (String.fromCharCodes(codec.encoder.convert([c])) ==
            String.fromCharCode(c))
          c,
    ]);

// [s] with the hexadecimal digits of its escapes in lowercase.
String _lowerEscapes(String s) =>
    s.replaceAllMapped(RegExp('%..'), (m) => m[0]!.toLowerCase());

String _sorted(String s) => String.fromCharCodes(s.codeUnits.toList()..sort());

void main() {
  group('Percent vs references, random inputs (seed=$seed)', () {
    final rng = seeded();

    // `dart:core`: with the latin1 encoding, `Uri.encodeQueryComponent`
    // writes any bytes with the characters of `PercentCodec.form`, and
    // `Uri.encodeComponent` the UTF-8 of a string with those of
    // `PercentCodec.component`.
    test('percent vs Uri.encodeQueryComponent and Uri.encodeComponent', () {
      for (int i = 0; i < rounds; ++i) {
        final b = rndBytes(rng, rng.nextInt(65));
        final latin = String.fromCharCodes(b);
        final want = Uri.encodeQueryComponent(latin, encoding: cvt.latin1);
        expect(toPercent(b, form: true), want, reason: 'round=$i input=$b');
        expect(toPercent(b), want.replaceAll('+', '%20'),
            reason: 'round=$i input=$b');
        expect(fromPercent(want, form: true), b, reason: 'round=$i');
        final s = String.fromCharCodes(rndCodePoints(rng, rng.nextInt(20)));
        final e = Uri.encodeComponent(s);
        expect(toPercent(cvt.utf8.encode(s), component: true), e,
            reason: 'round=$i input=$s');
        expect(cvt.utf8.decode(fromPercent(e)), s, reason: 'round=$i');
      }
    });
  });

  group('Percent vs references, fixed inputs', () {
    test('the characters each codec keeps', () {
      // Uri.encodeComponent and Uri.encodeQueryComponent of every byte.
      final all = List.generate(128, (i) => i);
      final component = Uri.encodeComponent(_latin1(all));
      final query = Uri.encodeQueryComponent(_latin1(all));
      String keptBy(String encoded) =>
          encoded.replaceAll(RegExp('%..'), '').replaceAll('+', '');
      expect(_kept(PercentCodec.component), keptBy(component));
      expect(_kept(PercentCodec.form), keptBy(query));
      expect(_kept(PercentCodec.standard), keptBy(query));
      expect(_kept(PercentCodec.standard), _sorted(_unreserved));
      expect(_kept(PercentCodec.component), _sorted("$_unreserved!'()*"));
      expect(_kept(PercentCodec.form), _sorted(_unreserved));
    });

    test('all bytes vs Uri.encodeQueryComponent (latin1)', () {
      final all = List.generate(256, (i) => i);
      final query = Uri.encodeQueryComponent(_latin1(all), encoding: latin1);
      expect(toPercent(all, form: true), query);
      expect(toPercent(all), _refStandard(all));
      expect(fromPercent(query, form: true), all);
      expect(fromPercent(_lowerEscapes(query), form: true), all);
    });

    test('random bytes vs Uri.*QueryComponent (latin1)', () {
      for (int i = 0; i < 200; ++i) {
        final b = randomBytes(i % 100);
        final query = Uri.encodeQueryComponent(_latin1(b), encoding: latin1);
        expect(toPercent(b, form: true), query, reason: '$b');
        expect(toPercent(b), _refStandard(b), reason: '$b');
        expect(fromPercent(query, form: true), b, reason: '$b');
        expect(fromPercent(toPercent(b)),
            Uri.decodeQueryComponent(toPercent(b), encoding: latin1).codeUnits,
            reason: '$b');
      }
    });

    test('random UTF-8 text vs Uri.encodeComponent', () {
      for (int i = 0; i < 200; ++i) {
        final s = String.fromCharCodes(randomCodePoints(i % 50));
        final b = utf8.encode(s);
        final e = Uri.encodeComponent(s);
        final q = Uri.encodeQueryComponent(s);
        expect(toPercent(b, component: true), e, reason: s);
        expect(toPercent(b, form: true), q, reason: s);
        expect(fromPercent(e), b, reason: s);
        expect(utf8.decode(fromPercent(e)), Uri.decodeComponent(e));
        expect(utf8.decode(fromPercent(q, form: true)),
            Uri.decodeQueryComponent(q));
      }
    });
  });
}
