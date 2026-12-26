// An invented Google Drive: the token address and the parts of REST v3 the app
// uses, with the faults Google documents.
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;

class FakeFile {
  FakeFile(this.id, this.name, this.parent, {this.folder = false});

  final String id;
  String name;
  final String? parent;
  final bool folder;
  var bytes = Uint8List(0);
  var time = DateTime(2026);
}

class FakeDrive extends http.BaseClient {
  final files = <String, FakeFile>{};

  /// Method and path of each request.
  final asked = <String>[];

  /// What a listing gives at once.
  var pageSize = 1000;

  /// The access token that is taken; a refresh gives the current one.
  var access = 'access-1';

  /// The refresh token is turned down.
  var revoked = false;

  /// Answered to the next requests, in turn.
  final faults = <(int, String)>[];

  /// Bytes of the next resumable upload that arrive before the line drops.
  int? dropAfter;

  var _ids = 0;
  var _clock = DateTime(2026);
  final _sessions = <String, ({FakeFile file, int length, List<int> got})>{};

  /// What the code of a sign-in was asked for with.
  String? challenge;

  /// A path such as `Tabiyomi/sync/a`, as a person sees it.
  List<String> get paths {
    String of(FakeFile file) => file.parent == null
        ? file.name
        : '${of(files[file.parent]!)}/${file.name}';
    return [
      for (final file in files.values)
        if (!file.folder) of(file),
    ]..sort();
  }

  FakeFile add(String name, String? parent, {bool folder = false}) {
    final file = FakeFile('id${++_ids}', name, parent, folder: folder)
      ..time = _clock = _clock.add(const Duration(seconds: 1));
    return files[file.id] = file;
  }

  http.StreamedResponse _answer(
    int status, [
    Object? body,
    Map<String, String> headers = const {},
  ]) {
    final bytes = body is Uint8List
        ? body
        : utf8.encode(body == null ? '' : jsonEncode(body));
    return http.StreamedResponse(
      Stream.value(bytes),
      status,
      contentLength: bytes.length,
      headers: headers,
    );
  }

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final url = request.url;
    final query = url.queryParameters;
    final body = await request.finalize().toBytes();
    if (url.host == 'oauth2.googleapis.com') {
      final fields = Uri.splitQueryString(utf8.decode(body));
      if (revoked) return _answer(400, {'error': 'invalid_grant'});
      if (fields['grant_type'] == 'authorization_code') {
        final made = base64Url
            .encode(
              sha256.convert(ascii.encode(fields['code_verifier']!)).bytes,
            )
            .replaceAll('=', '');
        if (made != challenge) return _answer(400, {'error': 'invalid_grant'});
      }
      return _answer(200, {
        'access_token': access,
        'refresh_token': 'refresh',
        'expires_in': 3600,
      });
    }
    asked.add('${request.method} ${url.path}');
    if (request.headers['Authorization'] != 'Bearer $access') {
      return _answer(401, {'error': 'authError'});
    }
    if (faults.isNotEmpty) {
      final (status, reason) = faults.removeAt(0);
      return _answer(status, {
        'error': {
          'errors': [
            {'reason': reason},
          ],
        },
      });
    }
    final parts = url.pathSegments;
    if (parts.contains('about')) {
      return _answer(200, {
        'user': {'permissionId': '42'},
      });
    }
    if (url.host == 'upload.example') {
      return _resume(request, url.path, body);
    }
    final upload = parts.first == 'upload';
    final id = parts.last == 'files' ? null : parts.last;
    if (id != null && !files.containsKey(id)) return _answer(404);
    if (upload && query['uploadType'] == 'resumable') {
      final meta = jsonDecode(utf8.decode(body)) as Map<String, dynamic>;
      final file = id != null
          ? files[id]!
          : FakeFile(
              '',
              meta['name'] as String,
              (meta['parents'] as List).first as String,
            );
      final session = 'https://upload.example/${_sessions.length}';
      _sessions[Uri.parse(session).path] = (
        file: file,
        length: int.parse(request.headers['X-Upload-Content-Length']!),
        got: [],
      );
      return _answer(200, null, {'location': session});
    }
    switch (request.method) {
      case 'GET' when id == null:
        final all = files.values.toList();
        final from = int.parse(query['pageToken'] ?? '0');
        final page = all.skip(from).take(pageSize);
        return _answer(200, {
          'files': [
            for (final file in page)
              {
                'id': file.id,
                'name': file.name,
                'mimeType': file.folder
                    ? 'application/vnd.google-apps.folder'
                    : 'application/octet-stream',
                'parents': [file.parent ?? 'my-drive'],
                if (!file.folder) 'size': '${file.bytes.length}',
                'modifiedTime': file.time.toIso8601String(),
                'createdTime': file.time.toIso8601String(),
              },
          ],
          if (from + pageSize < all.length)
            'nextPageToken': '${from + pageSize}',
        });
      case 'GET':
        return _answer(200, files[id]!.bytes);
      case 'DELETE':
        files.remove(id);
        return _answer(204);
      case 'POST' when upload:
        final mark = request.headers['Content-Type']!.split('boundary=').last;
        final text = latin1.decode(body);
        final sections = text.split('--$mark');
        String content(String section) {
          final at = section.indexOf('\r\n\r\n') + 4;
          return section.substring(at, section.length - 2);
        }
        final meta = jsonDecode(
          utf8.decode(latin1.encode(content(sections[1]))),
        ) as Map<String, dynamic>;
        final file = add(
          meta['name'] as String,
          (meta['parents'] as List).first as String,
        )..bytes = latin1.encode(content(sections[2]));
        return _answer(200, {'id': file.id});
      case 'POST':
        final meta = jsonDecode(utf8.decode(body)) as Map<String, dynamic>;
        final file = add(
          meta['name'] as String,
          (meta['parents'] as List?)?.first as String?,
          folder: true,
        );
        return _answer(200, {'id': file.id});
      case 'PATCH' when upload:
        files[id]!
          ..bytes = body
          ..time = _clock = _clock.add(const Duration(seconds: 1));
        return _answer(200, {'id': id});
      case 'PATCH':
        files[id]!.name = (jsonDecode(utf8.decode(body)) as Map)['name'];
        return _answer(200, {'id': id});
      default:
        return _answer(405);
    }
  }

  http.StreamedResponse _resume(
    http.BaseRequest request,
    String session,
    Uint8List body,
  ) {
    final upload = _sessions[session]!;
    final asks = request.headers['Content-Range']?.startsWith('bytes */');
    if (asks != true) {
      if (dropAfter case final cut?) {
        dropAfter = null;
        upload.got.addAll(body.take(cut));
        throw http.ClientException('connection dropped');
      }
      upload.got.addAll(body);
    }
    if (upload.got.length < upload.length) {
      return _answer(308, null, {
        if (upload.got.isNotEmpty) 'range': 'bytes=0-${upload.got.length - 1}',
      });
    }
    var file = upload.file;
    if (file.id.isEmpty) file = add(file.name, file.parent);
    file.bytes = Uint8List.fromList(upload.got);
    return _answer(200, {'id': file.id});
  }
}
