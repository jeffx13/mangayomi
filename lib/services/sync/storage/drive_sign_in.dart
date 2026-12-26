// Signing in to Google for Drive, without Google's own packages: the code
// flow with PKCE, a refresh token kept in the secure storage.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:mangayomi/services/secure_storage.dart';
import 'package:mangayomi/services/sync/storage/drive_ids.dart';
import 'package:mangayomi/services/sync/storage/sync_storage.dart';
import 'package:mangayomi/services/sync/sync_transport.dart';

/// Only what this app made itself.
const driveScope = 'https://www.googleapis.com/auth/drive.file';

class GoogleClient {
  const GoogleClient(this.id, {this.secret});

  final String id;

  /// A desktop client's. An iOS client has none and comes back by its
  /// reversed id; a desktop one comes back to this device's own address.
  final String? secret;

  bool get byScheme => secret == null;

  String get scheme => id.split('.').reversed.join('.');

  /// The platform's client; null while none is set.
  static GoogleClient? of({required bool isIos}) => isIos
      ? googleIosClientId.isEmpty
            ? null
            : const GoogleClient(googleIosClientId)
      : googleDesktopClientId.isEmpty
      ? null
      : const GoogleClient(
          googleDesktopClientId,
          secret: googleDesktopClientSecret,
        );
}

/// Google no longer takes the sign-in, or it did not finish.
const signInAgain = StorageRefused(StorageProblem.expired);

class DriveSignIn {
  const DriveSignIn(this.refreshToken);

  /// Its name in the keychain, under which a locked backup carries it.
  static const key = 'sync_drive';

  final String refreshToken;

  static Future<DriveSignIn?> load() async {
    final stored = await deviceOnlySecureStorage.read(key: key);
    if (stored == null) return null;
    final json = jsonDecode(stored) as Map<String, dynamic>;
    return DriveSignIn(json['refresh'] as String);
  }

  Future<void> save() => deviceOnlySecureStorage.write(
    key: key,
    value: jsonEncode({'refresh': refreshToken}),
  );
}

final _tokenUrl = Uri.https('oauth2.googleapis.com', '/token');

/// Access tokens from a refresh token, one at a time, until they run out.
class DriveTokens {
  DriveTokens(
    this.client,
    this.refreshToken,
    this._http, {
    String? access,
    int lasts = 0,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now {
    if (access != null) _take(access, lasts);
  }

  final GoogleClient client;
  final String refreshToken;
  final http.Client _http;
  final DateTime Function() _now;
  String? _access;
  late DateTime _until;

  void _take(String access, int lasts) {
    _access = access;
    // Renewed a minute early, so none runs out on its way.
    _until = _now().add(Duration(seconds: lasts - 60));
  }

  /// A token to send, [fresh] when the last one was turned down.
  Future<String> access({bool fresh = false}) async {
    if (!fresh && _access != null && _now().isBefore(_until)) return _access!;
    final answer = await _token(_http, {
      'client_id': client.id,
      'client_secret': ?client.secret,
      'refresh_token': refreshToken,
      'grant_type': 'refresh_token',
    });
    _take(answer['access_token'] as String, answer['expires_in'] as int);
    return _access!;
  }
}

Future<Map<String, dynamic>> _token(
  http.Client client,
  Map<String, String> fields,
) async {
  final http.Response response;
  try {
    response = await client.post(_tokenUrl, body: fields);
  } catch (error, stack) {
    Error.throwWithStackTrace(SyncHostUnreachable(error), stack);
  }
  Map<String, dynamic>? body;
  try {
    body = jsonDecode(response.body) as Map<String, dynamic>;
  } on FormatException {
    body = null;
  }
  if (response.statusCode == 200 && body != null) return body;
  if (body?['error'] == 'invalid_grant') throw signInAgain;
  throw StorageRefused(StorageProblem.other, response.statusCode);
}

/// Opens Google's page at [url] and gives the address it came back to, or
/// null when it was left.
typedef OpenSignIn = Future<Uri?> Function(Uri url, String callbackScheme);

/// Signs a person in: [bySheet] for a client that comes back by its scheme,
/// else [open] shows the page in the browser, which comes back to this device.
/// Gives the tokens of the sign-in, not yet kept.
Future<DriveTokens> signInToGoogle(
  GoogleClient client, {
  required http.Client httpClient,
  required OpenSignIn bySheet,
  required Future<bool> Function(Uri url) open,
  required String donePage,
  Future<void>? cancel,
  Random? random,
  Duration patience = const Duration(minutes: 5),
}) async {
  random ??= Random.secure();
  String secret() => base64Url
      .encode([for (var i = 0; i < 32; i++) random!.nextInt(256)])
      .replaceAll('=', '');
  final verifier = secret();
  final state = secret();
  final challenge = base64Url
      .encode(sha256.convert(ascii.encode(verifier)).bytes)
      .replaceAll('=', '');
  HttpServer? server;
  try {
    if (!client.byScheme) {
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    }
    final redirect = server == null
        ? '${client.scheme}:/oauth2redirect'
        : 'http://127.0.0.1:${server.port}';
    final url = Uri.https('accounts.google.com', '/o/oauth2/v2/auth', {
      'client_id': client.id,
      'redirect_uri': redirect,
      'response_type': 'code',
      'scope': driveScope,
      'code_challenge': challenge,
      'code_challenge_method': 'S256',
      'state': state,
    });
    final Uri? back;
    if (server == null) {
      back = await bySheet(url, client.scheme);
    } else {
      back = await _onLoopback(server, url, open, donePage, patience, cancel);
    }
    final code = back?.queryParameters['code'];
    if (code == null || back!.queryParameters['state'] != state) {
      throw const StorageRefused(StorageProblem.notSignedIn);
    }
    final answer = await _token(httpClient, {
      'client_id': client.id,
      'client_secret': ?client.secret,
      'code': code,
      'code_verifier': verifier,
      'grant_type': 'authorization_code',
      'redirect_uri': redirect,
    });
    return DriveTokens(
      client,
      answer['refresh_token'] as String,
      httpClient,
      access: answer['access_token'] as String,
      lasts: answer['expires_in'] as int,
    );
  } finally {
    await server?.close(force: true);
  }
}

Future<Uri?> _onLoopback(
  HttpServer server,
  Uri url,
  Future<bool> Function(Uri url) open,
  String donePage,
  Duration patience,
  Future<void>? cancel,
) async {
  final back = Completer<Uri?>();
  server.listen((request) async {
    // A browser also asks for an icon.
    final answers = request.uri.queryParameters;
    if (!answers.containsKey('code') && !answers.containsKey('error')) {
      request.response.statusCode = 404;
      await request.response.close();
      return;
    }
    request.response.headers.contentType = ContentType.html;
    request.response.write(
      '<!doctype html><meta charset="utf-8"><body>'
      '${const HtmlEscape().convert(donePage)}</body>',
    );
    await request.response.close();
    if (!back.isCompleted) back.complete(request.uri);
  });
  unawaited(
    cancel?.then((_) {
      if (!back.isCompleted) back.complete(null);
    }),
  );
  if (!await open(url)) return null;
  return back.future.timeout(patience, onTimeout: () => null);
}
