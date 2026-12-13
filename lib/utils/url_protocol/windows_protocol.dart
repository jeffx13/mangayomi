import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:win32_registry/win32_registry.dart';

import 'protocol.dart';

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

class WindowsProtocolHandler extends ProtocolHandler {
  @override
  void register(String scheme, {String? executable, List<String>? arguments}) {
    if (defaultTargetPlatform != TargetPlatform.windows) return;
    if (scheme.isEmpty) throw ArgumentError('scheme must not be empty');

    final prefix = protocolRegistryKey(scheme);
    final capitalized = scheme[0].toUpperCase() + scheme.substring(1);
    final cmd = protocolCommand(
      executable ?? Platform.resolvedExecutable,
      getArguments(arguments),
    );

    final rootKey = _hive.create(prefix);
    rootKey.setValue('', RegistryValue.string('URL:$capitalized'));
    rootKey.setValue('URL Protocol', RegistryValue.string(''));
    rootKey
        .create(r'shell\open\command')
        .setValue('', RegistryValue.string(cmd));
  }

  @override
  void unregister(String scheme) {
    if (defaultTargetPlatform != TargetPlatform.windows) return;

    _hive.removeSubkey(protocolRegistryKey(scheme));
  }
}
