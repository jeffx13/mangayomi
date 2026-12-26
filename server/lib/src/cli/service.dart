import 'dart:io';

import 'package:path/path.dart' as p;

import '../data_dir.dart';
import '../service_file.dart';
import 'command.dart';

class ServiceCommand extends ServerCommand {
  ServiceCommand() {
    argParser.addOption(
      'kind',
      allowed: [for (final kind in ServiceKind.values) kind.name],
      defaultsTo: platformServiceKind.name,
      help: 'What starts the server with the machine.',
    );
  }

  @override
  String get name => 'service';

  @override
  String get description =>
      'Print what starts this server with the machine (a systemd unit, a '
      'launchd agent or a scheduled task), with how to install it. Options '
      'after -- go to serve.';

  @override
  String get invocation =>
      '${runner!.executableName} service [-- serve options]';

  @override
  Future<int> run() async {
    final kind = ServiceKind.values.byName(argResults!.option('kind')!);
    final executable = Platform.resolvedExecutable;
    if (p.basenameWithoutExtension(executable) == 'dart' ||
        p.basenameWithoutExtension(executable) == 'dartvm') {
      throw const CliError(
        'Run `service` from the packaged server, not with `dart run`: the '
        'service has to start that executable.',
      );
    }
    final data = DataDir(p.absolute(dataDir.path))
      // launchd writes its log there before the server could make it.
      ..create();
    final user =
        Platform.environment['USER'] ??
        Platform.environment['USERNAME'] ??
        'root';
    stdout.write(
      serviceFile(
        kind,
        executable: executable,
        dataDir: data.path,
        serveArgs: argResults!.rest,
        user: user,
      ),
    );
    // The same command again, to write the file where it goes.
    final again = [
      _shellQuote(executable),
      '--data-dir',
      _shellQuote(data.path),
      'service',
      if (argResults!.rest.isNotEmpty) ...[
        '--',
        ...argResults!.rest.map(_shellQuote),
      ],
    ].join(' ');
    stderr.writeln(switch (kind) {
      ServiceKind.systemd =>
        '\nTo install it:\n'
            '  $again > mangayomi-sync-server.service\n'
            '  sudo mv mangayomi-sync-server.service /etc/systemd/system/\n'
            '  sudo systemctl daemon-reload\n'
            '  sudo systemctl enable --now mangayomi-sync-server',
      ServiceKind.launchd =>
        '\nTo install it:\n'
            '  $again > ~/Library/LaunchAgents/$launchdLabel.plist\n'
            '  launchctl load -w ~/Library/LaunchAgents/$launchdLabel.plist',
      ServiceKind.windows =>
        '\nTo install it, paste the script above into PowerShell, or save it '
            'as a .ps1 file and run it. Its log is server.log in the data '
            'directory.',
    });
    return 0;
  }
}

String _shellQuote(String arg) => RegExp(r'^[\w./:@=+-]+$').hasMatch(arg)
    ? arg
    : "'${arg.replaceAll("'", "'\\''")}'";
