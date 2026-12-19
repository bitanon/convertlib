// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'package:convertlib/convertlib.dart';
import 'package:test/test.dart';

import 'utils.dart';

void main() {
  group('Crypt known answers', () {
    group('on valid string', () {
      test('including all parts', () {
        var v =
            r"$argon2id$v=19$m=65536,t=2,p=1$gZiV/M1gPc22ElAH/Jh1Hw$CWOrkoo7oJBQ/iyh7uJ0LO2aLEfrHwTWllSAxT0zRno";
        expect(toCrypt(fromCrypt(v)), equals(v));
      });
      test('without version', () {
        var v =
            r"$argon2id$m=65536,t=2,p=1$gZiV/M1gPc22ElAH/Jh1Hw$CWOrkoo7oJBQ/iyh7uJ0LO2aLEfrHwTWllSAxT0zRno";
        expect(toCrypt(fromCrypt(v)), equals(v));
      });
      test('without params', () {
        var v =
            r"$argon2id$v=19$gZiV/M1gPc22ElAH/Jh1Hw$CWOrkoo7oJBQ/iyh7uJ0LO2aLEfrHwTWllSAxT0zRno";
        expect(toCrypt(fromCrypt(v)), equals(v));
      });
      test('without hash', () {
        String v = r"$argon2id$v=19$m=65536,t=2,p=1$gZiV/M1gPc22ElAH/Jh1Hw";
        expect(toCrypt(fromCrypt(v)), equals(v));
      });
      test('without salt and hash', () {
        String v = r"$argon2id$v=19$m=65536,t=2,p=1";
        expect(toCrypt(fromCrypt(v)), equals(v));
      });
      test('without version and params', () {
        var v =
            r"$argon2id$gZiV/M1gPc22ElAH/Jh1Hw$CWOrkoo7oJBQ/iyh7uJ0LO2aLEfrHwTWllSAxT0zRno";
        expect(toCrypt(fromCrypt(v)), equals(v));
      });
      test('without params, salt and hash', () {
        var v = r"$argon2id$v=19";
        expect(toCrypt(fromCrypt(v)), equals(v));
      });
      test('without version, params and hash', () {
        var v = r"$argon2id$gZiV/M1gPc22ElAH/Jh1Hw";
        expect(toCrypt(fromCrypt(v)), equals(v));
      });
      test('without version, params, salt and hash', () {
        var v = r"$argon2id";
        expect(toCrypt(fromCrypt(v)), equals(v));
      });
      test('with an empty parameter value (PHC spec permits it)', () {
        // The PHC spec allows empty parameter values; the string must survive
        // a decode/encode round-trip unchanged.
        // https://github.com/C2SP/C2SP/blob/main/phc-strings.md
        var v = r"$argon2id$m=65536,data=$gZiV/M1gPc22ElAH/Jh1Hw";
        expect(toCrypt(fromCrypt(v)), equals(v));
        expect(fromCrypt(v).getParam('data'), equals(''));
      });
      test('with an empty parameter value among others', () {
        // Empty value as the first of several parameters must round-trip.
        var v = r"$argon2id$sd=,t=2";
        expect(toCrypt(fromCrypt(v)), equals(v));
        expect(fromCrypt(v).getParam('sd'), equals(''));
      });
      test('bcrypt string with "." in the hash field', () {
        // bcrypt is a Modular Crypt Format string whose base64 alphabet uses
        // '.', so the hash field must accept it.
        // https://en.wikipedia.org/wiki/Bcrypt#base64_encoding_alphabet
        var v = r"$2a$06$DCq7YPn5Rq63x1Lad4cll.TV4S6ytwfsfvkgY8jIucDrjc8deX1s.";
        expect(toCrypt(fromCrypt(v)), equals(v));
      });
      test('decode then encode round-trips to an equal object', () {
        var v =
            r"$argon2id$v=19$m=65536,t=2,p=1$gZiV/M1gPc22ElAH/Jh1Hw$CWOrkoo7oJBQ/iyh7uJ0LO2aLEfrHwTWllSAxT0zRno";
        final data = fromCrypt(v);
        expect(fromCrypt(toCrypt(data)), equals(data));
      });
    });

    group('Encoder failure cases', () {
      // The message names the field, not its value, which may be a hash.
      test('an invalid field throws ArgumentError', () {
        expect(
          () => toCrypt(CryptData('2', salt: 'salt', hash: 'er*er')),
          throwsWith<ArgumentError>('Invalid argument(s) (hash): '
              'must be characters in [a-zA-Z0-9/+.-]'),
        );
      });
    });

    group('Decoder failure cases', () {
      test('throws on empty string', () {
        expect(
          () => fromCrypt(''),
          throwsWith<FormatException>('FormatException: Empty string'),
        );
      });
      test('throws on invalid start character', () {
        expect(
          () => fromCrypt('s'),
          throwsWith<FormatException>(
              r'FormatException: Does not start with "$"'),
        );
      });

      test('empty string with a single dollar sign', () {
        expect(
          () => fromCrypt(r'$'),
          throwsWith<FormatException>(
              'FormatException: Invalid id: must be [a-z0-9-] and under 32 characters'),
        );
      });
      test('id is more than 32 characters', () {
        var name = List.filled(50, 'a').join();
        expect(
          () => fromCrypt('\$$name'),
          throwsWith<FormatException>(
              'FormatException: Invalid id: must be [a-z0-9-] and under 32 characters'),
        );
      });
      test('id contains invalid characters', () {
        expect(
          () => fromCrypt(r"$v=19"),
          throwsWith<FormatException>(
              'FormatException: Invalid id: must be [a-z0-9-] and under 32 characters'),
        );
      });

      test('empty version', () {
        expect(
          () => fromCrypt(r"$argon2id$v=sd"),
          throwsWith<FormatException>('FormatException: Invalid version: '
              'must be decimal digits without leading zeros'),
        );
      });
      test('version segment with a comma is treated as parameters', () {
        // `v=19,m=8` in the version position is a parameters segment, so the
        // reserved `v` key is reported instead of a bogus version error.
        expect(
          () => fromCrypt(r"$argon2id$v=19,m=8$c2FsdA"),
          throwsWith<FormatException>('FormatException: Invalid params.key: '
              'reserved; use version field instead'),
        );
      });
      test('using reserved key in parameter', () {
        expect(
          () => fromCrypt(r"$argon2id$v=3$v=42"),
          throwsWith<FormatException>('FormatException: Invalid params.key: '
              'reserved; use version field instead'),
        );
      });
      test('using reserved key in parameter', () {
        expect(
          () => fromCrypt(r"$argon2id$v=3$p=3,v=42"),
          throwsWith<FormatException>('FormatException: Invalid params.key: '
              'reserved; use version field instead'),
        );
      });
      test('empty parameter name', () {
        expect(
          () => fromCrypt(r"$argon2id$=1"),
          throwsWith<FormatException>('FormatException: Invalid params.key: '
              'must be [a-z0-9-] and under 32 chars'),
        );
      });
      test('parameter value with invalid character', () {
        expect(
          () => fromCrypt(r"$argon2id$sd=o@o,3=2"),
          throwsWith<FormatException>(
              'FormatException: Invalid params.value: value has invalid characters'),
        );
      });
      test('parameter without equal sign', () {
        expect(
          () => fromCrypt(r"$argon2id$k,f=3$salt$hash"),
          throwsWith<FormatException>(
              'FormatException: Invalid params: each must be name=value'),
        );
      });
      test('duplicate parameter keys', () {
        expect(
          () => fromCrypt(r"$argon2id$k=1,k=2$salt$hash"),
          throwsWith<FormatException>(
              'FormatException: Invalid params.key: used more than once'),
        );
      });
      // A hash with `=` padding and no parameters lands in the parameters
      // position. The message names the field, not its text (4.1.1).
      test('a padded hash in the parameters position is not quoted', () {
        expect(
          () => fromCrypt(r'$scrypt$c2VjcmV0aGFzaA=='),
          throwsWith<FormatException>(
              'FormatException: Invalid params: each must be name=value'),
        );
      });
      test('a duplicate key with a line break is not quoted', () {
        expect(
          () => fromCrypt('\$x\$a\nforged=1,a\nforged=2'),
          throwsWith<FormatException>(
              'FormatException: Invalid params.key: used more than once'),
        );
      });
      test('empty parameters fields', () {
        expect(
          () => fromCrypt(r"$argon2id$,$salt"),
          throwsWith<FormatException>(
              'FormatException: Invalid params: each must be name=value'),
        );
      });
      test('invalid character in salt value', () {
        expect(
          () => fromCrypt(r"$3$v=3$p=2$p&p"),
          throwsWith<FormatException>('FormatException: Invalid salt: '
              'must be characters in [a-zA-Z0-9/+.-]'),
        );
      });
      test('equal sign with salt value', () {
        expect(
          () => fromCrypt(r"$3$v=3$p=2$salt="),
          throwsWith<FormatException>('FormatException: Invalid salt: '
              'must be characters in [a-zA-Z0-9/+.-]'),
        );
      });
      test('invalid character in hash value', () {
        expect(
          () => fromCrypt(r"$2$salt$er*er"),
          throwsWith<FormatException>('FormatException: Invalid hash: '
              'must be characters in [a-zA-Z0-9/+.-]'),
        );
      });
      test('equal sign with hash value', () {
        expect(
          () => fromCrypt(r"$2$salt$hash="),
          throwsWith<FormatException>('FormatException: Invalid hash: '
              'must be characters in [a-zA-Z0-9/+.-]'),
        );
      });
      test('extra characters at the end', () {
        expect(
          () => fromCrypt(r"$argon2id$salt$hash$extra"),
          throwsWith<FormatException>(
              'FormatException: Extra characters at the end'),
        );
      });
      test('the message names the field, not its value', () {
        // A crypt string is often a password hash: an error that quotes it
        // would carry the hash into logs.
        expect(
          () => fromCrypt(r"$2$salt$secret*hash"),
          throwsWith<FormatException>(isNot(contains('secret'))),
        );
      });
      test('extra dollar sign at the end', () {
        expect(
          () => fromCrypt(r"$argon2id$salt$hash$"),
          throwsWith<FormatException>(
              'FormatException: Extra characters at the end'),
        );
      });
    });
  });
}
