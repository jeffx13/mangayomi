import 'package:mangayomi/eval/model/m_chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/tracker_ids.dart';
import 'package:mangayomi/utils/extensions/string_extensions.dart';

class MManga {
  String? name;

  String? link;

  String? imageUrl;

  String? description;

  String? author;

  String? artist;

  Status? status;

  List<String>? genre;

  List<MChapter>? chapters;

  /// When the next release comes, where the source says: milliseconds since
  /// 1970. Optional; a source may give a number or a text.
  int? nextUpdate;

  /// The title's ids on trackers, where the source knows them: any of
  /// `{"anilist": 1, "mal": 2, "kitsu": 3, "simkl": 4}`. Optional; an id may
  /// be a number or a text.
  Map<String, int>? trackerIds;

  MManga({
    this.author,
    this.artist,
    this.genre,
    this.imageUrl,
    this.link,
    this.name,
    this.status = Status.unknown,
    this.description,
    this.chapters,
    this.nextUpdate,
    this.trackerIds,
  });

  factory MManga.fromJson(Map<String, dynamic> json) {
    return MManga(
      name: json['name'],
      link: json['link'],
      imageUrl: json['imageUrl'],
      description: json['description'],
      author: json['author'],
      artist: json['artist'],
      status: switch (json['status'] as int?) {
        0 => Status.ongoing,
        1 => Status.completed,
        2 => Status.onHiatus,
        3 => Status.canceled,
        4 => Status.publishingFinished,
        _ => Status.unknown,
      },
      genre: (json['genre'] as List?)?.map((e) => e.toString()).toList() ?? [],
      chapters: json['chapters'] != null
          ? (json['chapters'] as List).map((e) => MChapter.fromJson(e)).toList()
          : json['episodes'] != null
          ? (json['episodes'] as List).map((e) => MChapter.fromJson(e)).toList()
          : [],
      nextUpdate: millisOf(json['nextUpdate']),
      trackerIds: trackerIdsFrom(json['trackerIds']),
    );
  }

  static int? millisOf(Object? value) => switch (value) {
    final num millis => millis.toInt(),
    final String text => int.tryParse(text.trim()),
    _ => null,
  };

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'link': link,
      'imageUrl': imageUrl,
      'description': description,
      'author': author,
      'artist': artist,
      'status': status.toString().substringAfter("."),
      'genre': genre,
      'chapters': chapters!.map((e) => e.toJson()).toList(),
      'nextUpdate': nextUpdate,
      'trackerIds': trackerIds,
    };
  }
}
