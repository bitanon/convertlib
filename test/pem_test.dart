// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:convertlib/convertlib.dart';
import 'package:test/test.dart';

import 'fixtures/pem_vectors.dart';
import 'utils.dart';

// RFC 4648, section 10: the Base-64 of 'foobar' and of its prefixes.
const _rfc4648 = {
  '': '',
  'f': 'Zg==',
  'fo': 'Zm8=',
  'foo': 'Zm9v',
  'foob': 'Zm9vYg==',
  'fooba': 'Zm9vYmE=',
  'foobar': 'Zm9vYmFy',
};

String _block(String label, String body) =>
    '-----BEGIN $label-----\n$body-----END $label-----\n';

Uint8List _bytes(String text) => Uint8List.fromList(text.codeUnits);

Matcher _rejects(String message) =>
    throwsWith<FormatException>('FormatException: $message');

void main() {
  group('PEM encoding known answers', () {
    test('the examples of RFC 7468 and the files of OpenSSL', () {
      for (final v in pemVectors) {
        expect(v['canonical'], 'yes');
        expect(toPem(PemData(v['label']!, fromHex(v['hex']!))), v['pem'],
            reason: '${v['source']}, ${v['label']}');
      }
    });

    test('the Base-64 of RFC 4648 between the two lines', () {
      for (final e in _rfc4648.entries) {
        final body = e.value.isEmpty ? '' : '${e.value}\n';
        expect(toPem(PemData('DATA', _bytes(e.key))), _block('DATA', body));
      }
    });

    test('lines of 64 characters, and a line feed after each', () {
      // 48 bytes fill a line: one line, and no empty one after it
      for (final n in [47, 48, 49, 95, 96, 97, 480]) {
        final text = toPem(PemData('X', Uint8List(n)));
        final lines = text.split('\n');
        expect(lines.first, '-----BEGIN X-----');
        expect(lines.last, '');
        expect(lines[lines.length - 2], '-----END X-----');
        final body = lines.sublist(1, lines.length - 2);
        expect(body.length, ((n + 2) ~/ 3 * 4 + 63) ~/ 64, reason: '$n bytes');
        for (int i = 0; i < body.length - 1; i++) {
          expect(body[i].length, 64);
        }
        expect(body.last.length, inInclusiveRange(1, 64));
        expect(body.join().length, (n + 2) ~/ 3 * 4);
      }
    });

    test('no bytes, and no label', () {
      expect(toPem(PemData('X', Uint8List(0))),
          '-----BEGIN X-----\n-----END X-----\n');
      expect(toPem(PemData('', _bytes('f'))),
          '-----BEGIN -----\nZg==\n-----END -----\n');
    });

    test('the bytes given are read and left as they were', () {
      final bytes = randomBytes(100);
      final copy = Uint8List.fromList(bytes);
      final data = PemData('PRIVATE KEY', bytes);
      expect(identical(data.bytes, bytes), isTrue);
      expect(data.label, 'PRIVATE KEY');
      toPem(data);
      expect(bytes, copy);
    });
  });

  group('PEM decoding known answers', () {
    test('the examples of RFC 7468 and the files of OpenSSL', () {
      for (final v in pemVectors) {
        final data = fromPem(v['pem']!);
        expect(data.label, v['label']);
        expect(toHex(data.bytes), v['hex'],
            reason: '${v['source']}, ${v['label']}');
      }
    });

    test('with the lines of other systems', () {
      for (final v in pemVectors) {
        final text = v['pem']!;
        for (final other in [
          text.replaceAll('\n', '\r\n'),
          text.replaceAll('\n', '\r'),
          // no line end after the END line
          text.substring(0, text.length - 1),
          // all on one line
          text.replaceAll('\n', ''),
          // spaces and tabs at the ends of the lines
          text.replaceAll('\n', ' \t\n'),
          // white space around the block
          ' \t\r\n\x0b\x0c$text\x0c\x0b\n\r\t ',
        ]) {
          final data = fromPem(other);
          expect(data.label, v['label']);
          expect(toHex(data.bytes), v['hex']);
        }
      }
    });

    test('white space anywhere in the Base-64', () {
      for (final space in [' ', '\t', '\n', '\r', '\x0b', '\x0c']) {
        final body = 'Zm9vYmE='.split('').join(space);
        final text = '-----BEGIN A B-----$space$body$space-----END A B-----';
        final data = fromPem(text);
        expect(data.label, 'A B');
        expect(data.bytes, 'fooba'.codeUnits);
      }
    });

    test('the Base-64 of RFC 4648', () {
      for (final e in _rfc4648.entries) {
        final data = fromPem(_block('DATA', '${e.value}\n'));
        expect(String.fromCharCodes(data.bytes), e.key);
      }
    });

    test('a new list of bytes for every call', () {
      final text = toPem(PemData('X', _bytes('foobar')));
      final a = fromPem(text), b = fromPem(text);
      expect(identical(a.bytes, b.bytes), isFalse);
      a.bytes.fillRange(0, a.bytes.length, 0);
      expect(b.bytes, 'foobar'.codeUnits);
      expect(a.bytes.buffer.lengthInBytes, 6);
    });
  });

  group('PEM labels match the spec', () {
    // RFC 7468, section 3: labelchar is %x21-2C / %x2E-7E, and one space or
    // one "-" may stand between two of them.
    test('every printable character but the dash', () {
      final all = String.fromCharCodes([
        for (int c = 0x21; c <= 0x7E; c++)
          if (c != 0x2D) c
      ]);
      expect(all.length, 93);
      final text = toPem(PemData(all, _bytes('f')));
      expect(text, _block(all, 'Zg==\n'));
      expect(fromPem(text).label, all);
    });

    test('a space or a dash between two characters', () {
      for (final label in ['A B', 'A-B', 'A B-C D', 'X.509 CERTIFICATE', 'a']) {
        PemData(label, Uint8List(0)).validate();
        final text = toPem(PemData(label, _bytes('fo')));
        expect(text, _block(label, 'Zm8=\n'));
        final data = fromPem(text);
        expect(data.label, label);
        expect(data.bytes, 'fo'.codeUnits);
      }
    });
  });

  group('PEM round trip', () {
    test('random bytes of every length', () {
      const labels = ['', 'A', 'PRIVATE KEY', 'X-Y Z', 'CERTIFICATE REQUEST'];
      for (int n = 0; n < 200; n++) {
        final bytes = randomBytes(n);
        final label = labels[n % labels.length];
        final text = toPem(PemData(label, bytes));
        final data = fromPem(text);
        expect(data.label, label);
        expect(data.bytes, bytes, reason: '$n bytes');
        expect(toPem(data), text);
      }
    });
  });

  group('PEM paths agree', () {
    test('the functions, the constant, the classes and the Codecs value', () {
      for (int n = 0; n < 100; n += 7) {
        final data = PemData('PUBLIC KEY', randomBytes(n));
        final text = toPem(data);
        expect(pem.encode(data), text);
        expect(const PemCodec().encoder.convert(data), text);
        expect(const PemEncoder().convert(data), text);
        expect(Codecs.pem.encode(data), text);
        for (final back in [
          pem.decode(text),
          const PemCodec().decoder.convert(text),
          const PemDecoder().convert(text),
          Codecs.pem.decode(text),
        ]) {
          expect(back.label, 'PUBLIC KEY');
          expect(back.bytes, data.bytes);
        }
      }
    });

    test('tryFromPem gives what fromPem gives, or null where it throws', () {
      for (int n = 0; n < 60; n += 5) {
        final text = toPem(PemData('X509 CRL', randomBytes(n)));
        final back = tryFromPem(text)!;
        expect(back.label, 'X509 CRL');
        expect(back.bytes, fromPem(text).bytes);
        expect(tryFromPem(text.substring(1)), isNull);
        expect(tryFromPem('$text.'), isNull);
      }
      expect(tryFromPem(''), isNull);
    });

    test('the Base-64 of the body is that of Base64Codec.pem', () {
      for (final n in [0, 1, 47, 48, 49, 200]) {
        final bytes = randomBytes(n);
        final body = toBase64(bytes, codec: Base64Codec.pem);
        expect(toPem(PemData('X', bytes)),
            _block('X', body.isEmpty ? '' : '$body\n'));
      }
    });
  });

  group('PEM rejection', () {
    test('a label it may not have, on the way out', () {
      const bad = {
        ' A': 0,
        '-A': 0,
        'A ': 1,
        'A-': 1,
        'A  B': 2,
        'A--B': 2,
        'A -B': 2,
        'A- B': 2,
        ' ': 0,
        '-': 0,
        'A\nB': 1,
        'A\tB': 1,
        'A\x7fB': 1,
        'AB\u00e9': 2,
        'KEY-----': 4,
      };
      for (final e in bad.entries) {
        final data = PemData(e.key, Uint8List(3));
        expect(
          () => toPem(data),
          throwsRedactedArgument('label', 'Invalid character at ${e.value}'),
          reason: 'label ${e.key.codeUnits}',
        );
        expect(
          data.validate,
          throwsRedactedArgument('label', 'Invalid character at ${e.value}'),
        );
        expect(() => Codecs.pem.encode(data), throwsArgumentError);
      }
    });

    test('text that does not start a block', () {
      expect(() => fromPem(''), _rejects('No BEGIN line at 0'));
      expect(() => fromPem('  \n'), _rejects('No BEGIN line at 3'));
      expect(() => fromPem('Zm9v'), _rejects('No BEGIN line at 0'));
      expect(() => fromPem('----BEGIN A-----\nZm9v\n-----END A-----'),
          _rejects('No BEGIN line at 0'));
      expect(() => fromPem('-----BEGIN'), _rejects('No BEGIN line at 0'));
      expect(() => fromPem('-----begin A-----\n-----end A-----'),
          _rejects('No BEGIN line at 0'));
      // text before the block, which RFC 7468 lets a parser ignore
      expect(() => fromPem('key:\n${_block('A', 'Zm9v\n')}'),
          _rejects('No BEGIN line at 0'));
      // a byte order mark, and a space that is not ASCII
      expect(() => fromPem('\uFEFF${_block('A', '')}'),
          _rejects('No BEGIN line at 0'));
      expect(() => fromPem('\u00A0${_block('A', '')}'),
          _rejects('No BEGIN line at 0'));
    });

    test('a BEGIN line that does not end, or has a label it may not', () {
      expect(() => fromPem('-----BEGIN A'),
          _rejects('Unfinished BEGIN line at 0'));
      expect(() => fromPem('\n-----BEGIN A----\nZm9v\n'),
          _rejects('Unfinished BEGIN line at 1'));
      expect(() => fromPem('-----BEGIN  A-----\n-----END  A-----'),
          _rejects('Invalid label character at 11'));
      expect(() => fromPem('-----BEGIN A -----\n-----END A -----'),
          _rejects('Invalid label character at 12'));
      expect(() => fromPem('-----BEGIN A\nB-----\n-----END A\nB-----'),
          _rejects('Invalid label character at 12'));
      expect(() => fromPem('-----BEGIN A\u00e9-----\n-----END A\u00e9-----'),
          _rejects('Invalid label character at 12'));
    });

    test('a character outside the alphabet', () {
      for (final c
          in '!"#\$%&\'()*,.:;<>?@[\\]^_`{|}~\x00\x7f\u00e9'.split('')) {
        final text = _block('A', 'Zm${c}9v\n');
        expect(() => fromPem(text),
            _rejects('Invalid character at ${text.indexOf(c, 18)}'),
            reason: 'character ${c.codeUnits}');
      }
      // the alphabet for URLs, which fromBase64 takes
      expect(() => fromPem(_block('A', '-_8=\n')),
          _rejects('Invalid character at 18'));
      expect(() => fromPem(_block('A', 'Zm_v\n')),
          _rejects('Invalid character at 20'));
    });

    test('the header lines of the older encrypted form', () {
      final text = _block(
          'RSA PRIVATE KEY',
          'Proc-Type: 4,ENCRYPTED\n'
              'DEK-Info: AES-256-CBC,00\n\nZm9v\n');
      expect(() => fromPem(text),
          _rejects('Invalid character at ${text.indexOf('-Type')}'));
    });

    test('padding that is wrong, missing, or not at the end', () {
      String at(String body, String mark) =>
          '${_block('A', body).indexOf(mark)}';
      expect(() => fromPem(_block('A', 'Zg=\n')),
          _rejects('Invalid Base-64 before ${at('Zg=\n', '-----END')}'));
      expect(() => fromPem(_block('A', 'Zg\n')),
          _rejects('Invalid Base-64 before ${at('Zg\n', '-----END')}'));
      expect(() => fromPem(_block('A', 'Zm9vY\n')),
          _rejects('Invalid Base-64 before ${at('Zm9vY\n', '-----END')}'));
      expect(() => fromPem(_block('A', 'Z\n')),
          _rejects('Invalid Base-64 before ${at('Z\n', '-----END')}'));
      expect(() => fromPem(_block('A', 'Zg===\n')),
          _rejects('Invalid padding at ${at('Zg===\n', '=\n')}'));
      expect(() => fromPem(_block('A', '=\n')),
          _rejects('Invalid Base-64 before ${at('=\n', '-----END')}'));
      expect(() => fromPem(_block('A', '====\n')),
          _rejects('Invalid padding at ${at('====\n', '==\n')}'));
      expect(() => fromPem(_block('A', 'Zg==Zm9v\n')),
          _rejects('Invalid character at ${at('Zg==Zm9v\n', 'Zm9v')}'));
      expect(() => fromPem(_block('A', 'Zm8=Z\n')),
          _rejects('Invalid character at ${at('Zm8=Z\n', 'Z\n')}'));
      // padded to four, but with too much of it
      expect(() => fromPem(_block('A', 'Zm9v=\n')),
          _rejects('Invalid Base-64 before ${at('Zm9v=\n', '-----END')}'));
    });

    test('bits left over in the last character', () {
      // after '-----BEGIN A-----', a line feed and a line of five
      final end = _block('A', 'Zg==\n').indexOf('-----END');
      // 'Zg==' is 'f'; a last character with any of its low 4 bits set
      // has bits that are no byte
      for (final last in ['h', 'i', 'j', 'k', 'v', 'x', '/']) {
        expect(() => fromPem(_block('A', 'Z$last==\n')),
            _rejects('Invalid Base-64 before $end'),
            reason: last);
      }
      // 'Zm8=' is 'fo'
      for (final last in ['9', '+', '/', '5']) {
        expect(() => fromPem(_block('A', 'Zm$last=\n')),
            _rejects('Invalid Base-64 before $end'),
            reason: last);
      }
      expect(fromPem(_block('A', 'Zw==\n')).bytes, [0x67]);
      expect(fromPem(_block('A', 'Zm8=\n')).bytes, 'fo'.codeUnits);
      expect(fromPem(_block('A', 'Zm4=\n')).bytes, 'fn'.codeUnits);
    });

    test('no END line, or one of another label', () {
      expect(
          () => fromPem('-----BEGIN A-----\nZm9v\n'), _rejects('No END line'));
      expect(() => fromPem('-----BEGIN A-----'), _rejects('No END line'));
      expect(() => fromPem('-----BEGIN A-----\nZm9v\n-----END B-----\n'),
          _rejects('Another label in the END line at 23'));
      expect(() => fromPem('-----BEGIN A-----\nZm9v\n-----END AB-----\n'),
          _rejects('Another label in the END line at 23'));
      expect(() => fromPem('-----BEGIN AB-----\nZm9v\n-----END A-----\n'),
          _rejects('Another label in the END line at 24'));
      expect(() => fromPem('-----BEGIN A-----\nZm9v\n-----END A----'),
          _rejects('Another label in the END line at 23'));
      expect(() => fromPem('-----BEGIN A-----\nZm9v\n-----END '),
          _rejects('Another label in the END line at 23'));
      expect(() => fromPem('-----BEGIN A-----\nZm9v\n----END A-----'),
          _rejects('Invalid character at 23'));
      expect(() => fromPem('-----BEGIN A-----\nZm9v\n-----BEGIN A-----'),
          _rejects('Invalid character at 23'));
      expect(() => fromPem('-----BEGIN A-----\nZm9v\n-'),
          _rejects('Invalid character at 23'));
      // a label that ends with a dash leaves one after the line
      expect(() => fromPem('-----BEGIN A------\n-----END A------'),
          _rejects('Invalid character at 17'));
    });

    test('anything after the block', () {
      final one = _block('A', 'Zm9v\n');
      expect(() => fromPem('${one}x'),
          _rejects('Extra character at ${one.length}'));
      expect(() => fromPem('$one\n\n$one'),
          _rejects('Extra character at ${one.length + 2}'));
      expect(() => fromPem('$one\u00A0'),
          _rejects('Extra character at ${one.length}'));
      expect(() => fromPem('${one.trimRight()}-'),
          _rejects('Extra character at ${one.length - 1}'));
      expect(() => Codecs.pem.decode('${one}x'), throwsFormatException);
    });

    test('an error names a position and not the text', () {
      final secret = toPem(PemData('PRIVATE KEY', randomBytes(64)));
      final body = secret.split('\n')[1];
      for (final text in [
        secret.replaceRange(30, 31, '!'),
        '${secret}x',
        secret.replaceAll('END PRIVATE', 'END PUBLIC'),
        secret.substring(0, secret.length - 10),
      ]) {
        try {
          fromPem(text);
          fail('accepted');
        } on FormatException catch (e) {
          expect('$e', isNot(contains(body.substring(0, 8))));
          expect(e.source, isNull);
          expect('$e', isNot(contains('PRIVATE')));
        }
      }
    });
  });
}
