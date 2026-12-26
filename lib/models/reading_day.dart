import 'package:isar_community/isar.dart';
import 'package:mangayomi/models/manga.dart';

part 'reading_day.g.dart';

/// What one device read, watched or listened to of one title on one day. Only
/// the device that made a row adds to it, so that devices add up. Synced as
/// `readingDays`.
@collection
@Name('ReadingDay')
class ReadingDay {
  Id? id;

  @Index()
  int? clientId;

  /// The local date as 20261225.
  @Index()
  int day;

  @enumerated
  ItemType itemType;

  /// The title is kept by value, so the day outlives it.
  String name;
  String? source;
  String? link;
  String lang;

  /// An audiobook: listened to, not read.
  bool audio;

  int seconds;

  /// Characters of Chinese, Japanese and Korean read, and words of the rest.
  int characters;
  int words;

  /// The addresses of the episodes watched.
  List<String> episodes;

  @Index()
  int? updatedAt;

  /// Made here, so added to here; never sent or saved.
  bool own;

  ReadingDay({
    this.id = Isar.autoIncrement,
    this.clientId,
    required this.day,
    this.itemType = ItemType.manga,
    this.name = '',
    this.source,
    this.link,
    this.lang = '',
    this.audio = false,
    this.seconds = 0,
    this.characters = 0,
    this.words = 0,
    this.episodes = const [],
    this.updatedAt,
    this.own = false,
  });

  /// [day] of a time on this device's clock.
  static int dayOf(DateTime time) =>
      time.year * 10000 + time.month * 100 + time.day;

  static DateTime dateOf(int day) =>
      DateTime(day ~/ 10000, day ~/ 100 % 100, day % 100);

  ReadingDay.fromJson(Map<String, dynamic> json)
    : this(
        clientId: json['clientId'],
        day: json['day'] ?? 0,
        itemType: ItemType.values[json['itemType'] ?? 0],
        name: json['name'] ?? '',
        source: json['source'],
        link: json['link'],
        lang: json['lang'] ?? '',
        audio: json['audio'] ?? false,
        seconds: json['seconds'] ?? 0,
        characters: json['characters'] ?? 0,
        words: json['words'] ?? 0,
        episodes: (json['episodes'] as List?)?.cast<String>().toList() ?? [],
        updatedAt: json['updatedAt'],
      );

  Map<String, dynamic> toJson() => {
    'clientId': clientId,
    'day': day,
    'itemType': itemType.index,
    'name': name,
    'source': source,
    'link': link,
    'lang': lang,
    'audio': audio,
    'seconds': seconds,
    'characters': characters,
    'words': words,
    'episodes': episodes,
    'updatedAt': updatedAt ?? 0,
  };
}
