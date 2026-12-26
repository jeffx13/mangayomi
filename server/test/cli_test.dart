import 'dart:io';

import 'package:args/command_runner.dart';
import 'package:mangayomi_sync/mangayomi_sync.dart';
import 'package:mangayomi_sync_server/src/cli.dart';
import 'package:mangayomi_sync_server/src/cli/serve.dart';
import 'package:mangayomi_sync_server/src/database.dart';
import 'package:mangayomi_sync_server/src/qr_render.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  late Directory dir;

  setUp(() => dir = Directory.systemTemp.createTempSync('sync-cli'));
  tearDown(() => dir.deleteSync(recursive: true));

  Future<int> run(List<String> args) =>
      runCli(['--data-dir', dir.path, ...args]);

  test('--advertise keeps the brackets of an IPv6 address', () {
    final address = advertisedAddress('https://[fd00::5]:53319');
    expect(address, 'https://[fd00::5]:53319');
    expect(Uri.tryParse(address)?.port, 53319);
  });

  test('--advertise refuses a plain http address', () {
    expect(
      () => advertisedAddress('http://sync.example.com:53319'),
      throwsA(isA<UsageException>()),
    );
  });

  test('pair refuses a --minutes it cannot honour', () async {
    for (final minutes in ['abc', '0', '60']) {
      expect(await run(['pair', '--minutes', minutes]), 64, reason: minutes);
    }
  });

  test('status ignores the admin.json a killed server left', () async {
    final admin = File(p.join(dir.path, 'admin.json'))
      ..writeAsStringSync('{"port": 1, "token": "stale"}');
    expect(await run(['status']), 3);
    expect(admin.existsSync(), isFalse);
  });

  test('forget refuses a name that fits two devices', () async {
    final database = ServerDatabase.open(p.join(dir.path, 'sync.db'));
    for (final fingerprint in ['AAAAAA1', 'BBBBBB2']) {
      database.addDevice(
        PairedDevice(fingerprint: fingerprint, name: 'Phone', pairedAt: 1),
      );
    }
    database.close();
    expect(await run(['forget', 'Phone']), 1);
    expect(File(p.join(dir.path, 'sync.db')).existsSync(), isTrue);
    final after = ServerDatabase.open(p.join(dir.path, 'sync.db'));
    expect(after.devices(), hasLength(2));
    after.close();
  });

  test('the database and its backup are for their owner only', () async {
    final path = p.join(dir.path, 'sync.db');
    ServerDatabase.open(path).close();
    expect(File(path).statSync().mode & 0x3f, 0);
    final backup = p.join(dir.path, 'copy.db');
    expect(await run(['backup', backup]), 0);
    expect(File(backup).statSync().mode & 0x3f, 0);
  }, skip: Platform.isWindows ? 'POSIX modes' : false);

  const link =
      'mangayomi-sync://pair?u=https%3A%2F%2F10.0.0.2%3A53319&f=AB&c=X';

  test('the terminal code has a quiet zone and resets its colours', () {
    final lines = qrForTerminal(link).trimRight().split('\n');
    expect(lines, everyElement(endsWith('\x1b[0m')));
    // The first row is all quiet zone: light on light.
    expect(lines.first.replaceAll('\x1b[37;47m▀', ''), '\x1b[0m');
  });

  test('the SVG is square and dark on light', () {
    final svg = qrForSvg(link);
    final size = RegExp(r'viewBox="0 0 (\d+) (\d+)"').firstMatch(svg)!;
    expect(size[1], size[2]);
    expect(svg, contains('fill="#fff"'));
    expect(svg, contains('fill="#000"'));
  });
}
