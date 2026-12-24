// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'package:convertlib/convertlib.dart';
import 'package:test/test.dart';

import 'fixtures/nfc_vectors.dart';

const _parts = {
  'specific cases': nfcPart0,
  'character by character': nfcPart1,
  'canonical order': nfcPart2,
  'PRI #29': nfcPart3,
  'canonical closures': nfcPart4,
  'chained primary composites': nfcPart5,
};

/// The five columns of a line: source, NFC, NFD, NFKC and NFKD. The fixture
/// says which ones it leaves out.
List<String> _columns(String line) {
  final c = [
    for (final column in line.split(';'))
      String.fromCharCodes([
        for (final x in column.split(' ')) int.parse(x, radix: 16),
      ]),
  ];
  if (c.length == 2) c.add(c[1]);
  if (c.length == 3) c.addAll([c[1], c[2]]);
  return c;
}

Iterable<String> _lines(String part) => part.trim().split('\n');

void main() {
  group('NFC known answers', () {
    // The conformance rules at the top of NormalizationTest.txt.
    _parts.forEach((name, part) {
      test('Unicode test, $name', () {
        for (final line in _lines(part)) {
          final [source, nfc, nfd, nfkc, nfkd] = _columns(line);
          expect(toNfc(source), nfc, reason: line);
          expect(toNfc(nfc), nfc, reason: line);
          expect(toNfc(nfd), nfc, reason: line);
          expect(toNfc(nfkc), nfkc, reason: line);
          expect(toNfc(nfkd), nfkc, reason: line);
        }
      });
    });

    test('Unicode test, every line in one text', () {
      // No mark forms a character with "q", so it keeps the lines apart, and
      // each has to come out as it does alone.
      final source = StringBuffer(), nfc = StringBuffer();
      for (final line in _parts.values.expand(_lines)) {
        final c = _columns(line);
        source.write('q${c[2]}q${c[0]}');
        nfc.write('q${c[1]}q${c[1]}');
      }
      expect(toNfc('$source') == '$nfc', isTrue);
    });
    // "For every code point X assigned in this version of Unicode that is not
    // specifically listed in Part 1": X stays as it is.
    test('Unicode test, every other character stays', () {
      final listed = {
        for (final line in _lines(nfcPart1))
          int.parse(line.split(';').first, radix: 16),
      };
      for (int x = 0; x <= 0x10FFFF; x++) {
        if (listed.contains(x)) continue;
        final text = String.fromCharCode(x);
        if (toNfc(text) != text) {
          fail('U+${x.toRadixString(16)} became ${toNfc(text).runes}');
        }
      }
      expect(listed.length, 2081);
    });

    // The Unicode Standard, section 3.12: syllables are in the order of their
    // leading consonant, vowel and trailing consonant.
    test('every Hangul syllable', () {
      int syllable = 0xAC00;
      for (int l = 0x1100; l <= 0x1112; l++) {
        for (int v = 0x1161; v <= 0x1175; v++) {
          final open = String.fromCharCode(syllable);
          expect(toNfc(String.fromCharCodes([l, v])), open);
          for (int t = 0x11A8; t <= 0x11C2; t++) {
            final closed = String.fromCharCode(++syllable);
            expect(toNfc(String.fromCharCodes([l, v, t])), closed);
            expect(toNfc('$open${String.fromCharCode(t)}'), closed);
          }
          syllable++;
        }
      }
      expect(syllable, 0xD7A4);
    });

    // UAX #15, figures 3 to 5.
    test('examples of UAX #15', () {
      expect(toNfc('\u212B'), '\u00C5');
      expect(toNfc('\u2126'), '\u03A9');
      expect(toNfc('A\u030A'), '\u00C5');
      expect(toNfc('o\u0302'), '\u00F4');
      expect(toNfc('\u1E9B\u0323'), '\u1E9B\u0323');
      expect(toNfc('\u017F\u0323\u0307'), '\u1E9B\u0323');
      expect(toNfc('\uFB01'), '\uFB01');
      expect(toNfc('2\u2075'), '2\u2075');
    });
  });

  group('NFC paths agree', () {
    test('most text in NFC comes back without a copy', () {
      for (final text in [
        '',
        'plain ASCII',
        'Gr\u00FC\u00DFe',
        '\u041F\u0440\u0438\u0432\u0435\u0442',
        '\u4E16\u754C',
        '\uD55C\uAE00',
        '\u{1F389}',
        'x\u05B7\u0316', // marks in order
        'x\u0316\u0317', // marks of one class
        'x\u0316a\u05B7', // each letter starts anew
        'x\u0316\u4E16\u05B7',
        '\u05D0\u05B7', // a mark without pairs
      ]) {
        expect(identical(toNfc(text), text), isTrue, reason: text);
      }
    });
    test('what follows or precedes a segment does not matter', () {
      const segment = 'e\u0301\u0316', nfc = '\u00E9\u0316';
      expect(toNfc('e\u0316\u0301'), nfc);
      for (final other in [
        '',
        'a',
        '\u00E9',
        '\u4E16',
        '\uAC00',
        '\u{1F389}'
      ]) {
        expect(toNfc('$other$segment'), '$other$nfc');
        expect(toNfc('$segment$other'), '$nfc$other');
        expect(toNfc('$other$segment$other$segment'), '$other$nfc$other$nfc');
      }
    });
  });

  group('NFC rare branches', () {
    test('an unpaired surrogate stays', () {
      for (final x in ['\uD800', '\uDBFF', '\uDC00', '\uDFFF']) {
        expect(toNfc(x), x);
        expect(toNfc('${x}e\u0301$x'), '$x\u00E9$x');
        expect(toNfc('e\u0301${x}a'), '\u00E9${x}a');
      }
      expect(toNfc('e\u0301\uDC00\uD800'), '\u00E9\uDC00\uD800');
    });
    test('a text that starts with marks', () {
      expect(toNfc('\u0301'), '\u0301');
      expect(toNfc('\u0301\u0316e'), '\u0316\u0301e');
      expect(toNfc('\u0301e\u0301'), '\u0301\u00E9');
    });
    test('the output can be three times as long', () {
      // U+1D160 and U+FB2C never stay in NFC, and have three parts.
      const note = '\u{1D160}', noteParts = '\u{1D158}\u{1D165}\u{1D16E}';
      const shin = '\uFB2C', shinParts = '\u05E9\u05BC\u05C1';
      expect(toNfc(note * 1000), noteParts * 1000);
      expect(toNfc(shin * 1000), shinParts * 1000);
      expect(toNfc('a${shin * 1000}${'b' * 5000}'),
          'a${shinParts * 1000}${'b' * 5000}');
    });
    // Around the 32 marks where sorting changes, and far beyond: comparing
    // each mark with all others would take minutes here.
    for (final n in [31, 32, 33, 34, 1000, 200000]) {
      test('$n marks on one letter', () {
        // Classes 230, 220 and 202. Marks of one class keep their order.
        const above = ['\u0301', '\u0308'], below = ['\u0316', '\u0323'];
        const cedilla = '\u0327';
        final marks = [
          for (int i = 0; i < n; i++)
            i % 3 == 0
                ? above[i % 2]
                : i % 3 == 1
                    ? below[i % 2]
                    : cedilla
        ];
        final sorted = [
          ...marks.where((x) => x == cedilla),
          ...marks.where(below.contains),
          ...marks.where(above.contains),
        ];
        expect(toNfc('q${marks.join()}'), 'q${sorted.join()}');
      });
    }
    test('the parts of Hangul syllables that do not fit', () {
      // Two vowels, a trailing consonant after a closed syllable or another
      // letter, an old consonant, and a mark between the parts.
      expect(toNfc('\u1100\u1161\u1161'), '\uAC00\u1161');
      expect(toNfc('\uAC01\u11A8'), '\uAC01\u11A8');
      expect(toNfc('a\u11A8'), 'a\u11A8');
      expect(toNfc('a\u1161'), 'a\u1161');
      expect(toNfc('\u1113\u1161'), '\u1113\u1161');
      expect(toNfc('\uAC00\u11A7'), '\uAC00\u11A7');
      expect(toNfc('\uAC00\u0301\u11A8'), '\uAC00\u0301\u11A8');
    });
    test('pairs above U+FFFF', () {
      // U+105D2 with U+0307, whose low 16 bits name a Hebrew letter: that one
      // forms no pair.
      expect(toNfc('\u{105D2}\u0307'), '\u{105C9}');
      expect(toNfc('\u05D2\u0307'), '\u05D2\u0307');
      expect(toNfc('\u05DA\u0307'), '\u05DA\u0307');
      expect(toNfc('\u{11131}\u{11127}'), '\u{1112E}');
      expect(toNfc('\u{205D2}\u0307'), '\u{205D2}\u0307');
    });
  });
}
