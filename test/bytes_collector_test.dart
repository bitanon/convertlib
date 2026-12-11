// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:convert' as cvt;
import 'dart:typed_data';

import 'package:convertlib/convertlib.dart';
import 'package:test/test.dart';

import 'utils.dart';

class TestCollector extends ByteCollector {
  @override
  final Uint8List bytes;

  const TestCollector(this.bytes);
}

/// [Iterable<int>] that is not a [List] (exercises `isEqual` Iterable branch).
class _BytesIterable extends Iterable<int> {
  final List<int> _data;
  const _BytesIterable(this._data);

  @override
  Iterator<int> get iterator => _data.iterator;
}

void main() {
  group('ByteCollector', () {
    test('length and bytes reference', () {
      final u8 = Uint8List.fromList([1, 2, 3]);
      final c = TestCollector(u8);
      expect(c.length, 3);
      expect(c.bytes, same(u8));
      // `Uint8List.buffer` may not return identical [ByteBuffer] wrappers across
      // reads; value is still the same backing store as `c.bytes.buffer`.
      expect(c.buffer.lengthInBytes, u8.buffer.lengthInBytes);
    });

    test('toString matches hex()', () {
      final c = TestCollector(Uint8List.fromList([0xab, 0xcd]));
      expect(c.toString(), c.hex());
      expect(c.hex(), 'abcd');
      expect(c.hex(true), 'ABCD');
    });

    test('binary octal base32 base64', () {
      final c = TestCollector(Uint8List.fromList([0xff]));
      expect(c.binary(), '11111111');
      expect(c.octal(), '377');
      expect(c.base32(upper: true, padding: false), '74');
      expect(c.base32(upper: false, padding: true), '74======');
      expect(c.base64(), '/w==');
      expect(c.base64(padding: false), '/w');
      expect(c.base64(urlSafe: true, padding: false), '_w');
    });

    test('base32 codec: RFC 4648 base32hex "foobar"', () {
      final c = TestCollector(Uint8List.fromList('foobar'.codeUnits));
      expect(c.base32(codec: Base32Codec.hex), 'CPNMUOJ1E8======');
      expect(c.base32(codec: Base32Codec.hex, padding: false), 'CPNMUOJ1E8');
      // the codec overrides upper
      expect(
          c.base32(codec: Base32Codec.hex, upper: false), 'CPNMUOJ1E8======');
      // Crockford: 0xff = 11111 111(00) = 31, 28
      final ff = TestCollector(Uint8List.fromList([0xff]));
      expect(ff.base32(codec: Base32Codec.crockford), 'ZW');
    });

    test('base64 codec: "foobar" in the bcrypt alphabet', () {
      // RFC 4648 "Zm9vYmFy" is indices 25 38 61 47 24 38 5 50, which are
      // X k 7 t W k D w in ./A-Za-z0-9
      final c = TestCollector(Uint8List.fromList('foobar'.codeUnits));
      expect(c.base64(), 'Zm9vYmFy');
      expect(c.base64(codec: Base64Codec.bcrypt), 'Xk7tWkDw');
      expect(c.base64(codec: Base64Codec.bcrypt, urlSafe: true), 'Xk7tWkDw');
      final f = TestCollector(Uint8List.fromList('f'.codeUnits));
      expect(f.base64(codec: Base64Codec.urlSafe), 'Zg==');
      expect(f.base64(codec: Base64Codec.urlSafe, padding: false), 'Zg');
    });

    test('multibase spec "yes mani !"', () {
      // github.com/multiformats/multibase, tests/basic.csv
      final c = TestCollector(Uint8List.fromList('yes mani !'.codeUnits));
      expect(c.multibase(), 'z7paNL19xttacUY');
      expect(c.multibase(Multibase.base58Btc), 'z7paNL19xttacUY');
      expect(c.multibase(Multibase.base16), 'f796573206d616e692021');
      expect(c.multibase(Multibase.base32), 'bpfsxgidnmfxgsibb');
      expect(c.multibase(Multibase.base64), 'meWVzIG1hbmkgIQ');
    });

    test('base36 vs BigInt.toRadixString', () {
      final c = TestCollector(Uint8List.fromList([0xab, 0xcd, 0xef]));
      final ref = BigInt.parse('abcdef', radix: 16).toRadixString(36);
      expect(c.base36(), ref);
      expect(c.base36(upper: true), ref.toUpperCase());
    });

    test('base36 writes a leading zero byte as 0', () {
      final c = TestCollector(Uint8List.fromList([0, 0xff]));
      expect(c.base36(), '073');
    });

    test('base45 RFC 9285 "AB" => BB8', () {
      expect(TestCollector(Uint8List.fromList('AB'.codeUnits)).base45(), 'BB8');
    });

    test('base58 draft-msporny-base58 known answers', () {
      final hello = TestCollector(Uint8List.fromList('Hello World!'.codeUnits));
      expect(hello.base58(), '2NEpo7TZRRrLZSi2U');
      final zeros =
          TestCollector(Uint8List.fromList([0, 0, 0x28, 0x7f, 0xb4, 0xcd]));
      expect(zeros.base58(), '11233QC4');
    });

    test('base58 codec', () {
      final c = TestCollector(Uint8List.fromList([0x39]));
      // A byte below 58 is the one digit of that value: 57 is the last.
      expect(c.base58(codec: Base58Codec.flickr), 'Z');
      expect(c.base58(codec: Base58Codec.ripple), 'z');
    });

    test('base62 0xabcd = 43981 = 11*62^2 + 27*62 + 23', () {
      final c = TestCollector(Uint8List.fromList([0xab, 0xcd]));
      expect(c.base62(), 'BRN');
      expect(c.base62(lowerFirst: true), 'brn');
    });

    test('base85 Ascii85 "Man " => 9jqo^ (Wikipedia)', () {
      expect(TestCollector(Uint8List.fromList('Man '.codeUnits)).base85(),
          '9jqo^');
    });

    test('base85 Z85 spec "HelloWorld"', () {
      final c = TestCollector(
          Uint8List.fromList([0x86, 0x4F, 0xD2, 0x6F, 0xB5, 0x59, 0xF7, 0x5B]));
      expect(c.base85(codec: Base85Codec.z85), 'HelloWorld');
    });

    test('base85 Z85 rejects a length not a multiple of 4', () {
      final c = TestCollector(Uint8List.fromList([1, 2, 3]));
      expect(
          () => c.base85(codec: Base85Codec.z85),
          throwsWith<FormatException>(
              'FormatException: Invalid length 3: not a multiple of 4'));
    });

    test('bech32 NIP-19 npub known answer', () {
      final key = Uint8List.fromList(List.generate(
          32,
          (i) => int.parse(
              '7e7e9c42a91bfef19fa929e5fda1b72e0ebc1a4c1141673e2794234d86addf4e'
                  .substring(2 * i, 2 * i + 2),
              radix: 16)));
      expect(
        TestCollector(key).bech32('npub'),
        'npub10elfcs4fr0l0r8af98jlmgdh9c8tcxjvz9qkw038js35mp4dma8qzvjptg',
      );
    });

    test('bech32 m and codec select the checksum', () {
      final c = TestCollector(Uint8List.fromList([1, 2, 3]));
      final m = c.bech32('a', m: true);
      expect(m, isNot(c.bech32('a')));
      expect(c.bech32('a', codec: Bech32Codec.bech32m), m);
      expect(c.bech32('a', m: true, codec: Bech32Codec.bech32), c.bech32('a'));
    });

    test('bech32 length limit: 51 bytes fit, 52 need lightning', () {
      final fit = TestCollector(Uint8List(51));
      expect(fit.bech32('a').length, 90);
      final long = TestCollector(Uint8List(52));
      expect(
          () => long.bech32('a'),
          throwsWith<ArgumentError>(
              'Invalid argument (words): too long: 92 characters, above 90: 84'));
      expect(long.bech32('a', codec: Bech32Codec.lightning).length, 92);
    });

    test('bigInt endian', () {
      final c = TestCollector(Uint8List.fromList([0x01, 0x00]));
      expect(c.bigInt(endian: Endian.little), BigInt.from(1));
      expect(c.bigInt(endian: Endian.big), BigInt.from(256));
    });

    test('bigInt defaults to big endian, like number', () {
      final c = TestCollector(Uint8List.fromList([0x01, 0x00]));
      expect(c.bigInt(), BigInt.from(256));
      expect(c.bigInt(), BigInt.from(c.number(16)));
    });

    group('number', () {
      test('big endian', () {
        final c = TestCollector(Uint8List.fromList([0x01, 0x02]));
        expect(c.number(16, Endian.big), 0x0102);
      });

      test('little endian', () {
        final c = TestCollector(Uint8List.fromList([0x01, 0x02]));
        expect(c.number(16, Endian.little), 0x0201);
      });

      test('invalid bit length throws', () {
        final c = TestCollector(Uint8List(1));
        const msg = 'Invalid bit length. '
            'It must be a number between 8 to 64 and a multiple of 8.';
        final matcher = throwsWith<ArgumentError>('Invalid argument(s): $msg');
        expect(() => c.number(7), matcher);
        expect(() => c.number(65), matcher);
        expect(() => c.number(12), matcher);
      });

      test('8-bit window', () {
        final one = TestCollector(Uint8List.fromList([0xfe]));
        expect(one.number(8, Endian.big), 0xfe);
        expect(one.number(8, Endian.little), 0xfe);
      });

      test('digest longer than requested window (n > byteLength)', () {
        final c = TestCollector(
          Uint8List.fromList([0x01, 0x02, 0x03, 0x04]),
        );
        expect(c.number(16, Endian.little), 0x0201);
        expect(c.number(16, Endian.big), 0x0304);
      });

      test('defaults use 64-bit big-endian window', () {
        final c = TestCollector(
          Uint8List.fromList([0, 0, 0, 0, 0, 0, 0x12, 0x34]),
        );
        expect(c.number(), 0x1234);
      });

      test('number 64-bit window full width', () {
        final eight = TestCollector(
          Uint8List.fromList([1, 2, 3, 4, 5, 6, 7, 8]),
        );
        expect(
          eight.number(64, Endian.big),
          (0x01020304 << 32) | 0x05060708,
        );
        expect(
          eight.number(64, Endian.little),
          (0x08070605 << 32) | 0x04030201,
        );
      }, tags: ['vm-only']);

      // Regression for values wider than 32 bits. On the web `<<`/`|` operate
      // on 32-bit ints, so the accumulator used to truncate above 2^32. The
      // expected values are computed independently (as decimal place-values)
      // and are < 2^53, so they are exactly representable as web doubles; this
      // test runs on vm AND node.
      test('window wider than 32 bits is exact on all platforms', () {
        final boundary = TestCollector(Uint8List.fromList([1, 0, 0, 0, 0]));
        expect(boundary.number(40, Endian.big), 4294967296); // 2^32
        expect(boundary.number(40, Endian.little), 1);

        final c = TestCollector(Uint8List.fromList([1, 2, 3, 4, 5]));
        expect(c.number(40, Endian.big), 4328719365); // 0x0102030405
        expect(c.number(40, Endian.little), 21542142465); // 0x0504030201
      });
    });

    test('ascii and utf8', () {
      final c = TestCollector(Uint8List.fromList('hi'.codeUnits));
      expect(c.ascii(), 'hi');
      expect(c.utf8(), 'hi');
    });

    test('utf8 matches dart:convert on valid and malformed bytes', () {
      final valid = Uint8List.fromList(cvt.utf8.encode('café \u{1F600}'));
      expect(TestCollector(valid).utf8(), cvt.utf8.decode(valid));

      final bad = Uint8List.fromList([0x41, 0xC3, 0x28, 0xE0, 0x80, 0x80]);
      expect(() => cvt.utf8.decode(bad), throwsFormatException);
      expect(
          () => TestCollector(bad).utf8(),
          throwsWith<FormatException>(
              'FormatException: Invalid continuation byte 40 at 2'));
      expect(TestCollector(bad).utf8(allowMalformed: true),
          cvt.utf8.decode(bad, allowMalformed: true));
    });

    test('utf16 decodes big and little endian, byte order marks', () {
      TestCollector c(List<int> b) => TestCollector(Uint8List.fromList(b));
      expect(c([0x00, 0x41, 0xD8, 0x3D, 0xDE, 0x00]).utf16(), 'A\u{1F600}');
      expect(c([0x41, 0x00]).utf16(littleEndian: true), 'A');
      expect(c([0xFF, 0xFE, 0x41, 0x00]).utf16(bom: true), 'A');
      expect(c([0xFE, 0xFF, 0x00, 0x41]).utf16(), '﻿A');
      expect(c([0x41, 0x00]).utf16(codec: UTF16Codec.littleEndian), 'A');
      expect(
          () => c([0x00, 0x41, 0x00]).utf16(),
          throwsWith<FormatException>(
              'FormatException: Invalid length: odd number of bytes'));
      expect(
          () => c([0xD8, 0x00]).utf16(),
          throwsWith<FormatException>(
              'FormatException: Unpaired high surrogate 55296 at 0'));
      expect(c([0xD8, 0x00]).utf16(allowMalformed: true), '�');
    });

    test('utf32 decodes big and little endian, byte order marks', () {
      TestCollector c(List<int> b) => TestCollector(Uint8List.fromList(b));
      expect(c([0, 0, 0, 0x41, 0, 0x01, 0xF6, 0x00]).utf32(), 'A\u{1F600}');
      expect(c([0x41, 0, 0, 0]).utf32(littleEndian: true), 'A');
      expect(c([0xFF, 0xFE, 0, 0, 0x41, 0, 0, 0]).utf32(bom: true), 'A');
      expect(c([0, 0, 0xFE, 0xFF, 0, 0, 0, 0x41]).utf32(), '﻿A');
      expect(c([0x41, 0, 0, 0]).utf32(codec: UTF32Codec.littleEndian), 'A');
      expect(
          () => c([0, 0, 0x41]).utf32(),
          throwsWith<FormatException>(
              'FormatException: Invalid length: not a multiple of 4'));
      expect(
          () => c([0, 0, 0xD8, 0]).utf32(),
          throwsWith<FormatException>(
              'FormatException: Invalid surrogate 55296 at 0'));
      expect(c([0, 0, 0xD8, 0]).utf32(allowMalformed: true), '�');
    });

    test('to(encoding)', () {
      final c = TestCollector(Uint8List.fromList([0x61, 0x62]));
      expect(c.to(cvt.ascii), 'ab');
    });

    test('equality and hashCode with shared Uint8List buffer', () {
      final shared = Uint8List.fromList([1, 2]);
      final a = TestCollector(shared);
      final b = TestCollector(shared);
      final c = TestCollector(Uint8List.fromList([1, 3]));
      expect(a, equals(b));
      expect(a, isNot(equals(c)));
      expect(a.hashCode, b.hashCode);
    });

    test('equality and hashCode are value-based', () {
      // Equal bytes in distinct backing lists must be == and usable as keys.
      final a = TestCollector(Uint8List.fromList([1, 2]));
      final b = TestCollector(Uint8List.fromList([1, 2]));
      expect(a == b, isTrue);
      expect(a.hashCode, b.hashCode);
      expect({a}.contains(b), isTrue);
      expect(a == TestCollector(Uint8List.fromList([2, 1])), isFalse);
    });

    test('operator == identical and ByteCollector equality', () {
      final shared = Uint8List.fromList([9]);
      final a = TestCollector(shared);
      final b = TestCollector(shared);
      expect(a == a, isTrue);
      expect(a == b, isTrue);
      expect(a == TestCollector(Uint8List.fromList([8])), isFalse);
      expect(a == Object(), isFalse);
    });

    group('isEqual', () {
      test('identical', () {
        final x = TestCollector(Uint8List.fromList([1]));
        expect(x.isEqual(x), isTrue);
      });

      test('ByteCollector unwraps to bytes', () {
        final shared = Uint8List.fromList([1, 2]);
        final a = TestCollector(shared);
        final b = TestCollector(shared);
        expect(a.isEqual(b), isTrue);
      });

      test('hex string', () {
        final x = TestCollector(Uint8List.fromList([0xde, 0xad]));
        expect(x.isEqual('dead'), isTrue);
        expect(x.isEqual('bead'), isFalse);
      });

      test('invalid hex string returns false instead of throwing', () {
        // Regression: `isEqual` decodes a String as hex via `fromHex`, which
        // throws on invalid input. The dartdoc promises False for unsupported
        // input and the method is meant to be safe for untrusted data, so a
        // malformed hex string must return false, not throw.
        final x = TestCollector(Uint8List.fromList([0xde, 0xad]));
        expect(x.isEqual('zz'), isFalse);
        expect(x.isEqual('nothex'), isFalse);
        expect(x.isEqual('de a'), isFalse); // odd length / space
        expect(x.isEqual('deadbeefg'), isFalse); // trailing non-hex nibble
      });

      test('List<int> length mismatch', () {
        final x = TestCollector(Uint8List.fromList([1, 2, 3, 4]));
        expect(x.isEqual(<int>[1, 2, 3]), isFalse);
      });

      test('Iterable<int>', () {
        final x = TestCollector(Uint8List.fromList([10, 20]));
        expect(x.isEqual([10, 20].map((e) => e)), isTrue);
        expect(x.isEqual([10, 21].map((e) => e)), isFalse);
      });

      test('Iterable<int> non-List success and failures', () {
        final x = TestCollector(Uint8List.fromList([1, 2, 3]));
        expect(x.isEqual(const _BytesIterable([1, 2, 3])), isTrue);
        expect(x.isEqual(const _BytesIterable([1, 2, 9])), isFalse);
        // Extra elements: exhaust digest length then fail on excess.
        expect(x.isEqual(const _BytesIterable([1, 2, 3, 4])), isFalse);
        // Fewer elements than digest: a strict prefix is not equal.
        expect(x.isEqual(const _BytesIterable([1, 2])), isFalse);
        expect(x.isEqual(const _BytesIterable([])), isFalse);
      });

      test('List<int> byte mismatch', () {
        final x = TestCollector(Uint8List.fromList([1, 2, 3]));
        expect(x.isEqual(<int>[1, 9, 3]), isFalse);
      });

      test('List<int> exact match', () {
        final x = TestCollector(Uint8List.fromList([4, 5, 6]));
        expect(x.isEqual(<int>[4, 5, 6]), isTrue);
      });

      test('null and unsupported for final branch', () {
        final x = TestCollector(Uint8List.fromList([1]));
        expect(x.isEqual(null), isFalse);
      });

      test('ByteBuffer via TypedData path', () {
        final u8 = Uint8List.fromList([5, 6, 7]);
        final x = TestCollector(u8);
        final copy = Uint8List.fromList([5, 6, 7]);
        expect(x.isEqual(copy.buffer), isTrue);
      });

      test('ByteBuffer content mismatch returns false', () {
        // Regression: the ByteBuffer branch used to compare the collector
        // against its own buffer, so any same-length buffer matched.
        final x = TestCollector(Uint8List.fromList([5, 6, 7]));
        expect(x.isEqual(Uint8List.fromList([9, 9, 9]).buffer), isFalse);
        expect(x.isEqual(Uint8List.fromList([5, 6]).buffer), isFalse);
      });

      test('TypedData view respects offset and length', () {
        // Regression: the TypedData branch used to view the whole backing
        // buffer, ignoring the view's offset and length.
        final big = Uint8List.fromList([0, 1, 2, 3, 4, 5, 6, 7]);
        final slice = ByteData.view(big.buffer, 2, 3); // bytes [2, 3, 4]
        expect(TestCollector(Uint8List.fromList([2, 3, 4])).isEqual(slice),
            isTrue);
        expect(TestCollector(Uint8List.fromList([0, 1, 2])).isEqual(slice),
            isFalse);
      });

      test('non-Uint8List TypedData (ByteData)', () {
        final bd = ByteData(3);
        bd.setUint8(0, 9);
        bd.setUint8(1, 8);
        bd.setUint8(2, 7);
        final x = TestCollector(Uint8List.fromList([9, 8, 7]));
        expect(x.isEqual(bd), isTrue);
        bd.setUint8(2, 0);
        expect(x.isEqual(bd), isFalse);
      });

      test('non-Uint8List TypedData (Uint16List)', () {
        final u16 = Uint16List(2);
        u16[0] = 0x0201;
        u16[1] = 0x0403;
        final backing = Uint8List.view(u16.buffer, u16.offsetInBytes, 4);
        final x = TestCollector(Uint8List.fromList(backing));
        expect(x.isEqual(u16), isTrue);
      });

      test('non-Uint8List TypedData (Float32List)', () {
        final f = Float32List(1)..[0] = 1.0;
        final x = TestCollector(
          Uint8List.view(f.buffer, f.offsetInBytes, 4),
        );
        expect(x.isEqual(f), isTrue);
      });

      test('unsupported type returns false', () {
        final x = TestCollector(Uint8List.fromList([1]));
        expect(x.isEqual(42), isFalse);
      });
    });
  });
}
