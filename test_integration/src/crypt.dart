import 'package:convertlib/convertlib.dart';

import 'harness.dart';

void cryptApi() {
  section('PHC / Modular Crypt Format');
  const phc = r'$argon2id$v=19$m=65536,t=3,p=4$c29tZXNhbHQ$aGFzaGVkdmFsdWU';
  final parsed = run('fromCrypt', () => fromCrypt(phc));
  if (parsed == null) return;
  run(
      'CryptData fields',
      () => [
            parsed.id,
            parsed.version,
            parsed.versionInt(),
            parsed.params,
            parsed.salt,
            parsed.hash
          ]);
  run(
      'CryptData params',
      () => [
            parsed.hasParam('m'),
            parsed.getParam('t'),
            parsed.getIntParam('p'),
            parsed.hasParam('x'),
            parsed.getIntParam('x')
          ]);
  check(
      'saltBytes/hashBytes',
      [parsed.saltBytes()?.length, parsed.hashBytes()?.length].join(','),
      '8,11');
  check('toCrypt round trip', toCrypt(parsed), phc);
  check('crypt codec', crypt.encode(crypt.decode(phc)), phc);
  const format = CryptFormat();
  check('CryptFormat', format.decoder.convert(format.encoder.convert(parsed)),
      parsed);
  check(
      'CryptEncoder/Decoder',
      const CryptDecoder().convert(const CryptEncoder().convert(parsed)),
      parsed);
  check('CryptData ==', fromCrypt(phc) == parsed, true);
  check('CryptData hashCode', fromCrypt(phc).hashCode, parsed.hashCode);

  final built = run(
      'CryptDataBuilder',
      () => CryptData.builder('scrypt')
          .version('1')
          .param('ln', 15)
          .param('r', 8)
          .saltBytes(data.sublist(0, 16))
          .hashBytes(data.sublist(16, 48))
          .build());
  if (built != null) {
    check('builder round trip', fromCrypt(toCrypt(built)), built);
  }
  final text = CryptDataBuilder('md5').salt('saltsalt').hash('abc').build();
  check('builder salt/hash', toCrypt(text), r'$md5$saltsalt$abc');
  final direct = CryptData('bcrypt',
      salt: 'abc', hash: 'def', version: '2', params: {'c': '10'});
  run('CryptData()', () => toCrypt(direct));
  run('validate', () {
    direct.validate();
    return 'valid';
  });
  checkThrows<FormatException>(
      'fromCrypt invalid', () => fromCrypt('no-dollar'));
  checkThrows<FormatException>(
      'fromCrypt bad field', () => fromCrypt(r'$md5$salt$bad*hash'));
  checkThrows<ArgumentError>(
      'validate rejects bad id', () => CryptData('bad id!').validate());
}
