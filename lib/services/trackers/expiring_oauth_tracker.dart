import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:mangayomi/eval/model/m_bridge.dart';
import 'package:mangayomi/models/oauth.dart';
import 'package:mangayomi/providers/track_providers.dart';
import 'package:mangayomi/utils/localized_message.dart';

/// Access token handling for trackers whose OAuth tokens expire and are
/// renewed with a refresh token (MyAnimeList, Trakt).
///
/// Only one refresh runs at a time, and callers wait for it. A refresh the
/// tracker rejects signs the account out; other failures don't.
mixin ExpiringOAuthTracker {
  int get syncId;
  dynamic get widgetRef;

  /// Shown in the "token expired" message.
  String get trackerName;

  /// Exchanges [expired]'s refresh token for a new token; null when the
  /// tracker rejected it (400 or 401), and throws for any other failure.
  @protected
  Future<OAuth?> refreshOAuth(OAuth expired);

  /// Stores a refreshed token on the signed-in account. The refresh token it
  /// replaces is spent, so nothing that can fail runs before this.
  @protected
  Future<void> saveRefreshedOAuth(OAuth oAuth) async {
    final account = widgetRef.read(tracksProvider(syncId: syncId));
    if (account == null) return;
    await widgetRef
        .read(tracksProvider(syncId: syncId).notifier)
        .login(account..oAuth = jsonEncode(oAuth.toJson()));
  }

  /// An [OAuth] from a token response, with `expires_in` turned into an
  /// absolute expiry and the client id that issued it.
  @protected
  OAuth buildExpiringOAuth(Map<String, dynamic> json, String clientId) {
    return OAuth.fromJson(json)
      ..expiresIn = DateTime.now()
          .add(Duration(seconds: json['expires_in']))
          .millisecondsSinceEpoch
      ..clientId = clientId;
  }

  /// Refreshes in progress, by tracker: callers wait for the running one.
  static final _refreshes = <int, Future<String>>{};

  /// The access token, refreshed first if it expired; a refresh in progress
  /// is shared.
  @protected
  Future<String> getAccessToken() async {
    final track = widgetRef.read(tracksProvider(syncId: syncId));
    final oAuth = OAuth.fromJson(
      jsonDecode(track!.oAuth!) as Map<String, dynamic>,
    );
    final expiresIn = DateTime.fromMillisecondsSinceEpoch(oAuth.expiresIn!);
    if (DateTime.now().isBefore(expiresIn)) return oAuth.accessToken!;
    return _refreshes[syncId] ??= _refresh(oAuth).whenComplete(() {
      _refreshes.remove(syncId);
    });
  }

  /// Signs out only when the tracker rejected the refresh token: a server or
  /// network failure throws, and the next call retries. The refreshing flag
  /// is cleared either way.
  Future<String> _refresh(OAuth expired) async {
    final tracks = widgetRef.read(tracksProvider(syncId: syncId).notifier);
    await tracks.setRefreshing(true);
    try {
      final refreshed = await refreshOAuth(expired);
      if (refreshed == null) {
        await tracks.logout();
        botToast(
          localizedMessage((l10n) => l10n.tracker_token_expired(trackerName)),
        );
        throw Exception("Token expired");
      }
      await saveRefreshedOAuth(refreshed);
      return refreshed.accessToken!;
    } finally {
      await tracks.setRefreshing(false);
    }
  }
}
