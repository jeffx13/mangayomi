import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:encrypt/encrypt.dart' as encrypt;

class CryptoAES {
  static final _header = utf8.encode('Salted__');

  static String encryptAESCryptoJS(String plainText, String passphrase) {
    final salt = genRandomSalt(8);
    var keyndIV = deriveKeyAndIV(passphrase.trim(), salt);
    final key = encrypt.Key(keyndIV.$1);
    final iv = encrypt.IV(keyndIV.$2);

    final encrypter = encrypt.Encrypter(
      encrypt.AES(key, mode: encrypt.AESMode.cbc, padding: "PKCS7"),
    );
    final encrypted = encrypter.encrypt(plainText.trim(), iv: iv);
    return base64.encode(Uint8List.fromList(_header + salt + encrypted.bytes));
  }

  static String decryptAESCryptoJS(String encrypted, String passphrase) {
    final data = base64.decode(base64.normalize(encrypted.trim()));
    if (data.length < 16 || !_header.indexed.every((e) => data[e.$1] == e.$2)) {
      throw const FormatException('Not an OpenSSL "Salted__" payload');
    }
    final keyndIV = deriveKeyAndIV(passphrase.trim(), data.sublist(8, 16));
    final encrypter = encrypt.Encrypter(
      encrypt.AES(
        encrypt.Key(keyndIV.$1),
        mode: encrypt.AESMode.cbc,
        padding: "PKCS7",
      ),
    );
    return encrypter.decrypt(
      encrypt.Encrypted(Uint8List.fromList(data.sublist(16))),
      iv: encrypt.IV(keyndIV.$2),
    );
  }

  static (Uint8List, Uint8List) deriveKeyAndIV(
    String passphrase,
    Uint8List salt,
  ) {
    var password = Uint8List.fromList(utf8.encode(passphrase));
    Uint8List concatenatedHashes = Uint8List(0);
    Uint8List currentHash = Uint8List(0);
    bool enoughBytesForKey = false;
    Uint8List preHash = Uint8List(0);

    while (!enoughBytesForKey) {
      // int preHashLength = currentHash.length + password.length + salt.length;
      if (currentHash.isNotEmpty) {
        preHash = Uint8List.fromList(currentHash + password + salt);
      } else {
        preHash = Uint8List.fromList(password + salt);
      }

      currentHash = md5.convert(preHash).bytes as Uint8List;
      concatenatedHashes = Uint8List.fromList(concatenatedHashes + currentHash);
      if (concatenatedHashes.length >= 48) enoughBytesForKey = true;
    }

    var keyBtyes = concatenatedHashes.sublist(0, 32);
    var ivBtyes = concatenatedHashes.sublist(32, 48);
    return (keyBtyes, ivBtyes);
  }

  static Uint8List genRandomSalt(int length) {
    final random = Random.secure();
    return Uint8List.fromList(
      List.generate(length, (_) => random.nextInt(256)),
    );
  }
}
