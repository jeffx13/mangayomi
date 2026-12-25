import 'dart:async';
import 'dart:io';

import 'package:args/command_runner.dart';
import 'package:mangayomi_sync/mangayomi_sync.dart';

import '../admin.dart';
import '../database.dart';
import '../log.dart';
import '../native_library.dart';
import '../sync_server.dart';
import 'command.dart';

class ServeCommand extends ServerCommand {
  ServeCommand() {
    argParser
      ..addOption(
        'address',
        defaultsTo: '0.0.0.0',
        help: 'The address to listen on; 0.0.0.0 for every network.',
      )
      ..addOption(
        'port',
        defaultsTo: '${SyncServer.defaultPort}',
        help: 'The port devices connect to.',
      )
      ..addMultiOption(
        'advertise',
        valueHelp: 'https://host:port',
        help:
            'An address devices reach this server at from elsewhere (a '
            'domain, a public IP, a VPN), put first in pairing codes. '
            'Repeat for several.',
      )
      ..addFlag(
        'allow-public',
        help:
            'Let devices connect from public networks, not only local ones '
            'and VPNs. Needed when the server is reached over the internet.',
      )
      ..addOption(
        'admin-port',
        defaultsTo: '${AdminServer.defaultPort}',
        help: 'The admin page and API port, on 127.0.0.1 only.',
      )
      ..addFlag(
        'admin',
        defaultsTo: true,
        help: 'Serve the admin page and API.',
      )
      ..addFlag(
        'verbose',
        abbr: 'v',
        negatable: false,
        help: 'Log every sync.',
      );
  }

  @override
  String get name => 'serve';

  @override
  String get description => 'Run the server.';

  @override
  Future<int> run() async {
    final args = argResults!;
    final port = _port(args.option('port')!, 'port');
    final adminPort = _port(args.option('admin-port')!, 'admin-port');
    final advertise = [
      for (final address in args.multiOption('advertise'))
        advertisedAddress(address),
    ];
    final log = Log(
      level: args.flag('verbose') ? LogLevel.fine : LogLevel.info,
    );

    final dir = dataDir..create();
    // One server per data directory: two would each think they own it.
    final lock = File(dir.lockPath).openSync(mode: FileMode.write);
    try {
      lock.lockSync(FileLock.exclusive);
    } on FileSystemException {
      throw CliError('Another server is already running with ${dir.path}.');
    }

    await loadNativeLibrary();
    final database = ServerDatabase.open(dir.databasePath);
    final SyncServer server;
    try {
      server = await SyncServer.start(
        database: database,
        identity: await dir.identity(),
        address: args.option('address')!,
        port: port,
        advertise: advertise,
        allowPublicNetworks: args.flag('allow-public'),
        log: log,
        backups: BackupShelf(dir.backups()),
      );
    } catch (error) {
      database.close();
      throw CliError('Could not start: $error');
    }

    AdminServer? admin;
    if (args.flag('admin')) {
      admin = await _startAdmin(server, database, adminPort, log);
      admin.access.write(dir);
    }

    server.events.listen((event) {
      if (event is PairingRequested) {
        log.info(
          'Accept it with `pair` or on the admin page'
          '${admin == null ? '' : ' (${admin.access.base})'}.',
        );
      }
    });

    final done = Completer<void>();
    final signals =
        [
              ProcessSignal.sigint.watch(),
              if (!Platform.isWindows) ProcessSignal.sigterm.watch(),
            ]
            .map(
              (stream) => stream.listen((_) {
                if (!done.isCompleted) done.complete();
              }),
            )
            .toList();
    await done.future;

    log.info('Stopping');
    for (final signal in signals) {
      await signal.cancel();
    }
    await admin?.close();
    final adminFile = File(dir.adminPath);
    if (adminFile.existsSync()) adminFile.deleteSync();
    await server.stop();
    database.close();
    lock.closeSync();
    return 0;
  }

  /// On [port], or on a free one when another program has it, so the
  /// commands still find the server.
  static Future<AdminServer> _startAdmin(
    SyncServer server,
    ServerDatabase database,
    int port,
    Log log,
  ) async {
    try {
      return await AdminServer.start(
        server: server,
        database: database,
        port: port,
        log: log,
      );
    } on SocketException {
      log.info('Admin port $port is taken; using another');
      return AdminServer.start(
        server: server,
        database: database,
        port: 0,
        log: log,
      );
    }
  }

  static int _port(String value, String option) {
    final port = int.tryParse(value);
    if (port == null || port < 0 || port > 65535) {
      throw UsageException('--$option must be a port number.', '');
    }
    return port;
  }
}

/// [address] as devices should get it, or a UsageException when it is not
/// https://host:port.
String advertisedAddress(String address) {
  final uri = Uri.tryParse(address);
  if (uri == null ||
      uri.scheme != 'https' ||
      uri.host.isEmpty ||
      !uri.hasPort ||
      (uri.path.isNotEmpty && uri.path != '/')) {
    throw UsageException(
      '--advertise takes https://host:port, such as '
          'https://sync.example.com:53319; got "$address".',
      '',
    );
  }
  final host = uri.host.contains(':') ? '[${uri.host}]' : uri.host;
  return 'https://$host:${uri.port}';
}
