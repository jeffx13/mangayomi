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
/// tracker refuses logs the account out; one that fails otherwise does not.
mixin ExpiringOAuthTracker {
  int get syncId;
  dynamic get widgetRef;

  /// Shown in the "token expired" message.
  String get trackerName;

  /// Trades [expired]'s refresh token for a new token; null when the
  /// tracker refused it (400 or 401), a throw for any other failure.
  @protected
  Future<OAuth?> refreshOAuth(OAuth expired);

  /// Stores a refreshed token along with the account it belongs to.
  @protected
  Future<void> saveRefreshedOAuth(OAuth oAuth);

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

  /// Refreshes under way, by tracker: callers wait for the one running.
  static final _refreshes = <int, Future<String>>{};

  /// The access token, renewed first once it expired. [bypass] is kept for
  /// the startup check; a refresh under way is shared either way.
  @protected
  Future<String> getAccessToken({bool bypass = false}) async {
    final track = widgetRef.read(tracksProvider(syncId: syncId));
    final oAuth = OAuth.fromJson(
      jsonDecode(track!.oAuth!) as Map<String, dynamic>,
    );
    final expiresIn = DateTime.fromMillisecondsSinceEpoch(oAuth.expiresIn!);
    if (DateTime.now().isBefore(expiresIn)) return oAuth.accessToken!;
    return _refreshes[syncId] ??= _refresh(oAuth)
        .whenComplete(() => _refreshes.remove(syncId));
  }

  /// Signs out only when the tracker refused the refresh token: a server
  /// or network failure throws, and the next call tries again. The
  /// refreshing flag is cleared whatever happens.
  Future<String> _refresh(OAuth expired) async {
    final tracks = widgetRef.read(tracksProvider(syncId: syncId).notifier);
    tracks.setRefreshing(true);
    try {
      final refreshed = await refreshOAuth(expired);
      if (refreshed == null) {
        tracks.logout();
        botToast(
          localizedMessage((l10n) => l10n.tracker_token_expired(trackerName)),
        );
        throw Exception("Token expired");
      }
      await saveRefreshedOAuth(refreshed);
      return refreshed.accessToken!;
    } finally {
      tracks.setRefreshing(false);
    }
  }
}
