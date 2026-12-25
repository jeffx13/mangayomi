// Automatic backups a host or server keeps; the requests travel in a sync
// request under `backup`, in parts, so neither end holds a whole file.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';

import 'validation.dart';

/// A request about backups as it travels: a sync that asks for nothing, so a
/// host that knows nothing of backups answers it as it does a probe.
Map<String, dynamic> backupRequest(Map<String, Object?> request) => {
  'since': 9007199254740991,
  'probe': true,
  'backup': request,
};

/// One backup a host keeps.
class KeptBackup {
  const KeptBackup({
    required this.device,
    required this.deviceName,
    required this.name,
    required this.size,
    required this.sha256,
    required this.madeAt,
  });

  factory KeptBackup.fromJson(Map<String, dynamic> json) => KeptBackup(
    device: json['device'] as String,
    deviceName: json['deviceName'] as String,
    name: json['name'] as String,
    size: json['size'] as int,
    sha256: json['sha256'] as String,
    madeAt: json['madeAt'] as int,
  );

  /// The fingerprint of the device that sent it.
  final String device;

  /// What that device called itself when it did.
  final String deviceName;
  final String name;
  final int size;
  final String sha256;

  /// When the device wrote it, in milliseconds.
  final int madeAt;

  Map<String, Object?> toJson() => {
    'device': device,
    'deviceName': deviceName,
    'name': name,
    'size': size,
    'sha256': sha256,
    'madeAt': madeAt,
  };
}

/// A folder per device under [root], each with its newest [keep] backups.
class BackupShelf {
  BackupShelf(
    this.root, {
    this.maxBytes = defaultMaxBytes,
    this.keep = 5,
    int Function()? clock,
  }) : _clock = clock ?? (() => DateTime.now().millisecondsSinceEpoch);

  static const defaultMaxBytes = 256 * 1024 * 1024;

  /// The bytes of a backup one request carries.
  static const partBytes = 1024 * 1024;

  final Directory root;

  /// A larger backup is turned down, to spare the host's disk.
  final int maxBytes;
  final int keep;
  final int Function() _clock;

  /// Uploads being checked, so a request sent twice checks a file once.
  final _finishing = <String, Future<Map<String, Object?>>>{};

  static final _device = RegExp(r'^[0-9A-F]{64}$');
  static final _name = RegExp(r'^[\w .()\-]{1,120}\.backup$');
  static final _hash = RegExp(r'^[0-9a-f]{64}$');

  /// The answer to the `backup` part of a request from [device]. Throws
  /// [SyncRequestInvalid] for one to refuse.
  Future<Map<String, Object?>> handle(
    Object? request, {
    required String device,
    required String deviceName,
  }) async {
    if (request is! Map) throw SyncRequestInvalid('backup');
    return switch (request['op']) {
      'list' => {
        'files': [
          for (final file in await list())
            {...file.toJson(), 'yours': file.device == device},
        ],
      },
      'put' => await _put(request, _checked(_device, device), deviceName),
      'get' => await _get(request),
      _ => const {},
    };
  }

  /// Every backup kept, the newest first.
  Future<List<KeptBackup>> list() async {
    final files = <KeptBackup>[];
    if (await root.exists()) {
      await for (final folder in root.list()) {
        final device = _last(folder.path);
        if (folder is Directory && _device.hasMatch(device)) {
          files.addAll(await _kept(device));
        }
      }
    }
    return files..sort(_newestFirst);
  }

  /// Where the host keeps [backup].
  File fileOf(KeptBackup backup) =>
      File('${root.path}/${backup.device}/${backup.name}');

  /// Whether there was such a backup to delete.
  Future<bool> delete(String device, String name) async {
    final path = '${root.path}/${_checked(_device, device)}';
    final file = File('$path/${_checked(_name, name)}');
    final existed = await file.exists();
    if (existed) await file.delete();
    final about = File('${file.path}.json');
    if (await about.exists()) await about.delete();
    final folder = Directory(path);
    if (await folder.exists() && await folder.list().isEmpty) {
      await folder.delete();
    }
    return existed;
  }

  static String _checked(RegExp pattern, Object? value) {
    if (value is String && pattern.hasMatch(value)) return value;
    throw SyncRequestInvalid('backup');
  }

  static int _count(Object? value) {
    if (value is int && value >= 0) return value;
    throw SyncRequestInvalid('backup');
  }

  static String _last(String path) => path.split(RegExp(r'[/\\]')).last;

  static int _newestFirst(KeptBackup a, KeptBackup b) {
    final byTime = b.madeAt.compareTo(a.madeAt);
    return byTime != 0 ? byTime : b.name.compareTo(a.name);
  }

  Future<List<KeptBackup>> _kept(String device) async {
    final folder = Directory('${root.path}/$device');
    if (!await folder.exists()) return [];
    final kept = <KeptBackup>[];
    await for (final about in folder.list()) {
      if (about is! File || !about.path.endsWith('.backup.json')) continue;
      final path = about.path.substring(0, about.path.length - '.json'.length);
      try {
        final file = KeptBackup.fromJson({
          ...jsonDecode(await about.readAsString()) as Map<String, dynamic>,
          'device': device,
          'name': _last(path),
        });
        // Not there, or half replaced: not one to offer.
        if (await File(path).length() == file.size) kept.add(file);
      } on FileSystemException {
        continue;
      } on FormatException {
        continue;
      }
    }
    return kept..sort(_newestFirst);
  }

  /// Takes the next part of an upload, or tells how far it has got: `have`
  /// while there is more to send, `done` once the whole file is kept.
  Future<Map<String, Object?>> _put(
    Map request,
    String device,
    String deviceName,
  ) async {
    final name = _checked(_name, request['name']);
    final hash = _checked(_hash, request['sha256']);
    final size = _count(request['size']);
    final madeAt = min(
      _count(request['madeAt']),
      // A clock years ahead would keep its backup for good.
      _clock() + const Duration(days: 1).inMilliseconds,
    );
    if (size == 0) throw SyncRequestInvalid('backup');
    if (size > maxBytes) return {'tooLarge': maxBytes};
    if ((await _kept(device)).any((file) => file.sha256 == hash)) {
      return const {'done': true};
    }

    final folder = Directory('${root.path}/$device');
    await folder.create(recursive: true);
    final part = File('${folder.path}/$hash.part');
    // One upload at a time per device: a newer backup replaces half of an
    // older one.
    await for (final other in folder.list()) {
      if (other is File &&
          other.path.endsWith('.part') &&
          _last(other.path) != '$hash.part' &&
          !_finishing.containsKey('${folder.path}/${_last(other.path)}')) {
        await other.delete();
      }
    }

    var have = part.existsSync() ? part.lengthSync() : 0;
    if (have > size) {
      part.deleteSync();
      have = 0;
    }
    if (request['data'] case final Object data) {
      final List<int> bytes;
      try {
        bytes = base64Decode(data as String);
      } catch (_) {
        throw SyncRequestInvalid('backup.data');
      }
      // Checked and appended with no wait between, so a part sent twice is
      // taken once.
      have = part.existsSync() ? part.lengthSync() : 0;
      if (request['offset'] == have && bytes.length <= size - have) {
        part.writeAsBytesSync(bytes, mode: FileMode.append);
        have += bytes.length;
      }
    }
    if (have < size) return {'have': have};
    return _finishing[part.path] ??=
        _finish(
          part,
          device,
          KeptBackup(
            device: device,
            deviceName: deviceName,
            name: name,
            size: size,
            sha256: hash,
            madeAt: madeAt,
          ),
        ).whenComplete(() {
          // A block: the value removed is this very future.
          _finishing.remove(part.path);
        });
  }

  /// Keeps a whole upload, if it is the file the device said it was.
  Future<Map<String, Object?>> _finish(
    File part,
    String device,
    KeptBackup file,
  ) async {
    final digest = await sha256.bind(part.openRead()).first;
    if (digest.toString() != file.sha256) {
      await part.delete();
      return const {'damaged': true, 'have': 0};
    }
    final path = '${part.parent.path}/${file.name}';
    await File('$path.json').writeAsString(
      jsonEncode({
        'deviceName': file.deviceName,
        'size': file.size,
        'sha256': file.sha256,
        'madeAt': file.madeAt,
      }),
      flush: true,
    );
    await part.rename(path);
    // The one just taken is among those kept, whatever its device's clock
    // says: `done` has to mean that it is.
    final others = (await _kept(device)).where((old) => old.name != file.name);
    for (final old in others.skip(keep - 1)) {
      try {
        await delete(device, old.name);
      } on FileSystemException {
        // Being read, on Windows: it goes with the next one.
      }
    }
    return const {'done': true};
  }

  Future<Map<String, Object?>> _get(Map request) async {
    final device = _checked(_device, request['device']);
    final name = _checked(_name, request['name']);
    final offset = _count(request['offset']);
    final file = File('${root.path}/$device/$name');
    if (!await file.exists()) return const {'missing': true};
    final reader = await file.open();
    try {
      final size = await reader.length();
      await reader.setPosition(min(offset, size));
      return {'size': size, 'data': base64Encode(await reader.read(partBytes))};
    } finally {
      await reader.close();
    }
  }
}
