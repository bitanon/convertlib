// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

// Quoted-printable against outside references: other packages, dart:convert and
// dart:core, or the spec's own algorithm written out.

import 'dart:convert' as cvt;

import 'package:convertlib/convertlib.dart';
import 'package:test/test.dart';

import 'fuzz.dart';

const _crlf = '\r\n';

/// Checks the rules of RFC 2045, section 6.7, on the [encoded] output of
/// [QuotedPrintableCodec.standard] or [QuotedPrintableCodec.binary].
void expectRfc2045(String encoded, {String reason = ''}) {
  final lines = encoded.split(_crlf);
  for (int i = 0; i < lines.length; i++) {
    final line = lines[i];
    final at = '$reason, line $i: ${cvt.jsonEncode(line)}';
    // (5) lines are at most 76 characters, the soft break `=` included
    expect(line.length, lessThanOrEqualTo(76), reason: at);
    // only printable ASCII, space and tab; no bare CR or LF
    for (final c in line.codeUnits) {
      expect(c == 0x09 || (c >= 0x20 && c <= 0x7E), isTrue, reason: at);
    }
    // (3) no space or tab at the end of a line
    if (line.isNotEmpty) {
      expect(line.endsWith(' ') || line.endsWith('\t'), isFalse, reason: at);
    }
    // every `=` starts an escape of 2 uppercase hexadecimal digits, or is
    // the soft line break at the end
    final escapes = RegExp(r'=([0-9A-F]{2})?').allMatches(line);
    for (final m in escapes) {
      if (m.group(1) == null) {
        expect(m.end, line.length, reason: at);
      }
    }
  }
}

/// A slow model of RFC 2045, section 6.7, independent of the codec: split
/// the input into lines at CRLF (unless [binary]), write each byte as a
/// token, then fold the tokens into lines of at most 76 characters, the `=`
/// of a soft line break included. A token that ends its line may use the
/// column of the `=`.
String rfc2045Model(List<int> b, bool binary) {
  final lines = <List<int>>[[]];
  for (int k = 0; k < b.length; k++) {
    if (!binary && b[k] == 13 && k + 1 < b.length && b[k + 1] == 10) {
      lines.add([]);
      k++;
    } else {
      lines.last.add(b[k]);
    }
  }
  String esc(int x) => '=${x.toRadixString(16).toUpperCase().padLeft(2, '0')}';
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

void main() {
  group('Quoted-printable vs references, random inputs (seed=$seed)', () {
    final rng = seeded();

    test('quoted-printable vs the RFC 2045 rules, written out', () {
      const text = [0x61, 0x20, 0x09, 0x2E, 0x3D, 0x0D, 0x0A, 0xE9];
      for (int i = 0; i < rounds; ++i) {
        final b = i.isEven
            ? rndBytes(rng, rng.nextInt(200))
            : [
                for (int k = rng.nextInt(200); k > 0; k--)
                  text[rng.nextInt(text.length)]
              ];
        for (final binary in [false, true]) {
          final want = rfc2045Model(b, binary);
          expect(toQuotedPrintable(b, binary: binary), want,
              reason: 'round=$i binary=$binary input=$b');
          expect(fromQuotedPrintable(want), b, reason: 'round=$i');
        }
      }
    });
  });

  group('Quoted-printable vs references, fixed inputs', () {
    test('standard decodes like dart:convert UTF-8 text survives', () {
      const text = 'Grüße, ½ — “quoted” = printable…\r\n'
          'The second line has a trailing space \r\n.\r\n';
      final encoded = toQuotedPrintable(cvt.utf8.encode(text));
      expectRfc2045(encoded);
      expect(cvt.utf8.decode(fromQuotedPrintable(encoded)), text);
    });

    test('every byte escaped, 0 to 200 bytes', () {
      // 25 escapes fill a line, so all-escaped input has a soft line break
      // every 25 bytes: lengths 51 to 72 and 126 to 145 overflowed the
      // output buffer with a RangeError.
      for (int n = 0; n <= 200; n++) {
        final b = List.filled(n, 0xE9);
        for (final binary in [false, true]) {
          expect(toQuotedPrintable(b, binary: binary), rfc2045Model(b, binary),
              reason: 'length $n, binary $binary');
        }
      }
    });

    test('chunked, escapes after a chunk that ends a line', () {
      // The second chunk starts at column 75, so its first escape begins a
      // new line: 52 to 71 and 127 to 144 escapes overflowed the buffer.
      const codec = QuotedPrintableCodec.standard;
      final head = List.filled(75, 0x61);
      for (int n = 0; n <= 200; n++) {
        final b = List.filled(n, 0xE9);
        final out = _Collect();
        codec.encoder.startChunkedConversion(out)
          ..add(head)
          ..add(b)
          ..close();
        expect(String.fromCharCodes(out.data), rfc2045Model(head + b, false),
            reason: '$n escapes');
      }
    });
  });
}

/// Collects the output of a chunked conversion.
class _Collect implements Sink<Iterable<int>> {
  final List<int> data = [];

  @override
  void add(Iterable<int> chunk) => data.addAll(chunk);

  @override
  void close() {}
}
