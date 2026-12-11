import 'package:convertlib/convertlib.dart';

import 'harness.dart';

void bigIntApi() {
  section('BigInt');
  final bytes = data.sublist(1, 65); // no leading zero: it would not survive
  for (final msb in [true, false]) {
    final n =
        run('toBigInt msbFirst=$msb', () => toBigInt(bytes, msbFirst: msb));
    if (n == null) continue;
    check('fromBigInt msbFirst=$msb', fromBigInt(n, msbFirst: msb).join(','),
        bytes.join(','));
    check('tryFromBigInt msbFirst=$msb',
        tryFromBigInt(n, msbFirst: msb)?.length, bytes.length);
  }
  for (final e in {
    'BigIntCodec.msbFirst': BigIntCodec.msbFirst,
    'BigIntCodec.lsbFirst': BigIntCodec.lsbFirst,
  }.entries) {
    final codec = e.value;
    final BigIntEncoder encoder = codec.encoder;
    final BigIntDecoder decoder = codec.decoder;
    final n = run(e.key, () => encoder.convert(bytes));
    if (n == null) continue;
    final ok = [
      decoder.convert(n).join(',') == bytes.join(','),
      codec.decode(codec.encode(bytes)).join(',') == bytes.join(','),
      toBigInt(bytes, codec: codec) == n,
      fromBigInt(n, codec: codec).length == bytes.length,
    ];
    if (ok.contains(false)) check('${e.key} paths', ok, 'all true');
  }
  check('tryFromBigInt negative', tryFromBigInt(BigInt.from(-1)), null);
}

void bech32Api() {
  section('Bech32 and SegWit');
  final payload = data.sublist(0, 40);
  for (final m in [false, true]) {
    final s = run('toBech32 m=$m', () => toBech32('hi', payload, m: m));
    if (s == null) continue;
    final d = fromBech32(s, m: m);
    check('fromBech32 m=$m', [d.hrp, d.bytes.join(',')].join(' '),
        ['hi', payload.join(',')].join(' '));
    check('tryFromBech32 m=$m', tryFromBech32(s, m: m)?.words.length,
        d.words.length);
  }
  check('tryFromBech32 invalid', tryFromBech32('a1'), null);
  for (final e in {
    'Bech32Codec.bech32': Bech32Codec.bech32,
    'Bech32Codec.bech32m': Bech32Codec.bech32m,
    'Bech32Codec.lightning': Bech32Codec.lightning,
  }.entries) {
    final codec = e.value;
    final value = Bech32Data.fromBytes('lnbc', payload);
    final s = run(e.key, () => codec.encode(value));
    if (s == null) continue;
    final ok = [
      codec.decode(s).bytes.join(',') == payload.join(','),
      codec.decoder.convert(codec.encoder.convert(value)).hrp == 'lnbc',
      toBech32('lnbc', payload, codec: codec) == s,
      fromBech32(s, codec: codec).words.length == value.words.length,
    ];
    if (ok.contains(false)) check('${e.key} paths', ok, 'all true');
  }
  final words = Bech32Data('ab', Bech32Data.fromBytes('ab', [1, 2, 3]).words);
  check('Bech32Data(hrp, words)', words.bytes.join(','), '1,2,3');

  final program = data.sublist(0, 32);
  for (final version in [0, 1, 16]) {
    final address = run('toSegwitAddress v$version',
        () => toSegwitAddress('bc', version, program));
    if (address == null) continue;
    final parsed = fromSegwitAddress(address, hrp: 'bc');
    check(
        'fromSegwitAddress v$version',
        [parsed.hrp, parsed.version, parsed.program.length].join(' '),
        'bc $version 32');
    check('tryFromSegwitAddress v$version',
        tryFromSegwitAddress(address)?.version, version);
  }
  check('tryFromSegwitAddress wrong hrp',
      tryFromSegwitAddress(toSegwitAddress('bc', 0, program), hrp: 'tb'), null);
  const codec = SegwitCodec.standard;
  final address = SegwitAddress('tb', 0, program.sublist(0, 20));
  check('SegwitCodec.standard',
      codec.decoder.convert(codec.encoder.convert(address)).hrp, 'tb');
  check('SegwitCodec round trip',
      codec.decode(codec.encode(address)).program.length, 20);
  check(
      'toSegwitAddress codec:',
      fromSegwitAddress(
              toSegwitAddress('bc', 0, program.sublist(0, 20), codec: codec),
              codec: codec)
          .version,
      0);
}

void multibaseApi() {
  section('Multibase');
  var ok = 0;
  for (final base in Multibase.values) {
    final s = base.encode(data);
    final good = s.startsWith(base.prefix) &&
        Multibase.of(s) == base &&
        base.decode(s).join(',') == data.join(',') &&
        fromMultibase(s).join(',') == data.join(',') &&
        tryFromMultibase(toMultibase(data, base))?.length == data.length &&
        base.codec.decode(base.codec.encode(data)).length == data.length;
    if (good) {
      ok++;
    } else {
      check('${base.code} (${base.prefix})', good, true);
    }
  }
  check('every multibase', ok, Multibase.values.length);
  run('Multibase codes', () => Multibase.values.map((b) => b.code).join(' '));
  check('tryFromMultibase unknown prefix', tryFromMultibase('1abc'), null);
  // Untrusted input: accept only the encodings the protocol uses.
  const accepted = {Multibase.base64Url, Multibase.base58Btc};
  final cid = toMultibase(data, Multibase.base58Btc);
  check('fromMultibase(bases:) accepted',
      fromMultibase(cid, bases: accepted).join(',') == data.join(','), true);
  check(
      'tryFromMultibase(bases:) refused',
      tryFromMultibase(toMultibase(data, Multibase.base36), bases: accepted),
      null);
  check('Multibase.of unknown', Multibase.of('!x'), null);
}
