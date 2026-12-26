// The app's folder in a person's Google Drive, over Drive's REST API v3.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:mangayomi/services/sync/storage/drive_sign_in.dart';
import 'package:mangayomi/services/sync/storage/sync_storage.dart';
import 'package:mangayomi/services/sync/sync_transport.dart';

/// Drive knows files by id, not by path, and lets two bear one name: of those
/// the newest is read, and folders of one name count as one. With the
/// drive.file scope a listing holds only what this app made.
class DriveStorage implements SyncStorage {
  DriveStorage(
    this._tokens,
    this._client, {
    Future<void> Function(Duration)? wait,
  }) : _wait = wait ?? Future<void>.delayed;

  static const root = 'Tabiyomi';
  static const _folder = 'application/vnd.google-apps.folder';

  /// Sent in one go when a connection holds; else taken up where it broke.
  static const _tries = 4;

  final DriveTokens _tokens;
  final http.Client _client;
  final Future<void> Function(Duration) _wait;

  /// Path below [root] to its files or folders, as last listed.
  var _files = <String, List<_Entry>>{};
  var _folders = <String, List<_Entry>>{};
  var _listed = false;

  static Uri _api(String path, [Map<String, String>? query]) =>
      Uri.https('www.googleapis.com', '/drive/v3/$path', query);

  static Uri _uploads(String path, Map<String, String> query) =>
      Uri.https('www.googleapis.com', '/upload/drive/v3/$path', query);

  /// Whose Drive this is: another account is another storage.
  Future<String> account() async {
    final answer = await _json(
      'GET',
      _api('about', {'fields': 'user(permissionId)'}),
    );
    return (answer['user'] as Map)['permissionId'] as String;
  }

  /// Everything the app has there, in as few requests as Drive needs.
  Future<void> _look() async {
    final all = <_Entry>[];
    String? page;
    do {
      final answer = await _json(
        'GET',
        _api('files', {
          'q': 'trashed=false',
          'spaces': 'drive',
          'pageSize': '1000',
          'pageToken': ?page,
          'fields':
              'nextPageToken,files(id,name,mimeType,parents,size,'
              'modifiedTime,createdTime)',
        }),
      );
      all.addAll([
        for (final file in answer['files'] as List)
          _Entry.of(file as Map<String, dynamic>),
      ]);
      page = answer['nextPageToken'] as String?;
    } while (page != null);
    final ids = {for (final entry in all) entry.id};
    final children = <String, List<_Entry>>{};
    for (final entry in all) {
      if (entry.parent case final parent?) {
        (children[parent] ??= []).add(entry);
      }
    }
    _files = {};
    _folders = {};
    // The folder's parent is the Drive itself, which is not listed.
    final waiting = [
      for (final entry in all)
        if (entry.folder && entry.name == root && !ids.contains(entry.parent))
          (entry, ''),
    ];
    while (waiting.isNotEmpty) {
      final (folder, path) = waiting.removeLast();
      (_folders[path] ??= []).add(folder);
      for (final child in children[folder.id] ?? const <_Entry>[]) {
        final below = path.isEmpty ? child.name : '$path/${child.name}';
        if (child.folder) {
          waiting.add((child, below));
        } else {
          (_files[below] ??= []).add(child);
        }
      }
    }
    for (final same in _folders.values) {
      same.sort((a, b) => a.created.compareTo(b.created));
    }
    for (final same in _files.values) {
      same.sort((a, b) => a.modified.compareTo(b.modified));
    }
    _listed = true;
  }

  Future<List<StorageFile>> _list(String folder, {required bool deep}) async {
    await _look();
    return [
      for (final MapEntry(key: path, value: same) in _files.entries)
        if (path.startsWith('$folder/') &&
            (deep || !path.substring(folder.length + 1).contains('/')))
          StorageFile(
            path.substring(folder.length + 1),
            size: same.last.size,
            modified: same.last.modified,
          ),
    ];
  }

  @override
  Future<List<StorageFile>> list(String folder) => _list(folder, deep: false);

  @override
  Future<List<StorageFile>> listAll(String folder) => _list(folder, deep: true);

  /// The newest file at [path], looked for anew when it is not known.
  Future<_Entry> _at(String path) async {
    if (!_listed || _files[path] == null) await _look();
    return _files[path]?.last ??
        (throw const StorageRefused(StorageProblem.notFound, 404));
  }

  @override
  Future<Uint8List> read(String path) async {
    final file = await _at(path);
    final response = await _ask(
      () => http.Request('GET', _api('files/${file.id}', {'alt': 'media'})),
    );
    return response.bodyBytes;
  }

  @override
  Future<void> download(
    String path,
    File to, {
    void Function(int got, int? total)? onProgress,
    Future<void>? cancel,
  }) async {
    final file = await _at(path);
    final response = await _send(
      () => http.Request('GET', _api('files/${file.id}', {'alt': 'media'})),
    );
    await saveStream(
      response.stream,
      to,
      total: response.contentLength ?? file.size,
      onProgress: onProgress,
      cancel: cancel,
    );
  }

  /// The id of the folder at [path], made with those on the way.
  Future<String> _folderId(String path) async {
    if (!_listed) await _look();
    if (_folders[path]?.first case final folder?) return folder.id;
    final at = path.lastIndexOf('/');
    final parent = path.isEmpty
        ? null
        : await _folderId(at < 0 ? '' : path.substring(0, at));
    final made = await _json(
      'POST',
      _api('files', {'fields': 'id'}),
      body: {
        'name': path.isEmpty ? root : path.substring(at + 1),
        'mimeType': _folder,
        if (parent != null) 'parents': [parent],
      },
    );
    final entry = _Entry(made['id'] as String, path, folder: true);
    _folders[path] = [entry];
    return entry.id;
  }

  Future<Map<String, Object>> _metadata(String path) async {
    final at = path.lastIndexOf('/');
    return {
      'name': path.substring(at + 1),
      'parents': [await _folderId(at < 0 ? '' : path.substring(0, at))],
    };
  }

  void _put(String path, String id, int size) =>
      _files[path] = [_Entry(id, path, size: size, modified: DateTime.now())];

  @override
  Future<void> write(String path, Uint8List bytes) async {
    if (!_listed) await _look();
    final there = _files[path]?.last;
    final http.Response response;
    if (there != null) {
      response = await _ask(
        () => http.Request(
          'PATCH',
          _uploads('files/${there.id}', {
            'uploadType': 'media',
            'fields': 'id',
          }),
        )..bodyBytes = bytes,
      );
    } else {
      final metadata = jsonEncode(await _metadata(path));
      final mark = 'tabiyomi-${Random().nextInt(1 << 32)}';
      final body = BytesBuilder()
        ..add(
          utf8.encode(
            '--$mark\r\n'
            'Content-Type: application/json; charset=UTF-8\r\n\r\n'
            '$metadata\r\n'
            '--$mark\r\n'
            'Content-Type: application/octet-stream\r\n\r\n',
          ),
        )
        ..add(bytes)
        ..add(utf8.encode('\r\n--$mark--'));
      final whole = body.takeBytes();
      response = await _ask(
        () =>
            http.Request(
                'POST',
                _uploads('files', {'uploadType': 'multipart', 'fields': 'id'}),
              )
              ..headers['Content-Type'] = 'multipart/related; boundary=$mark'
              ..bodyBytes = whole,
      );
    }
    _put(path, _decode(response)['id'] as String, bytes.length);
  }

  @override
  Future<void> upload(String path, File from) async {
    if (!_listed) await _look();
    final there = _files[path]?.last;
    final length = await from.length();
    final metadata = jsonEncode(
      there == null ? await _metadata(path) : <String, Object>{},
    );
    final begun = await _ask(
      () =>
          http.Request(
              there == null ? 'POST' : 'PATCH',
              _uploads(there == null ? 'files' : 'files/${there.id}', {
                'uploadType': 'resumable',
                'fields': 'id',
              }),
            )
            ..headers['Content-Type'] = 'application/json; charset=UTF-8'
            ..headers['X-Upload-Content-Length'] = '$length'
            ..body = metadata,
    );
    final session = Uri.parse(begun.headers['location']!);
    var sent = 0;
    for (var tries = 1; ; tries++) {
      try {
        final response = await _ask(() {
          final request = http.StreamedRequest('PUT', session)
            ..contentLength = length - sent;
          if (sent > 0) {
            request.headers['Content-Range'] =
                'bytes $sent-${length - 1}/$length';
          }
          from
              .openRead(sent)
              .listen(
                request.sink.add,
                onError: request.sink.addError,
                onDone: request.sink.close,
                cancelOnError: true,
              );
          return request;
        }, also: const {308});
        if (response.statusCode != 308) {
          return _put(path, _decode(response)['id'] as String, length);
        }
        sent = _taken(response);
      } on SyncHostUnreachable {
        if (tries >= _tries) rethrow;
        // Where it broke off.
        final state = await _ask(
          () =>
              http.Request('PUT', session)
                ..headers['Content-Range'] = 'bytes */$length',
          also: const {308},
        );
        if (state.statusCode != 308) {
          return _put(path, _decode(state)['id'] as String, length);
        }
        sent = _taken(state);
      }
      if (tries >= _tries) {
        throw const StorageRefused(StorageProblem.other, 308);
      }
    }
  }

  /// How many bytes Drive says it has of an upload.
  static int _taken(http.Response response) {
    final range = response.headers['range'];
    return range == null ? 0 : int.parse(range.split('-').last) + 1;
  }

  @override
  Future<void> move(String from, String to) async {
    final file = await _at(from);
    final old = _files[to] ?? const <_Entry>[];
    final at = to.lastIndexOf('/');
    await _ask(
      () => http.Request('PATCH', _api('files/${file.id}', {'fields': 'id'}))
        ..headers['Content-Type'] = 'application/json; charset=UTF-8'
        ..body = jsonEncode({'name': to.substring(at + 1)}),
    );
    for (final entry in old) {
      await _remove(entry.id);
    }
    _files.remove(from);
    _put(to, file.id, file.size);
  }

  @override
  Future<void> delete(String path) async {
    if (!_listed || _files[path] == null) await _look();
    for (final entry in _files.remove(path) ?? const <_Entry>[]) {
      await _remove(entry.id);
    }
  }

  Future<void> _remove(String id) =>
      _ask(() => http.Request('DELETE', _api('files/$id')), also: const {404});

  Future<Map<String, dynamic>> _json(
    String method,
    Uri url, {
    Map<String, Object>? body,
  }) async => _decode(
    await _ask(() {
      final request = http.Request(method, url);
      if (body != null) {
        request
          ..headers['Content-Type'] = 'application/json; charset=UTF-8'
          ..body = jsonEncode(body);
      }
      return request;
    }),
  );

  static Map<String, dynamic> _decode(http.Response response) {
    try {
      return jsonDecode(utf8.decode(response.bodyBytes))
          as Map<String, dynamic>;
    } on FormatException {
      // A sign-in page of a hotel's network, say.
      throw StorageRefused(StorageProblem.other, response.statusCode);
    }
  }

  /// [_send] with the whole answer at hand.
  Future<http.Response> _ask(
    http.BaseRequest Function() request, {
    Set<int> also = const {},
  }) async {
    final response = await _send(request, also: also);
    try {
      return await http.Response.fromStream(response);
    } catch (error, stack) {
      Error.throwWithStackTrace(SyncHostUnreachable(error), stack);
    }
  }

  /// Sends what [build] makes, signed in, again after the pause Google asks
  /// for. Gives a success or a status of [also]; throws otherwise.
  Future<http.StreamedResponse> _send(
    http.BaseRequest Function() build, {
    Set<int> also = const {},
  }) async {
    var fresh = false;
    for (var tries = 1; ; tries++) {
      final token = await _tokens.access(fresh: fresh);
      final request = build()
        ..followRedirects = false
        ..headers['Authorization'] = 'Bearer $token';
      final http.StreamedResponse response;
      try {
        response = await _client.send(request);
      } catch (error, stack) {
        Error.throwWithStackTrace(SyncHostUnreachable(error), stack);
      }
      final status = response.statusCode;
      if (status >= 200 && status < 300 || also.contains(status)) {
        return response;
      }
      final text = await response.stream.bytesToString().catchError(
        (Object _) => '',
      );
      if (status == 401) {
        if (fresh) throw signInAgain;
        fresh = true;
        continue;
      }
      final full = text.contains('storageQuotaExceeded');
      final busy =
          !full &&
          (status == 429 || status == 403 && text.contains('ateLimitExceeded'));
      if ((busy || status >= 500) && tries < _tries) {
        final asked = int.tryParse(response.headers['retry-after'] ?? '');
        await _wait(Duration(seconds: asked ?? 1 << (tries - 1)));
        continue;
      }
      throw StorageRefused(switch (status) {
        _ when full => StorageProblem.full,
        _ when busy => StorageProblem.busy,
        403 => StorageProblem.forbidden,
        404 => StorageProblem.notFound,
        _ => StorageProblem.other,
      }, status);
    }
  }
}

class _Entry {
  _Entry(
    this.id,
    this.name, {
    this.folder = false,
    this.parent,
    this.size = 0,
    DateTime? modified,
    DateTime? created,
  }) : modified = modified ?? DateTime(0),
       created = created ?? DateTime(0);

  factory _Entry.of(Map<String, dynamic> json) => _Entry(
    json['id'] as String,
    json['name'] as String,
    folder: json['mimeType'] == DriveStorage._folder,
    parent: (json['parents'] as List?)?.firstOrNull as String?,
    size: int.tryParse(json['size'] as String? ?? '') ?? 0,
    modified: DateTime.tryParse(json['modifiedTime'] as String? ?? ''),
    created: DateTime.tryParse(json['createdTime'] as String? ?? ''),
  );

  final String id;
  final String name;
  final bool folder;
  final String? parent;
  final int size;
  final DateTime modified;
  final DateTime created;
}
