import 'package:matcher/expect.dart';

import '../../mangayomi_sync.dart';
import 'sync_suite.dart';

/// What the engine relies on a store for.
extension StoreCases on SyncSuite {
  void storeCases() {
    StoredRow row(
      String entity,
      int clientId, {
      int receivedAt = 1,
      bool deleted = false,
      String? key,
      int? parent,
    }) => StoredRow(
      entity: entity,
      clientId: clientId,
      receivedAt: receivedAt,
      updatedAt: 1,
      deleted: deleted,
      naturalKey: key,
      parentClientId: parent,
      data: deleted ? null : '{}',
    );

    test('store: a row is replaced under its entity and clientId', () {
      store.transaction(() {
        store.put(row('manga', 1, receivedAt: 5));
        store.put(row('manga', 1, receivedAt: 6, key: 'k'));
        store.put(row('chapters', 1, receivedAt: 7));
      });
      expect(store.get('manga', 1)!.receivedAt, 6);
      expect(store.get('manga', 1)!.naturalKey, 'k');
      expect(store.get('chapters', 1)!.receivedAt, 7);
      expect(store.get('manga', 2), isNull);
    });

    test('store: a failed transaction keeps nothing it wrote', () {
      store.transaction(() => store.put(row('manga', 1)));
      expect(
        () => store.transaction(() {
          store.put(row('manga', 2));
          store.put(row('manga', 1, receivedAt: 9));
          throw StateError('stop');
        }),
        throwsA(isA<StateError>()),
      );
      expect(store.get('manga', 2), isNull);
      expect(store.get('manga', 1)!.receivedAt, 1);
    });

    test('store: changes come oldest first, after the cursor, limited', () {
      store.transaction(() {
        for (final (id, at) in [(1, 30), (2, 10), (3, 20), (4, 40)]) {
          store.put(row('manga', id, receivedAt: at));
        }
        store.put(row('manga', 5, receivedAt: 25, deleted: true));
        store.put(row('chapters', 6, receivedAt: 15, deleted: true));
      });
      final page = store.changes(
        entity: 'manga',
        deleted: false,
        after: 10,
        limit: 2,
      );
      expect([for (final r in page) r.clientId], [3, 1]);
      expect(store.countChanges(entity: 'manga', deleted: false, after: 10), 3);
      final tombstones = store.changes(deleted: true, after: 0, limit: 10);
      expect([for (final r in tombstones) r.clientId], [6, 5]);
      expect(store.countChanges(deleted: true, after: 20), 1);
    });

    test('store: natural keys and children only find live rows', () {
      store.transaction(() {
        store.put(row('manga', 1, key: 'a', deleted: true));
        store.put(row('manga', 2, key: 'a'));
        store.put(row('chapters', 3, parent: 2));
        store.put(row('chapters', 4, parent: 2, deleted: true));
        store.put(row('tracks', 5, parent: 2));
      });
      expect(
        [for (final r in store.liveByNaturalKey('manga', 'a')) r.clientId],
        [2],
      );
      expect(store.liveByNaturalKey('manga', 'b'), isEmpty);
      expect(store.liveByNaturalKey('chapters', 'a'), isEmpty);
      expect(
        [for (final r in store.liveChildren('chapters', 2)) r.clientId],
        [3],
      );
    });

    test('store: text survives as stored, separators and all', () {
      const text = 'a\u001fb\u0000c é 漫画 🙂';
      store.transaction(
        () => store.put(
          StoredRow(
            entity: 'manga',
            clientId: 1,
            receivedAt: 1,
            updatedAt: 1,
            naturalKey: 'MANGA\u001fsrc\u001f/x',
            data: '{"name":"$text"}',
          ),
        ),
      );
      expect(store.get('manga', 1)!.data, '{"name":"$text"}');
      expect(
        store
            .liveByNaturalKey('manga', 'MANGA\u001fsrc\u001f/x')
            .single
            .clientId,
        1,
      );
    });
  }
}
