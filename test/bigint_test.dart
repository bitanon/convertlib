// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'package:convertlib/convertlib.dart';
import 'package:test/test.dart';

import 'utils.dart';

void main() {
  group('BigInt known answers', () {
    test('encoding [0] => 0', () {
      var inp = <int>[0];
      var out = BigInt.zero;
      expect(toBigInt(inp), equals(out));
    });
    test('encoding [0] => 0 big endian', () {
      var inp = <int>[0];
      var out = BigInt.zero;
      expect(toBigInt(inp, msbFirst: true), equals(out));
    });
    test('encoding [0, 0, 0] => 0', () {
      var inp = <int>[0, 0, 0];
      var out = BigInt.zero;
      expect(toBigInt(inp), equals(out));
    });
    test('encoding [0, 0, 0] => 0 big endian', () {
      var inp = <int>[0, 0, 0];
      var out = BigInt.zero;
      expect(toBigInt(inp, msbFirst: true), equals(out));
    });
    test('decoding 0 => [0]', () {
      var inp = <int>[0];
      var out = BigInt.zero;
      expect(fromBigInt(out), equals(inp));
    });
    test('decoding 0 => [0] big endian', () {
      var inp = <int>[0];
      var out = BigInt.zero;
      expect(fromBigInt(out, msbFirst: true), equals(inp));
    });
    test('encoding 32-bit big endian in MSB first order', () {
      var inp = <int>[1, 2, 3, 4];
      var out = BigInt.from(0x01020304);
      expect(toBigInt(inp, msbFirst: true), equals(out));
    });
    test('encoding 32-bit big endian in LSB first order', () {
      var inp = <int>[4, 3, 2, 1];
      var out = BigInt.from(0x01020304);
      expect(toBigInt(inp, msbFirst: false), equals(out));
    });
    test('decoding 32-bit big endian in MSB first order', () {
      var inp = <int>[1, 2, 3, 4];
      var out = BigInt.from(0x01020304);
      expect(fromBigInt(out, msbFirst: true), equals(inp));
    });
    test('decoding 32-bit big endian in LSB first order', () {
      var inp = <int>[4, 3, 2, 1];
      var out = BigInt.from(0x01020304);
      expect(fromBigInt(out, msbFirst: false), equals(inp));
    });
    test('encoding 64-bit big endian in MSB first order', () {
      var inp = <int>[1, 2, 3, 4, 5, 6, 7, 8];
      var out = BigInt.from((0x01020304 << 32) | 0x05060708);
      expect(toBigInt(inp, msbFirst: true), equals(out));
    }, tags: ['vm-only']);
    test('encoding 64-bit big endian in LSB first order', () {
      var inp = <int>[8, 7, 6, 5, 4, 3, 2, 1];
      var out = BigInt.from((0x01020304 << 32) | 0x05060708);
      expect(toBigInt(inp, msbFirst: false), equals(out));
    }, tags: ['vm-only']);
    test('decoding 64-bit big endian in MSB first order', () {
      var inp = <int>[1, 2, 3, 4, 5, 6, 7, 8];
      var out = BigInt.from((0x01020304 << 32) | 0x05060708);
      expect(fromBigInt(out, msbFirst: true), equals(inp));
    }, tags: ['vm-only']);
    test('decoding 64-bit big endian in LSB first order', () {
      var inp = <int>[8, 7, 6, 5, 4, 3, 2, 1];
      var out = BigInt.from((0x01020304 << 32) | 0x05060708);
      expect(fromBigInt(out, msbFirst: false), equals(inp));
    }, tags: ['vm-only']);
  });

  group('BigInt zero-byte and boundary edges', () {
    test('MSB-first ignores leading zero bytes', () {
      // [0, 0, 1] big-endian is 0x000001 = 1.
      expect(toBigInt([0, 0, 1], msbFirst: true), equals(BigInt.one));
      expect(
          toBigInt([0, 0, 0, 0xFF], msbFirst: true), equals(BigInt.from(0xFF)));
    });
    test('LSB-first ignores trailing zero bytes', () {
      // [1, 0, 0] little-endian is 0x000001 = 1.
      expect(toBigInt([1, 0, 0]), equals(BigInt.one));
      expect(toBigInt([0xFF, 0, 0, 0]), equals(BigInt.from(0xFF)));
    });
    test('single 0xFF byte both endians', () {
      expect(toBigInt([0xFF]), equals(BigInt.from(0xFF)));
      expect(toBigInt([0xFF], msbFirst: true), equals(BigInt.from(0xFF)));
      expect(fromBigInt(BigInt.from(0xFF)), equals([0xFF]));
      expect(fromBigInt(BigInt.from(0xFF), msbFirst: true), equals([0xFF]));
    });
    test('LSB-first decode returns canonical form (trailing zeros dropped)',
        () {
      // Encoding [1, 0, 0] yields 1; decoding 1 yields [1] — the trailing
      // zero bytes are not restored. Documents the canonical-form behavior.
      var value = toBigInt([1, 0, 0]);
      expect(fromBigInt(value), equals([1]));
    });
    test('256 both endians and directions (BigInt.parse oracle)', () {
      // Big-endian 0x0100 = 256; little-endian is the reversed byte order.
      var value = BigInt.parse('256');
      expect(toBigInt([0x01, 0x00], msbFirst: true), equals(value));
      expect(toBigInt([0x00, 0x01], msbFirst: false), equals(value));
      expect(fromBigInt(value, msbFirst: true), equals([0x01, 0x00]));
      expect(fromBigInt(value, msbFirst: false), equals([0x00, 0x01]));
    });
    test('2^64 both endians and directions (BigInt.parse oracle)', () {
      // 0x01 followed by eight zero bytes = 2^64; LSB-first reverses it.
      var value = BigInt.parse('18446744073709551616');
      var msb = <int>[0x01, 0, 0, 0, 0, 0, 0, 0, 0];
      var lsb = <int>[0, 0, 0, 0, 0, 0, 0, 0, 0x01];
      expect(toBigInt(msb, msbFirst: true), equals(value));
      expect(toBigInt(lsb, msbFirst: false), equals(value));
      expect(fromBigInt(value, msbFirst: true), equals(msb));
      expect(fromBigInt(value, msbFirst: false), equals(lsb));
    });
    test('agrees with BigInt.parse over random inputs', () {
      // External oracle: build the big-endian hex string and parse it.
      for (int i = 1; i < 64; ++i) {
        var b = randomBytes(i);
        var hex = b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();
        var expected = BigInt.parse(hex, radix: 16);
        expect(toBigInt(b, msbFirst: true), equals(expected),
            reason: 'length $i');
      }
    });
  });

  group('BigInt round trip', () {
    test('little-endian encoding <-> decoding', () {
      for (int i = 0; i < 100; ++i) {
        var inp = [...randomBytes(i), 1];
        var out = toBigInt(inp);
        var out2 = fromBigInt(out);
        expect(out2, equals(inp), reason: 'length $i');
      }
    });
    test('big-endian encoding <-> decoding', () {
      for (int i = 0; i < 100; ++i) {
        var inp = [1, ...randomBytes(i)];
        var out = toBigInt(inp, msbFirst: true);
        var out2 = fromBigInt(out, msbFirst: true);
        expect(out2, equals(inp), reason: 'length $i');
      }
    });
  });

  group('BigInt paths agree', () {
    test('parameter overrides', () {
      var i = [0, 0, 1];
      var o = BigInt.one << 16;
      var a = toBigInt(i);
      expect(a, equals(o));
      a = toBigInt(
        i,
        codec: BigIntCodec.lsbFirst,
      );
      expect(a, equals(o));
      a = toBigInt(
        i,
        codec: BigIntCodec.lsbFirst,
        msbFirst: true,
      );
      expect(a, equals(o));
    });

    test('input types agree: toBigInt(b)', () {
      expectInputTypesAgree((b) => b.isEmpty ? null : toBigInt(b));
      expectInputTypesAgree(
          (b) => b.isEmpty ? null : toBigInt(b, msbFirst: true));
    });
  });

  group('BigInt rejection', () {
    test('an empty list throws "Empty input", LSB first', () {
      expect(
        () => toBigInt([]),
        throwsA(isA<FormatException>()
            .having((e) => e.message, 'message', 'Empty input')),
      );
    });
    test('a negative number is not supported, LSB first', () {
      expect(
        () => fromBigInt(-BigInt.two),
        throwsA(isA<FormatException>().having(
            (e) => e.message, 'message', 'Negative numbers are not supported')),
      );
    });
    test('an empty list throws "Empty input", MSB first', () {
      expect(() {
        toBigInt(
          [],
          codec: BigIntCodec.msbFirst,
        );
      },
          throwsA(isA<FormatException>()
              .having((e) => e.message, 'message', 'Empty input')));
    });
    test('a negative number is not supported, MSB first', () {
      expect(() {
        fromBigInt(
          -BigInt.two,
          codec: BigIntCodec.msbFirst,
        );
      },
          throwsA(isA<FormatException>().having((e) => e.message, 'message',
              'Negative numbers are not supported')));
    });
  });
}
