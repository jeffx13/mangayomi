// `mangayomi-sync-server`: serve, and the commands to look after a server,
// running or not.
import 'dart:io';

import 'package:args/command_runner.dart';
import 'package:sqlite3/sqlite3.dart' show SqliteException;

import 'admin.dart';
import 'admin_client.dart';
import 'cli/command.dart';
import 'cli/devices.dart';
import 'cli/pair.dart';
import 'cli/serve.dart';
import 'cli/service.dart';
import 'cli/status.dart';

/// Runs the command in [args]; the process's exit code.
Future<int> runCli(List<String> args) async {
  final runner =
      CommandRunner<int>(
          'mangayomi-sync-server',
          'Keeps Tabiyomi libraries in sync across devices.\n\n'
              'Start it with `serve`, then add each device with `pair`.',
        )
        ..argParser.addOption(
          'data-dir',
          help:
              'Where the server keeps its identity and database. '
              'Default: \$MANGAYOMI_SYNC_DATA or the platform data directory.',
        )
        ..argParser.addFlag(
          'version',
          negatable: false,
          help: 'Print the version.',
        )
        ..addCommand(ServeCommand())
        ..addCommand(PairCommand())
        ..addCommand(DevicesCommand())
        ..addCommand(ForgetCommand())
        ..addCommand(StatusCommand())
        ..addCommand(AdminCommand())
        ..addCommand(BackupCommand())
        ..addCommand(FingerprintCommand())
        ..addCommand(ServiceCommand());
  try {
    final top = runner.argParser.parse(args);
    if (top.flag('version')) {
      stdout.writeln(serverVersion);
      return 0;
    }
    return await runner.run(args) ?? 0;
  } on UsageException catch (error) {
    stderr.writeln(error);
    return 64;
  } on CliError catch (error) {
    stderr.writeln('Error: ${error.message}');
    return 1;
  } on AdminError catch (error) {
    // The running server refused a command: its reason, not a stack.
    stderr.writeln('Error: the server answered: $error');
    return 1;
  } on StateError catch (error, stack) {
    return _fail(error.message, stack, args);
  } on FileSystemException catch (error, stack) {
    return _fail(error, stack, args);
  } on SqliteException catch (error, stack) {
    return _fail(error, stack, args);
  } on SocketException catch (error, stack) {
    return _fail(error, stack, args);
  } on FormatException catch (error, stack) {
    return _fail(error, stack, args);
  }
}

// A failure of the data or the machine, told like the others instead of as
// an unhandled exception; the stack stays behind --verbose.
int _fail(Object message, StackTrace stack, List<String> args) {
  stderr.writeln('Error: $message');
  if (args.contains('--verbose')) stderr.writeln(stack);
  return 1;
}
