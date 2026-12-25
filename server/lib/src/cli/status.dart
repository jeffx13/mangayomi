// What a server keeps and tells: its state, admin page, copy and certificate.
import 'dart:io';

import '../native_library.dart';
import 'command.dart';

class StatusCommand extends ServerCommand {
  @override
  String get name => 'status';

  @override
  String get description => 'Whether the server runs, and what it keeps.';

  @override
  Future<int> run() async {
    final client = await runningServer();
    if (client == null) {
      if (dataDir.serverRunning()) {
        stdout.writeln(
          'Running without an admin API (data in ${dataDir.path}).',
        );
        return 0;
      }
      stdout.writeln('Not running (data in ${dataDir.path}).');
      return 3;
    }
    try {
      final status = await client.get('/status') as Map<String, dynamic>;
      stdout
        ..writeln(
          'Running, version ${status['version']}, port ${status['port']}',
        )
        ..writeln('Fingerprint ${status['fingerprint']}')
        ..writeln(
          '${(status['devices'] as List).length} devices, '
          '${status['rows']} items, ${status['tombstones']} deletions kept',
        )
        ..writeln('Data in ${dataDir.path}')
        ..writeln('Admin page: ${client.access.base}');
      if (status['pairing'] != null) stdout.writeln('Pairing is open.');
      return 0;
    } finally {
      client.close();
    }
  }
}

class AdminCommand extends ServerCommand {
  @override
  String get name => 'admin';

  @override
  String get description =>
      'Print the admin page link, with its token: keep it to yourself.';

  @override
  Future<int> run() async {
    final client = await requireRunningServer();
    client.close();
    stdout.writeln(client.access.pageUrl);
    return 0;
  }
}

class BackupCommand extends ServerCommand {
  @override
  String get name => 'backup';

  @override
  String get description =>
      'Copy the database to a file, even while the server runs. The '
      'identity (identity.json) is not in it: back that up too, or every '
      'device pairs again after a restore.';

  @override
  String get invocation => '${runner!.executableName} backup <file>';

  @override
  Future<int> run() async {
    final rest = argResults!.rest;
    if (rest.length != 1) usageException('Give the file to write.');
    final target = File(rest.single);
    if (target.existsSync()) throw CliError('${target.path} already exists.');
    final database = openDatabase();
    try {
      database.backupTo(target.absolute.path);
    } finally {
      database.close();
    }
    stdout.writeln('Saved ${target.path}.');
    return 0;
  }
}

class FingerprintCommand extends ServerCommand {
  @override
  String get name => 'fingerprint';

  @override
  String get description =>
      "The server certificate's fingerprint, which devices check.";

  @override
  Future<int> run() async {
    final dir = dataDir;
    if (!File(dir.identityPath).existsSync()) {
      throw CliError('No identity in ${dir.path} yet: start the server once.');
    }
    await loadNativeLibrary();
    stdout.writeln((await dir.identity()).fingerprint);
    return 0;
  }
}
