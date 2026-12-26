import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';

enum LibraryFilter {
  downloaded,
  unread,
  started,
  bookmarked,
  completed,
  tracking,

  /// Books read to the end; only the novel library has it.
  finished;

  static List<LibraryFilter> of(ItemType itemType) => [
    for (final filter in values)
      if (filter != finished || itemType == ItemType.novel) filter,
  ];
}

class TriStateFilterFields {
  TriStateFilterFields({required this.read, required this.write});

  final int Function(Settings settings, ItemType itemType) read;
  final Settings Function(Settings settings, ItemType itemType, int type) write;
}
