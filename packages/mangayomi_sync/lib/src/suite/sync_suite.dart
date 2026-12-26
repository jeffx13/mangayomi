import 'dart:async';

import '../../mangayomi_sync.dart';

typedef TestBody = FutureOr<void> Function();

/// What the suite's cases share: the caller's `test`, and the store, engine
/// and host clock of the running case.
class SyncSuite {
  SyncSuite(this.test);

  final void Function(String description, TestBody body) test;
  late SyncStore store;
  late int now;
  late SyncEngine engine;

  Map<String, dynamic> manga(
    int clientId, {
    String link = '/title',
    int updatedAt = 10,
    String name = 'Title',
  }) => {
    'clientId': clientId,
    'source': 'Demo',
    'link': link,
    'itemType': 'MANGA',
    'name': name,
    'updatedAt': updatedAt,
  };

  Map<String, dynamic> chapter(
    int clientId,
    int mangaClientId, {
    String url = '/c1',
    int updatedAt = 10,
    bool isRead = false,
  }) => {
    'clientId': clientId,
    'mangaClientId': mangaClientId,
    'name': 'Chapter',
    'url': url,
    'isRead': isRead,
    'updatedAt': updatedAt,
  };

  List<int> ids(Map<String, dynamic> response, String entity) => [
    for (final row in response[entity] as List) row['clientId'] as int,
  ];
}
