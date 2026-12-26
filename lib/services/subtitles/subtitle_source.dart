import 'package:mangayomi/services/episode_query.dart';

/// One subtitle a source offers.
class SubtitleHit {
  SubtitleHit({
    required this.source,
    required this.language,
    required this.name,
    required this.url,
    this.headers = const {},
    this.lengthMs,
    this.downloads,
    this.hearingImpaired = false,
    this.onPage = false,
    this.note = '',
  });

  final SubtitleSourceId source;

  /// The app's code (zh-Hans, zh-Hant, en, ja …), '?' where unknown; put right
  /// once the file's words were read.
  String language;
  final String name;
  final Uri url;
  final Map<String, String> headers;

  /// Where its last line ends, as the source says.
  final int? lengthMs;
  final int? downloads;
  final bool hearingImpaired;

  /// Whether [url] is a page, where only a person is given the file.
  final bool onPage;

  /// What the source says of the file besides, in its own words.
  final String note;

  /// Set by ranking: what is higher stands further up, and why.
  double score = 0;
  bool saysEpisode = false, sameRelease = false, lengthFits = false;

  /// Why it could not be used, once it was tried.
  SubtitleProblem? problem;

  String get format =>
      RegExp(
        r'\.([a-z]{3})$',
        caseSensitive: false,
      ).firstMatch(name)?[1]?.toLowerCase() ??
      '';
}

/// Why a file was not taken: it could not be read, holds next to no lines, or
/// is in another language.
enum SubtitleProblem { broken, fragment, otherLanguage }

/// The services asked. [key] ones are asked only with a key of one's own.
enum SubtitleSourceId {
  openSubtitles('OpenSubtitles'),
  xunlei('Xunlei'),
  gestdown('Addic7ed'),
  kitsunekko('Kitsunekko'),
  subhd('SubHD'),
  subdl('SubDL', key: 'https://subdl.com/panel/api'),
  assrt('assrt.net', key: 'https://assrt.net/user/register.xml'),
  jimaku('Jimaku', key: 'https://jimaku.cc/account');

  const SubtitleSourceId(this.label, {this.key});
  final String label;

  /// Where its key is had; null for one that needs none.
  final String? key;
}

/// The ids and names a title turned out to have.
typedef ShowIds = ({String? imdb, List<String> names, String? chinese});

/// What the sources are asked for.
class SubtitleAsk {
  SubtitleAsk({
    required this.episode,
    required this.languages,
    required this.ids,
    this.length,
  });

  final EpisodeQuery episode;

  /// The wanted languages, the first one first.
  final List<String> languages;

  /// Found once for all; names-based sources need not wait for it.
  final Future<ShowIds> ids;
  final Duration? length;

  bool wants(String language) => languages.contains(language);
}

/// One service: asked, it answers with rows, or fails on its own.
abstract class SubtitleSource {
  SubtitleSourceId get id;

  /// How long it may take.
  Duration get limit => const Duration(seconds: 8);

  Future<List<SubtitleHit>> find(SubtitleAsk ask);
}
