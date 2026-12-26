import 'dart:io';

import 'package:args/command_runner.dart';

import '../admin.dart';
import '../admin_client.dart';
import '../data_dir.dart';
import '../database.dart';

class CliError implements Exception {
  const CliError(this.message);
  final String message;
}

abstract class ServerCommand extends Command<int> {
  DataDir get dataDir {
    final explicit = globalResults?.option('data-dir');
    return explicit != null ? DataDir(explicit) : DataDir.platformDefault();
  }

  /// The running server's admin API, or null when none is running.
  Future<AdminClient?> runningServer() async {
    final access = AdminAccess.read(dataDir);
    if (access == null) return null;
    // A kill leaves admin.json behind: ask nothing of a port no server holds.
    if (!dataDir.serverRunning()) {
      File(dataDir.adminPath).deleteSync();
      return null;
    }
    final client = AdminClient(access);
    if (await client.reachable()) return client;
    client.close();
    return null;
  }

  Future<AdminClient> requireRunningServer() async =>
      await runningServer() ??
      (throw CliError(
        dataDir.serverRunning()
            ? 'The server runs without its admin page, which this command '
                  'needs. Restart it without --no-admin.'
            : 'No server is running with data in ${dataDir.path}. Start one '
                  'with `mangayomi-sync-server serve`.',
      ));

  ServerDatabase openDatabase() {
    if (!File(dataDir.databasePath).existsSync()) {
      throw CliError(
        'No server data in ${dataDir.path}. Start the server once with '
        '`serve`, or pass --data-dir.',
      );
    }
    return ServerDatabase.open(dataDir.databasePath);
  }
}

String timeText(int? ms, {bool clock = false}) => ms == null
    ? 'never'
    : DateTime.fromMillisecondsSinceEpoch(ms)
          .toLocal()
          .toString()
          .substring(clock ? 11 : 0, 19);
