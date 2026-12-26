import 'package:isar_community/isar.dart';
import 'package:mangayomi/models/manga.dart';

/// A title of the source "Demo", in the library unless told otherwise.
Manga testManga({
  int id = Isar.autoIncrement,
  String name = 'Series',
  ItemType itemType = ItemType.manga,
  bool favorite = true,
  String source = 'Demo',
  int? sourceId,
  String lang = 'en',
  String? link,
  String? imageUrl,
  String? author = '',
  String? description = '',
  List<String>? genre,
  List<int>? categories,
  Status status = Status.ongoing,
  bool isLocalArchive = false,
}) => Manga(
  id: id,
  name: name,
  itemType: itemType,
  favorite: favorite,
  source: source,
  sourceId: sourceId,
  lang: lang,
  link: link ?? '/$name',
  imageUrl: imageUrl,
  author: author,
  artist: '',
  description: description,
  genre: genre ?? [],
  categories: categories,
  status: status,
  isLocalArchive: isLocalArchive,
);
