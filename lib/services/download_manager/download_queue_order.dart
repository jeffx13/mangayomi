import 'package:mangayomi/models/download.dart';
import 'package:mangayomi/repositories/settings_repository.dart';

/// The manual order of the queue, by download (= chapter) id; ids not in it
/// come after, so new downloads join the end.
class DownloadQueueOrder {
  /// The saved priority order (Download ids), or an empty list if none.
  static List<int> get order =>
      settingsRepository.current.downloadQueueOrder ?? const [];

  /// Persists [ids] as the new priority order.
  static Future<void> setOrder(List<int> ids) =>
      settingsRepository.update((s) => s.downloadQueueOrder = ids);

  /// Manual order, then id, which follows chapter number. Screen, processor and
  /// gate all sort by this.
  static int Function(int id) positions() {
    final ord = order;
    final rank = <int, int>{for (var i = 0; i < ord.length; i++) ord[i]: i};
    return (id) => rank[id] ?? ord.length + id;
  }

  /// [ids] with the ones [moved] picks taken to the top or the bottom,
  /// keeping their order among themselves, and the rest theirs.
  static List<int> move(
    List<int> ids,
    bool Function(int id) moved, {
    required bool toTop,
  }) {
    final group = ids.where(moved).toList();
    final rest = ids.where((id) => !moved(id)).toList();
    return toTop ? [...group, ...rest] : [...rest, ...group];
  }

  /// Returns [items] in queue order (see [positions]).
  static List<Download> sorted(List<Download> items) {
    final position = positions();
    return [...items]
      ..sort((a, b) => position(a.id ?? 0).compareTo(position(b.id ?? 0)));
  }
}
