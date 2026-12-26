// The identity every paired device pinned, and the database: readable by the
// server's user alone.
import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import 'native/api/host.dart';

class DataDir {
  DataDir(this.path);

  /// MANGAYOMI_SYNC_DATA, or the platform's place for an app's data.
  factory DataDir.platformDefault() {
    final env = Platform.environment;
    final explicit = env['MANGAYOMI_SYNC_DATA'];
    if (explicit != null && explicit.isNotEmpty) return DataDir(explicit);
    const name = 'mangayomi-sync-server';
    if (Platform.isWindows) {
      return DataDir(p.join(env['APPDATA'] ?? env['USERPROFILE']!, name));
    }
    final home = env['HOME'] ?? '.';
    if (Platform.isMacOS) {
      return DataDir(p.join(home, 'Library', 'Application Support', name));
    }
    final xdg = env['XDG_DATA_HOME'];
    return DataDir(
      p.join(
        xdg != null && xdg.isNotEmpty ? xdg : p.join(home, '.local', 'share'),
        name,
      ),
    );
  }

  final String path;

  String get databasePath => p.join(path, 'sync.db');
  String get identityPath => p.join(path, 'identity.json');
  String get adminPath => p.join(path, 'admin.json');
  String get lockPath => p.join(path, 'server.lock');
  String get backupsPath => p.join(path, 'backups');

  /// Whether a server holds this directory's lock, so is running.
  bool serverRunning() {
    final file = File(lockPath);
    if (!file.existsSync()) return false;
    final handle = file.openSync(mode: FileMode.append);
    try {
      handle.lockSync(FileLock.exclusive);
      handle.unlockSync();
      return false;
    } on FileSystemException {
      return true;
    } finally {
      handle.closeSync();
    }
  }

  void create() {
    final dir = Directory(path);
    if (!dir.existsSync()) {
      dir.createSync(recursive: true);
      restrict(path, directory: true);
    }
  }

  /// The folder for devices' backups, which hold their libraries and what
  /// their sources keep.
  Directory backups() {
    final dir = Directory(backupsPath);
    if (!dir.existsSync()) {
      dir.createSync(recursive: true);
      restrict(dir.path, directory: true);
    }
    return dir;
  }

  /// The server's identity, made on first start. Losing or replacing it
  /// means every device pairs again.
  Future<ServerIdentity> identity() async {
    final file = File(identityPath);
    if (file.existsSync()) {
      final json = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
      return loadIdentity(
        privateKeyPem: json['privateKeyPem'] as String,
        certificatePem: json['certificatePem'] as String,
      );
    }
    final identity = await generateIdentity();
    writePrivate(
      identityPath,
      const JsonEncoder.withIndent('  ').convert({
        'privateKeyPem': identity.privateKeyPem,
        'certificatePem': identity.certificatePem,
      }),
    );
    return identity;
  }
}

/// Writes [contents] to [path] so that only this user can read it, even
/// for the moment between creating and restricting the file.
void writePrivate(String path, String contents) {
  final temp = File('$path.tmp');
  temp.writeAsStringSync('');
  restrict(temp.path);
  temp.writeAsStringSync(contents, flush: true);
  temp.renameSync(path);
}

/// Owner-only permissions. On Windows this is best effort: a folder outside
/// the profile can inherit rights for other accounts.
void restrict(String path, {bool directory = false}) {
  if (Platform.isWindows) {
    final user = Platform.environment['USERNAME'];
    if (user == null || user.isEmpty) return;
    Process.runSync('icacls', [
      path,
      '/inheritance:r',
      '/grant:r',
      '$user:${directory ? '(OI)(CI)F' : 'F'}',
    ]);
    return;
  }
  final result = Process.runSync('chmod', [directory ? '700' : '600', path]);
  if (result.exitCode != 0) {
    throw FileSystemException('Could not restrict ${result.stderr}', path);
  }
}
