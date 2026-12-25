// The AES zip's own PBKDF2 (1,000 rounds of SHA-1) is weak, so a file with keys
// takes a password stretched from the reader's, and is authenticated here.
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';

const _rounds = 600000;

/// More than any file the app writes asks for, so a made-up name cannot keep
/// a device busy for hours.
const _mostRounds = 10000000;

typedef BackupLock = ({Uint8List salt, int rounds});

final _locked = RegExp(
  r'\.locked-(\d{1,8})-((?:[0-9a-f]{2}){16})\.backup\.db$',
);

BackupLock newBackupLock() {
  final random = Random.secure();
  return (
    salt: Uint8List.fromList(List.generate(16, (_) => random.nextInt(256))),
    rounds: _rounds,
  );
}

/// The name of the zip entry of the backup [name], saying how it was locked.
String backupEntryName(String name, BackupLock? lock) {
  if (lock == null) return '$name.backup.db';
  final salt = [
    for (final byte in lock.salt) byte.toRadixString(16).padLeft(2, '0'),
  ].join();
  return '$name.locked-${lock.rounds}-$salt.backup.db';
}

/// How the entry called [entryName] was locked; null for a plain backup or
/// one encrypted with the password as it is.
BackupLock? backupLockOf(String entryName) {
  final match = _locked.firstMatch(entryName);
  if (match == null) return null;
  final rounds = int.parse(match[1]!);
  if (rounds < 1 || rounds > _mostRounds) return null;
  final hex = match[2]!;
  return (
    salt: Uint8List.fromList([
      for (var i = 0; i < hex.length; i += 2)
        int.parse(hex.substring(i, i + 2), radix: 16),
    ]),
    rounds: rounds,
  );
}

/// PBKDF2-HMAC-SHA256 of [password], one block of it.
Uint8List pbkdf2(String password, List<int> salt, int rounds) {
  final hmac = Hmac(sha256, utf8.encode(password));
  var block = hmac.convert([...salt, 0, 0, 0, 1]).bytes;
  final key = Uint8List.fromList(block);
  for (var round = 1; round < rounds; round++) {
    block = hmac.convert(block).bytes;
    for (var i = 0; i < key.length; i++) {
      key[i] ^= block[i];
    }
  }
  return key;
}

/// What the zip is encrypted with for [password] under [lock]. It takes a
/// second or so: call it off the UI isolate.
String zipPasswordFor(String password, BackupLock? lock) => lock == null
    ? password
    : base64Url.encode(pbkdf2(password, lock.salt, lock.rounds));

/// Checksum and, for a locked file, the authentication code, without which a
/// changed byte goes unnoticed.
bool backupEntryIsWhole(
  ZipFileHeader header,
  ArchiveFile entry,
  List<int> content, {
  required String? zipPassword,
  required bool authenticate,
}) {
  if (header.crc32 != 0 && getCrc32(content) != header.crc32) return false;
  if (!authenticate || zipPassword == null) return true;
  final stored = (entry.rawContent! as ZipFile).getRawContent();
  // AES-256, the only strength the app writes: a 16-byte salt, 2 bytes to
  // check the password, the content, and 10 bytes of HMAC-SHA1 over it.
  const salt = 16, check = 2, code = 10, keySize = 32;
  if (stored.length < salt + check + code) return false;
  final keys = ZipFile.deriveKey(
    zipPassword,
    Uint8List.sublistView(stored, 0, salt),
    derivedKeyLength: keySize,
  );
  final mac = Hmac(sha1, keys.sublist(keySize, keySize * 2))
      .convert(
        Uint8List.sublistView(stored, salt + check, stored.length - code),
      )
      .bytes;
  var difference = 0;
  for (var i = 0; i < code; i++) {
    difference |= mac[i] ^ stored[stored.length - code + i];
  }
  return difference == 0;
}
