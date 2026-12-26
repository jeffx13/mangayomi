import 'dart:io';

import 'package:mangayomi_sync/mangayomi_sync.dart';

import 'command.dart';

class DevicesCommand extends ServerCommand {
  @override
  String get name => 'devices';

  @override
  String get description => 'List the paired devices.';

  @override
  Future<int> run() async {
    final database = openDatabase();
    try {
      final devices = database.devices();
      if (devices.isEmpty) {
        stdout.writeln('No device is paired. Add one with `pair`.');
        return 0;
      }
      for (final device in devices) {
        stdout
          ..writeln(device.name)
          ..writeln('  fingerprint ${device.fingerprint}')
          ..writeln('  paired      ${timeText(device.pairedAt)}')
          ..writeln('  last sync   ${timeText(device.lastSyncAt)}');
      }
      return 0;
    } finally {
      database.close();
    }
  }
}

class ForgetCommand extends ServerCommand {
  @override
  String get name => 'forget';

  @override
  String get description =>
      'Stop a device from syncing. It has to pair again to come back.';

  @override
  String get invocation =>
      '${runner!.executableName} forget <name or fingerprint>';

  @override
  Future<int> run() async {
    final rest = argResults!.rest;
    if (rest.length != 1) usageException('Name one device.');
    final database = openDatabase();
    final PairedDevice device;
    try {
      device = _match(database.devices(), rest.single);
    } finally {
      database.close();
    }

    final client = await runningServer();
    if (client != null) {
      // Through the running server, which also cuts it off mid-connection.
      try {
        await client.delete('/devices/${device.fingerprint}');
      } finally {
        client.close();
      }
    } else {
      final database = openDatabase();
      try {
        database.removeDevice(device.fingerprint);
      } finally {
        database.close();
      }
    }
    stdout.writeln('Forgot "${device.name}".');
    return 0;
  }

  static PairedDevice _match(List<PairedDevice> devices, String query) {
    final upper = query.toUpperCase();
    final matches = [
      for (final device in devices)
        if (device.name == query ||
            (upper.length >= 6 && device.fingerprint.startsWith(upper)))
          device,
    ];
    return switch (matches) {
      [final one] => one,
      [] => throw CliError('No paired device is "$query". See `devices`.'),
      _ => throw CliError(
        'Several devices match "$query": give more of the fingerprint.',
      ),
    };
  }
}
