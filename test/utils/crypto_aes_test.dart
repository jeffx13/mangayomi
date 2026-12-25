import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/utils/cryptoaes/crypto_aes.dart';

Object? thrown(void Function() body) {
  try {
    body();
  } catch (e) {
    return e;
  }
  return null;
}

void main() {
  test('round trips a non-Latin-1 passphrase', () {
    final enc = CryptoAES.encryptAESCryptoJS('hello', 'pass€語');
    expect(CryptoAES.decryptAESCryptoJS(enc, 'pass€語'), 'hello');
  });

  test('decrypts what openssl made from a UTF-8 passphrase', () {
    // printf hello | openssl enc -aes-256-cbc -md md5 -S 0102030405060708
    //   -pass pass:'pässword€' -a
    final payload = base64.encode([
      ...utf8.encode('Salted__'),
      1, 2, 3, 4, 5, 6, 7, 8, //
      ...base64.decode('Qc1Xyuz5yq7YYYYKFV8Z2g=='),
    ]);
    expect(CryptoAES.decryptAESCryptoJS(payload, 'pässword€'), 'hello');
  });

  test('rejects payloads without the Salted__ header', () {
    expect(
      thrown(() => CryptoAES.decryptAESCryptoJS('AAAA', 'x')),
      isA<FormatException>(),
    );
  });
}
