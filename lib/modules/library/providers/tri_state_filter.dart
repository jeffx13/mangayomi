import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';

enum LibraryFilter {
  downloaded,
  unread,
  started,
  bookmarked,
  completed,
  tracking,
}

class TriStateFilterFields {
  TriStateFilterFields({required this.read, required this.write});

  final int Function(Settings settings, ItemType itemType) read;
  final Settings Function(Settings settings, ItemType itemType, int type) write;
}
