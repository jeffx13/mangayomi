import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:win32_registry/win32_registry.dart';

final _hive = CURRENT_USER;

@visibleForTesting
String protocolRegistryKey(String scheme) => 'SOFTWARE\\Classes\\$scheme';

@visibleForTesting
String protocolCommand(String executable, List<String> arguments) =>
    '"$executable" ${arguments.map(_sanitize).join(' ')}';

String _sanitize(String value) {
  value = value.replaceAll(r'%s', '%1').replaceAll(r'"', '\\"');
  return '"$value"';
}

/// Nobody has the scheme, this app does, or the program that did is gone.
@visibleForTesting
bool schemeIsFree(
  String? command,
  String executable, {
  bool Function(String path)? exists,
}) {
  if (command == null || command.trim().isEmpty) return true;
  final program = RegExp(r'^\s*"([^"]+)"').firstMatch(command)?.group(1);
  // Without quotes, where the program's name ends is a guess.
  if (program == null) return false;
  return p.windows.basename(program).toLowerCase() ==
          p.windows.basename(executable).toLowerCase() ||
      !(exists ?? (path) => File(path).existsSync())(program);
}

/// The command that opens [scheme] for this user, whoever registered it.
String? _openCommand(String scheme) => CLASSES_ROOT.getString(
  '',
  path: '$scheme\\shell\\open\\command',
  expandPaths: true,
);

/// The arguments [scheme] links are opened with: [arguments], where `%s` is
/// the link, or the link alone.
@visibleForTesting
List<String> protocolArguments(List<String>? arguments) {
  if (arguments == null) return ['%s'];
  if (!arguments.any((e) => e.contains('%s'))) {
    throw ArgumentError('arguments must contain at least 1 instance of "%s"');
  }
  return arguments;
}

/// Windows only. With [ifFree], a scheme another program holds is left to it.
void registerProtocolHandler(
  String scheme, {
  String? executable,
  List<String>? arguments,
  bool ifFree = false,
}) {
  if (defaultTargetPlatform != TargetPlatform.windows) return;
  if (scheme.isEmpty) throw ArgumentError('scheme must not be empty');

  final program = executable ?? Platform.resolvedExecutable;
  if (ifFree) {
    try {
      if (!schemeIsFree(_openCommand(scheme), program)) return;
    } on Exception {
      return;
    }
  }

  final prefix = protocolRegistryKey(scheme);
  final capitalized = scheme[0].toUpperCase() + scheme.substring(1);
  final cmd = protocolCommand(program, protocolArguments(arguments));

  final rootKey = _hive.create(prefix);
  rootKey.setValue('', RegistryValue.string('URL:$capitalized'));
  rootKey.setValue('URL Protocol', RegistryValue.string(''));
  rootKey.create(r'shell\open\command').setValue('', RegistryValue.string(cmd));
}
