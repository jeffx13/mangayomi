part of 'settings.dart';

enum DebandingType { none, cpu, gpu }

enum AudioChannel {
  auto(mpvName: "auto"),
  autoSafe(mpvName: "auto-safe"),
  mono(mpvName: "mono"),
  stereo(mpvName: "stereo"),
  reverseStereo(mpvName: "pan=[stereo|c0=c1|c1=c0]");

  final String mpvName;

  const AudioChannel({required this.mpvName});
}

enum DisplayType { compactGrid, comfortableGrid, coverOnlyGrid, list }

enum ScaleType {
  fitScreen,
  stretch,
  fitWidth,
  fitHeight,
  originalSize,
  smartFit,
}

enum BackgroundColor { black, grey, white, automatic }

@embedded
class UpdateError {
  int mangaId;
  String name;
  String error;

  /// The name of the `SourceProblem` behind [error], or [notInstalled].
  String? problem;

  static const notInstalled = 'notInstalled';

  UpdateError({
    this.mangaId = 0,
    this.name = '',
    this.error = '',
    this.problem,
  });
  UpdateError.fromJson(Map<String, dynamic> json)
    : mangaId = json['mangaId'] ?? 0,
      name = json['name'] ?? '',
      error = json['error'] ?? '',
      problem = json['problem'];
  Map<String, dynamic> toJson() => {
    'mangaId': mangaId,
    'name': name,
    'error': error,
    'problem': problem,
  };
}

@embedded
class SavedSearch {
  int? sourceId;
  String name;
  String query;
  SavedSearch({this.sourceId, this.name = '', this.query = ''});
  SavedSearch.fromJson(Map<String, dynamic> json)
    : sourceId = json['sourceId'],
      name = json['name'] ?? '',
      query = json['query'] ?? '';
  Map<String, dynamic> toJson() => {
    'sourceId': sourceId,
    'name': name,
    'query': query,
  };
}

@embedded
class MCookie {
  String? host;
  String? cookie;

  /// The user agent the cookies were earned with, where a web view or a proxy
  /// got them.
  String? userAgent;
  MCookie({this.host, this.cookie, this.userAgent});

  MCookie.fromJson(Map<String, dynamic> json) {
    host = json['host'];
    cookie = json['cookie'];
    userAgent = json['userAgent'];
  }

  Map<String, dynamic> toJson() => {
    'host': host,
    'cookie': cookie,
    'userAgent': ?userAgent,
  };
}

@embedded
class SortLibraryManga {
  bool? reverse;
  int? index;
  SortLibraryManga({this.reverse = false, this.index = 0});
  SortLibraryManga.fromJson(Map<String, dynamic> json) {
    index = json['index'];
    reverse = json['reverse'];
  }

  Map<String, dynamic> toJson() => {'index': index, 'reverse': reverse};
}

@embedded
class SortChapter {
  int? mangaId;
  bool? reverse;
  int? index;

  /// Picked by hand. Older versions stored the newest first of every title
  /// opened from its card, which is no choice.
  bool? chosen;
  SortChapter({
    this.mangaId,
    this.reverse = false,
    this.index = 1,
    this.chosen,
  });
  SortChapter.fromJson(Map<String, dynamic> json) {
    index = json['index'];
    mangaId = json['mangaId'];
    reverse = json['reverse'];
    chosen = json['chosen'];
  }

  Map<String, dynamic> toJson() => {
    'index': index,
    'mangaId': mangaId,
    'reverse': reverse,
    'chosen': chosen,
  };
}

@embedded
class ChapterFilterDownloaded {
  int? mangaId;
  int? type;
  ChapterFilterDownloaded({this.mangaId, this.type = 0});
  ChapterFilterDownloaded.fromJson(Map<String, dynamic> json) {
    mangaId = json['mangaId'];
    type = json['type'];
  }

  Map<String, dynamic> toJson() => {'mangaId': mangaId, 'type': type};
}

@embedded
class ChapterFilterUnread {
  int? mangaId;
  int? type;
  ChapterFilterUnread({this.mangaId, this.type = 0});
  ChapterFilterUnread.fromJson(Map<String, dynamic> json) {
    mangaId = json['mangaId'];
    type = json['type'];
  }

  Map<String, dynamic> toJson() => {'mangaId': mangaId, 'type': type};
}

@embedded
class ChapterFilterBookmarked {
  int? mangaId;
  int? type;
  ChapterFilterBookmarked({this.mangaId, this.type = 0});
  ChapterFilterBookmarked.fromJson(Map<String, dynamic> json) {
    mangaId = json['mangaId'];
    type = json['type'];
  }

  Map<String, dynamic> toJson() => {'mangaId': mangaId, 'type': type};
}

@embedded
class ChapterPageurls {
  int? chapterId;
  String? chapterUrl;
  List<String>? urls;
  List<String>? headers;

  ChapterPageurls({this.chapterId, this.urls});
  ChapterPageurls.fromJson(Map<String, dynamic> json) {
    chapterId = json['chapterId'];
    urls = json['urls']?.cast<String>();
    headers = json['headers']?.cast<String>();
  }

  Map<String, dynamic> toJson() => {
    'chapterId': chapterId,
    'urls': urls,
    'headers': headers,
  };
}

@embedded
class PersonalReaderMode {
  int? mangaId;

  @enumerated
  ReaderMode readerMode = ReaderMode.vertical;
  PersonalReaderMode({this.mangaId, this.readerMode = ReaderMode.vertical});

  PersonalReaderMode.fromJson(Map<String, dynamic> json) {
    mangaId = json['mangaId'];
    readerMode = ReaderMode.values[json['readerMode']];
  }

  Map<String, dynamic> toJson() => {
    'mangaId': mangaId,
    'readerMode': readerMode.index,
  };
}

@embedded
class AutoScrollPages {
  int? mangaId;
  double? pageOffset;
  bool? autoScroll;
  AutoScrollPages({
    this.mangaId,
    this.pageOffset = 10,
    this.autoScroll = false,
  });

  AutoScrollPages.fromJson(Map<String, dynamic> json) {
    mangaId = json['mangaId'];
    pageOffset = (json['pageOffset'] as num?)?.toDouble();
    autoScroll = json['autoScroll'];
  }

  Map<String, dynamic> toJson() => {
    'mangaId': mangaId,
    'pageOffset': pageOffset,
    'autoScroll': autoScroll,
  };
}

@embedded
class Repo {
  String? name;
  String? website;
  String? jsonUrl;
  bool? hidden;

  Repo({this.name, this.website, this.jsonUrl, this.hidden});

  Repo.fromJson(Map<String, dynamic> json) {
    name = json['meta']?['name'] ?? json['name'];
    website = json['meta']?['website'] ?? json['website'];
    jsonUrl = json['jsonUrl'];
    hidden = json['hidden'];
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'website': website,
    'jsonUrl': jsonUrl,
    'hidden': hidden,
  };

  @override
  bool operator ==(Object other) {
    return other is Repo &&
        name == other.name &&
        website == other.website &&
        jsonUrl == other.jsonUrl;
  }

  @override
  int get hashCode => Object.hash(name, website, jsonUrl);
}

@embedded
class PersonalPageMode {
  int? mangaId;

  @enumerated
  PageMode pageMode = PageMode.onePage;
  PersonalPageMode({this.mangaId, this.pageMode = PageMode.onePage});

  PersonalPageMode.fromJson(Map<String, dynamic> json) {
    mangaId = json['mangaId'];
    pageMode = PageMode.values[json['pageMode']];
  }

  Map<String, dynamic> toJson() => {
    'mangaId': mangaId,
    'pageMode': pageMode.index,
  };
}

enum ReaderMode {
  vertical,
  ltr,
  rtl,
  verticalContinuous,
  webtoon,
  horizontalContinuous,
  horizontalContinuousRTL,
}

extension ReaderModeExtension on ReaderMode {
  bool get isContinuous => isVerticalContinuous || isHorizontalContinuous;

  bool get isVertical => this == ReaderMode.vertical || isVerticalContinuous;

  bool get isVerticalContinuous =>
      this == ReaderMode.verticalContinuous || this == ReaderMode.webtoon;

  bool get isHorizontalContinuous =>
      this == ReaderMode.horizontalContinuous ||
      this == ReaderMode.horizontalContinuousRTL;

  bool get isRTL =>
      this == ReaderMode.rtl || this == ReaderMode.horizontalContinuousRTL;
}

enum NovelTextAlign { left, center, right, block }

enum PageMode { onePage, doublePage }

@embedded
class FilterScanlator {
  int? mangaId;
  List<String>? scanlators;

  FilterScanlator({this.mangaId, this.scanlators});
  FilterScanlator.fromJson(Map<String, dynamic> json) {
    mangaId = json['mangaId'];
    scanlators = json['scanlators']?.cast<String>();
  }

  Map<String, dynamic> toJson() => {
    'mangaId': mangaId,
    'scanlators': scanlators,
  };
}

@embedded
class L10nLocale {
  String? languageCode;
  String? countryCode;
  L10nLocale({this.languageCode, this.countryCode});

  L10nLocale.fromJson(Map<String, dynamic> json) {
    countryCode = json['countryCode'];
    languageCode = json['languageCode'];
  }

  Map<String, dynamic> toJson() => {
    'countryCode': countryCode,
    'languageCode': languageCode,
  };
}

@embedded
class CustomColorFilter {
  int? a;
  int? r;
  int? g;
  int? b;
  CustomColorFilter({this.a, this.r, this.g, this.b});
  CustomColorFilter.fromJson(Map<String, dynamic> json) {
    a = json['a'];
    r = json['r'];
    g = json['g'];
    b = json['b'];
  }

  Map<String, dynamic> toJson() => {'a': a, 'r': r, 'g': g, 'b': b};
}

@embedded
class PlayerSubtitleSettings {
  int? fontSize;
  bool? useBold;
  bool? useItalic;
  int? textColorA;
  int? textColorR;
  int? textColorG;
  int? textColorB;
  int? borderColorA;
  int? borderColorR;
  int? borderColorG;
  int? borderColorB;
  int? backgroundColorA;
  int? backgroundColorR;
  int? backgroundColorG;
  int? backgroundColorB;
  bool? overrideAssSubtitles;
  PlayerSubtitleSettings({
    this.fontSize = 45,
    this.useBold = true,
    this.useItalic = false,
    this.textColorA = 255,
    this.textColorR = 255,
    this.textColorG = 255,
    this.textColorB = 255,
    this.borderColorA = 255,
    this.borderColorR = 0,
    this.borderColorG = 0,
    this.borderColorB = 0,
    this.backgroundColorA = 0,
    this.backgroundColorR = 0,
    this.backgroundColorG = 0,
    this.backgroundColorB = 0,
    this.overrideAssSubtitles = false,
  });
  PlayerSubtitleSettings.fromJson(Map<String, dynamic> json) {
    fontSize = json['fontSize'];
    useBold = json['useBold'];
    useItalic = json['useItalic'];
    textColorA = json['textColorA'];
    textColorR = json['textColorR'];
    textColorG = json['textColorG'];
    textColorB = json['textColorB'];
    borderColorA = json['borderColorA'];
    borderColorR = json['borderColorR'];
    borderColorG = json['borderColorG'];
    borderColorB = json['borderColorB'];
    backgroundColorA = json['backgroundColorA'];
    backgroundColorR = json['backgroundColorR'];
    backgroundColorG = json['backgroundColorG'];
    backgroundColorB = json['backgroundColorB'];
    overrideAssSubtitles = json['overrideAssSubtitles'];
  }

  Map<String, dynamic> toJson() => {
    'fontSize': fontSize,
    'useBold': useBold,
    'useItalic': useItalic,
    'textColorA': textColorA,
    'textColorR': textColorR,
    'textColorG': textColorG,
    'textColorB': textColorB,
    'borderColorA': borderColorA,
    'borderColorR': borderColorR,
    'borderColorG': borderColorG,
    'borderColorB': borderColorB,
    'backgroundColorA': backgroundColorA,
    'backgroundColorR': backgroundColorR,
    'backgroundColorG': backgroundColorG,
    'backgroundColorB': backgroundColorB,
    'overrideAssSubtitles': overrideAssSubtitles,
  };
}

@embedded
class LocalFolder {
  String? name;
  String? path;

  LocalFolder({this.name, this.path});

  LocalFolder.fromPath({required String path, String? name})
    : this(name: name ?? _nameFromPath(path), path: path);

  LocalFolder.fromJson(dynamic json) {
    if (json is String) {
      path = json;
      name = _nameFromPath(json);
      return;
    }
    if (json is Map) {
      name = json['name'];
      path = json['path'];
    }
  }

  Map<String, dynamic> toJson() => {'name': name, 'path': path};

  static String _nameFromPath(String path) {
    final normalized = path.replaceAll('\\', '/');
    final parts = normalized
        .split('/')
        .where((part) => part.trim().isNotEmpty)
        .toList();
    return parts.isEmpty ? 'Local' : parts.last;
  }
}

/// When a soft page is drawn sharper.
enum SharpenPages { off, automatic, on }

enum ColorFilterBlendMode {
  none,
  multiply,
  screen,
  overlay,
  colorDodge,
  lighten,
  colorBurn,
  darken,
  difference,
  saturation,
  softLight,
  plus,
  exclusion,
}

enum ChapterSwipeAction { toggleBookmark, toggleRead, download, disabled }
