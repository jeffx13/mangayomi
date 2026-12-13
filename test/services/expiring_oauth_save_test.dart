import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/oauth.dart';
import 'package:mangayomi/models/track_preference.dart';
import 'package:mangayomi/providers/track_providers.dart';
import 'package:mangayomi/services/trackers/expiring_oauth_tracker.dart';

class _FakeTracks extends Tracks {
  _FakeTracks(this.account, this.saved);
  final TrackPreference account;
  final List<TrackPreference> saved;
  static int loggedOut = 0;

  @override
  TrackPreference? build({required int? syncId}) => account;

  @override
  Future<void> login(TrackPreference trackPreference) async =>
      saved.add(trackPreference);

  @override
  Future<void> setRefreshing(bool refreshing) async {}

  @override
  Future<void> logout() async => loggedOut++;
}

class _Tracker with ExpiringOAuthTracker {
  _Tracker(this.widgetRef);
  @override
  final dynamic widgetRef;
  @override
  int get syncId => 7;
  @override
  String get trackerName => 'Test';
  int refreshes = 0;
  Future<OAuth?> Function() onRefresh = () async => null;

  @override
  Future<OAuth?> refreshOAuth(OAuth expired) {
    refreshes++;
    return onRefresh();
  }

  Future<void> save(OAuth oAuth) => saveRefreshedOAuth(oAuth);
  Future<String> token() => getAccessToken();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'a refreshed token is stored on the account without any request',
    () async {
      final saved = <TrackPreference>[];
      final account = TrackPreference(
        syncId: 7,
        username: 'mal-user',
        displayName: 'Mal User',
        avatarUrl: 'https://example.com/a.png',
        prefs: 'p',
        oAuth: '{"access_token":"old"}',
      );
      final container = ProviderContainer(
        overrides: [
          tracksProvider(syncId: 7)
              .overrideWith(() => _FakeTracks(account, saved)),
        ],
      );
      addTearDown(container.dispose);

      await _Tracker(container)
          .save(OAuth(accessToken: 'new', refreshToken: 'r2'));

      expect(saved, hasLength(1));
      expect(saved.single.username, 'mal-user');
      expect(saved.single.displayName, 'Mal User');
      expect(saved.single.avatarUrl, 'https://example.com/a.png');
      expect(saved.single.prefs, 'p');
      final stored = jsonDecode(saved.single.oAuth!) as Map<String, dynamic>;
      expect(stored['access_token'], 'new');
      expect(stored['refresh_token'], 'r2');
    },
  );

  group('an expired access token', () {
    Future<(_Tracker, List<TrackPreference>)> expired() async {
      _FakeTracks.loggedOut = 0;
      final saved = <TrackPreference>[];
      final account = TrackPreference(
        syncId: 7,
        oAuth: '{"access_token":"old","refresh_token":"r1","expires_in":1}',
      );
      final container = ProviderContainer(
        overrides: [
          tracksProvider(syncId: 7)
              .overrideWith(() => _FakeTracks(account, saved)),
        ],
      );
      addTearDown(container.dispose);
      return (_Tracker(container), saved);
    }

    test('is refreshed once for callers that arrive together', () async {
      final (tracker, saved) = await expired();
      tracker.onRefresh = () async {
        await Future<void>.delayed(const Duration(milliseconds: 20));
        return OAuth(accessToken: 'new', refreshToken: 'r2');
      };

      final tokens = await Future.wait([tracker.token(), tracker.token()]);

      expect(tokens, ['new', 'new']);
      expect(tracker.refreshes, 1);
      expect(saved, hasLength(1));
    });

    test(
      'keeps the account when the refresh fails for another reason',
      () async {
        final (tracker, saved) = await expired();
        tracker.onRefresh = () async => throw Exception('HTTP 500');

        await expectLater(tracker.token(), throwsException);

        expect(_FakeTracks.loggedOut, 0);
        expect(saved, isEmpty);
      },
    );

    test(
      'signs the account out when the tracker rejects the refresh token',
      () async {
        final (tracker, saved) = await expired();

        await expectLater(tracker.token(), throwsException);

        expect(_FakeTracks.loggedOut, 1);
        expect(saved, isEmpty);
      },
    );
  });
}
