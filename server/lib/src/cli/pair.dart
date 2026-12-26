import 'dart:async';
import 'dart:io';

import 'package:args/command_runner.dart';

import '../admin.dart';
import '../admin_client.dart';
import '../qr_render.dart';
import 'command.dart';

class PairCommand extends ServerCommand {
  PairCommand() {
    argParser
      ..addFlag(
        'yes',
        abbr: 'y',
        negatable: false,
        help: 'Let in the first device that sends the code, without asking.',
      )
      ..addOption('minutes', defaultsTo: '5', help: 'How long the code works.');
  }

  @override
  String get name => 'pair';

  @override
  String get description =>
      'Show a pairing code for a new device, and let it in.';

  @override
  Future<int> run() async {
    final minutes = int.tryParse(argResults!.option('minutes')!);
    if (minutes == null ||
        minutes < 1 ||
        minutes > AdminServer.maxPairingMinutes) {
      throw UsageException(
        '--minutes takes a whole number from 1 to '
            '${AdminServer.maxPairingMinutes}.',
        '',
      );
    }
    final client = await requireRunningServer();
    final opened = await client.post(
      '/pairing',
      query: {'minutes': '$minutes'},
    ) as Map<String, dynamic>;
    final link = opened['link'] as String;

    final interrupted = ProcessSignal.sigint.watch().listen((_) async {
      await client.delete('/pairing');
      stdout.writeln('\nPairing stopped.');
      exit(130);
    });
    try {
      if (opened['warning'] case final String warning) {
        stdout.writeln('Warning: $warning');
      }
      if (stdout.hasTerminal) stdout.write(qrForTerminal(link));
      stdout
        ..writeln()
        ..writeln(
          'In Tabiyomi: Settings → Backup and sync → Sync → Pair with a '
          "device or server, then Scan the host's QR code, or Paste a pairing "
          'link with this link:',
        )
        ..writeln(link)
        ..writeln()
        ..writeln('Code: ${opened['code']}')
        ..writeln('Addresses: ${(opened['addresses'] as List).join(', ')}')
        ..writeln()
        ..writeln(
          'Works until ${timeText(opened['expiresAt'] as int?, clock: true)}. '
          'Waiting for a device… (Ctrl+C to stop)',
        );
      return await _wait(client);
    } on IOException {
      stderr.writeln('The server stopped.');
      return 1;
    } finally {
      await interrupted.cancel();
      client.close();
    }
  }

  Future<int> _wait(AdminClient client) async {
    // A device paired again keeps its fingerprint and gets a new time.
    final pairedBefore = {
      for (final device in await client.get('/devices') as List)
        device['fingerprint']: device['pairedAt'],
    };
    final asked = <String>{};
    while (true) {
      await Future<void>.delayed(const Duration(milliseconds: 700));
      final status = await client.get('/status') as Map<String, dynamic>;
      for (final device in status['devices'] as List) {
        if (pairedBefore[device['fingerprint']] != device['pairedAt']) {
          stdout.writeln('Paired "${device['name']}". It can sync now.');
          return 0;
        }
      }
      for (final request in status['pending'] as List) {
        final id = request['id'] as String;
        if (!asked.add(id)) continue;
        final accept = argResults!.flag('yes') || _ask(request as Map);
        await client.post('/pairing/$id/${accept ? 'accept' : 'refuse'}');
        if (!accept) {
          stdout.writeln(
            'Denied. The code is used up: run `pair` again for another '
            'device.',
          );
          return 0;
        }
      }
      if (status['pairing'] == null && (status['pending'] as List).isEmpty) {
        stderr.writeln(
          'The pairing code expired or was used. Run `pair` again.',
        );
        return 1;
      }
    }
  }

  static bool _ask(Map request) {
    if (!stdin.hasTerminal) {
      throw const CliError(
        'A device asked to pair, and there is no terminal to ask you: run '
        '`pair --yes`, or accept it on the admin page.',
      );
    }
    stdout
      ..writeln()
      ..writeln(
        '"${request['deviceName']}" at ${request['address']} wants to sync.',
      )
      ..writeln('Its fingerprint: ${request['fingerprint']}')
      ..write('Allow it? [y/N] ');
    final answer = stdin.readLineSync()?.trim().toLowerCase();
    return answer == 'y' || answer == 'yes';
  }
}
