import 'dart:math';

import 'package:mangayomi/models/changed.dart';
import 'package:mangayomi/repositories/category_repository.dart';
import 'package:mangayomi/repositories/changed_part_repository.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/history_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/repositories/track_repository.dart';
import 'package:mangayomi/repositories/update_repository.dart';
import 'package:mangayomi/repositories/vocabulary_repository.dart';

/// Told after this device's rows, never with them: the host gives a row made
/// anew the deleted one's id, and what has its id here again stays.
class UntoldRemovals {
  UntoldRemovals.read() {
    for (final part in changedPartRepository.getAll()) {
      _parts.add(part.id!);
      final entity = _entities[part.actionType];
      final id = part.clientId;
      // Without an id it never went up.
      if (entity != null && id != null) (_ids[entity] ??= {}).add(id);
    }
  }

  static const _entities = {
    ActionType.removeCategory: 'categories',
    ActionType.removeItem: 'manga',
    ActionType.removeChapter: 'chapters',
    ActionType.removeTrack: 'tracks',
    ActionType.removeHistory: 'histories',
    ActionType.removeUpdate: 'updates',
    ActionType.removeWord: 'words',
  };

  final _parts = <int>[];
  final _ids = <String, Set<int>>{};

  /// Whether something came back under its old id. The host has more of it
  /// than it would send: what this device had before it was deleted.
  bool get anyCameBack =>
      _ids.entries.any((kind) => kind.value.any((id) => _isHere(kind.key, id)));

  static bool _isHere(String entity, int id) =>
      switch (entity) {
        'categories' => categoryRepository.getByClientId(id),
        'manga' => mangaRepository.getByClientId(id),
        'chapters' => chapterRepository.getByClientId(id),
        'tracks' => trackRepository.getByClientId(id),
        'histories' => historyRepository.getByClientId(id),
        'updates' => updateRepository.getByClientId(id),
        _ => vocabularyRepository.getByClientId(id),
      } !=
      null;

  bool _gone(String entity, Object? id) =>
      (_ids[entity]?.contains(id) ?? false) && !_isHere(entity, id as int);

  /// Whether the host's [row] is of something deleted here.
  bool holds(String entity, Map<String, dynamic> row) =>
      _gone(entity, row['clientId']);

  /// Whether the title the host's [row] belongs to was deleted here.
  bool holdsTitleOf(Map<String, dynamic> row) =>
      _gone('manga', row['mangaClientId']);

  /// The requests that tell the host, each with at most [maxRows] ids of a
  /// kind.
  List<Map<String, dynamic>> requests(int maxRows) {
    final requests = <Map<String, dynamic>>[];
    for (final MapEntry(key: entity, value: ids) in _ids.entries) {
      final gone = [
        for (final id in ids)
          if (!_isHere(entity, id)) id,
      ];
      for (var at = 0; at < gone.length; at += maxRows) {
        final request = at ~/ maxRows;
        if (requests.length <= request) requests.add({'deleted': {}});
        (requests[request]['deleted'] as Map)[entity] = gone.sublist(
          at,
          min(at + maxRows, gone.length),
        );
      }
    }
    return requests;
  }

  /// The host has been told; what was deleted meanwhile waits.
  Future<void> clear() => changedPartRepository.deleteIds(_parts);
}
