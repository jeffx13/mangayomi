import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/learning_options.dart';
import 'package:mangayomi/models/video.dart' as vid;
import 'package:mangayomi/modules/lookup/book_lookup.dart';
import 'package:mangayomi/modules/player/utils/audio_track_label.dart';
import 'package:mangayomi/modules/player/utils/series_picks.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/services/picture_text/picture_reader.dart';
import 'package:mangayomi/services/subtitles/subtitle_file.dart';
import 'package:mangayomi/services/subtitles/subtitle_lines.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/text_decoder.dart';
import 'package:media_kit/media_kit.dart';
import 'package:path/path.dart' as p;

/// mpv as far as the lines need it.
abstract class LinesMpv {
  Future<String> get(String property);
  Future<void> set(String property, String value);
  Future<void> command(List<String> command);
}

class NativeLinesMpv implements LinesMpv {
  NativeLinesMpv(this.player);
  final NativePlayer player;

  @override
  Future<String> get(String property) => player.getProperty(property);
  @override
  Future<void> set(String property, String value) =>
      player.setProperty(property, value);
  @override
  Future<void> command(List<String> command) => player.command(command);
}

/// Builds what the lines ask mpv through; tests give one that answers itself.
final linesMpvProvider = Provider<LinesMpv? Function(Player player)>(
  (ref) =>
      (player) => switch (player.platform) {
        final NativePlayer mpv => NativeLinesMpv(mpv),
        _ => null,
      },
);

/// Reads the words of a picture; tests give what one holds.
final pictureReadProvider = Provider((ref) => readPicture);

/// How much of the first subtitle's lines can be had: all of them, those that
/// have played where they are inside the video, none where they are pictures
/// or no subtitle is on.
enum LinesFound { all, soFar, pictures, none }

typedef FirstLines = ({LinesFound found, List<SubtitleLine> lines});

/// A subtitle track that can stand on a line: one mpv holds, or a source's
/// file it has yet to be given.
typedef LineTrack = ({
  String? id,
  String? title,
  String? language,
  String? file,
  String? codec,
  bool external,
});

/// The word marked in a line, by its place in the line's text.
typedef LineWord = ({bool second, int start, int end, String line});

/// What the app itself does with a player's subtitle lines: the second line,
/// drawing them in place of mpv where a word can be tapped, and the word card.
class PlayerLines extends ChangeNotifier {
  PlayerLines({
    required this.player,
    required this.picks,
    required this.useLibass,
    required this.learning,
    this.mpv,
  }) {
    _of[player] = this;
    picks.addListener(update);
    _subscriptions = [
      player.stream.subtitle.listen(_read),
      player.stream.tracks.listen((_) => update()),
      player.stream.track.listen((_) => update()),
      player.stream.duration.listen((_) => update()),
      player.stream.playing.listen(_playing),
    ];
  }

  static final _of = Expando<PlayerLines>();
  static PlayerLines? of(Player player) => _of[player];

  final Player player;
  final SeriesPicks picks;
  final bool useLibass;
  final LearningOptions Function() learning;

  /// Null where the player is not mpv.
  final LinesMpv? mpv;

  late final List<StreamSubscription<Object?>> _subscriptions;

  int? _episode;
  List<vid.Track> get _sources => _video?.subtitles ?? const [];

  vid.Video? _video;
  bool _inPip = false, _soundOnly = false, _disposed = false;

  /// Whether the app draws the lines, in mpv's place.
  bool get appDraws => _appDraws;
  bool _appDraws = false;

  /// Whether the first line is pictures, which only mpv draws.
  bool get firstByMpv => _firstByMpv;
  bool _firstByMpv = false;

  /// The track on the second line, and whether it is timed by itself.
  LineTrack? get second => _second;
  LineTrack? _second;
  bool get ownTiming => _ownTiming;
  bool _ownTiming = false;

  /// Whether mpv was told to hide the first line.
  bool _hidden = false;

  /// The episode in the player and what stands around it.
  void follow({
    required int? episode,
    required vid.Video video,
    required bool inPip,
    required bool soundOnly,
  }) {
    if (episode != _episode) {
      _pickedId = null;
      close();
      cover();
      _seen.clear();
      _heard.clear();
      _files.clear();
      heard.value++;
    }
    _episode = episode;
    _video = video;
    _inPip = inPip;
    _soundOnly = soundOnly;
    unawaited(update());
  }

  Future<void>? _updating;
  bool _again = false;

  /// Puts mpv and what is drawn in step with the picks and the switches.
  Future<void> update() {
    _again = true;
    return _updating ??= _update().whenComplete(() => _updating = null);
  }

  Future<void> _update() async {
    while (_again && !_disposed) {
      _again = false;
      try {
        await _apply();
      } catch (error, stack) {
        recordError(error, stack: stack, source: 'subtitle lines');
      }
    }
  }

  Future<void> _apply() async {
    final mpv = this.mpv;
    if (mpv == null) return;
    final options = learning();
    final wanted = options.secondSubtitle != null || picks.second != null;
    // Nothing of it is on: mpv is left as it is.
    final redraws =
        options.tapSubtitle || options.hiddenLine || options.plainSubtitles;
    if (!redraws && !wanted && !_hidden && !_appDraws && _second == null) {
      return;
    }
    final shown = !_inPip && !_soundOnly;
    var tracks = await _tracks(mpv);
    // mpv silently refuses a track for the first line that is on the second.
    final asked = player.state.track.subtitle.id;
    if (asked != 'no' && asked == await mpv.get('secondary-sid')) {
      await mpv.set('secondary-sid', 'no');
      await mpv.set('sid', asked);
    }
    final firstId = await mpv.get('current-tracks/sub/id');
    final first = tracks.where((t) => t.id == firstId).firstOrNull;
    var second = !_soundOnly && player.state.duration > Duration.zero
        ? _wantedSecond(tracks, first, options)
        : null;
    if (second != null && second.id == null) {
      final file = await _fileOf(second.file!);
      await mpv.command([
        'sub-add',
        file,
        'auto',
        second.title ?? 'external',
        second.language ?? 'auto',
      ]);
      tracks = await _tracks(mpv);
      second = tracks.where((t) => t.file == file).lastOrNull;
    }
    if (_disposed) return;
    final id = second?.id ?? 'no';
    final held = await mpv.get('secondary-sid');
    if (held != id && !(id == 'no' && held.isEmpty)) {
      await mpv.set('secondary-sid', id);
    }
    final draws = shown && (second != null || redraws);
    final pictures = _isPictures(first?.codec);
    final hide = draws && !pictures;
    if (hide != _hidden) {
      _hidden = hide;
      await mpv.set('sub-visibility', !hide && useLibass ? 'yes' : 'no');
    }
    var own = false;
    if (second != null) {
      await mpv.set('secondary-sub-visibility', 'no');
      own = first != null && !(_ofStream(first) && _ofStream(second));
      final delay = (own ? picks.secondDelayMs : picks.subDelayMs) ?? 0;
      await mpv.set('secondary-sub-delay', '${delay / 1000}');
    }
    if (_disposed) return;
    if (draws != _appDraws ||
        pictures != _firstByMpv ||
        second != _second ||
        own != _ownTiming) {
      _appDraws = draws;
      _firstByMpv = pictures;
      _second = second;
      _ownTiming = own;
      notifyListeners();
    }
  }

  bool _ofStream(LineTrack track) =>
      !track.external || _sources.any((s) => s.label == track.title);

  static bool _isPictures(String? codec) =>
      codec != null &&
      const ['pgs', 'dvd_sub', 'dvb_sub', 'xsub'].any(codec.contains);

  static Future<List<LineTrack>> _tracks(LinesMpv mpv) async {
    final said = await mpv.get('track-list');
    if (said.isEmpty) return const [];
    return [
      for (final track in jsonDecode(said) as List)
        if (track case {'type': 'sub', 'id': final Object id})
          (
            id: '$id',
            title: track['title'] as String?,
            language: track['lang'] as String?,
            file: track['external-filename'] as String?,
            codec: track['codec'] as String?,
            external: track['external'] == true,
          ),
    ];
  }

  LineTrack? _wantedSecond(
    List<LineTrack> tracks,
    LineTrack? first,
    LearningOptions options,
  ) {
    final pick = picks.second;
    if (pick?.off ?? false) return null;
    final picked = tracks
        .where((t) => t.id == _pickedId && t.id != first?.id)
        .firstOrNull;
    if (picked != null) return picked;
    if (pick != null) {
      final added = picks.addedSubtitle(_episode, second: true);
      if (added != null) {
        return tracks.where((t) => t.file == added.id).lastOrNull ??
            (
              id: null,
              title: added.title,
              language: added.language,
              file: added.id,
              codec: null,
              external: true,
            );
      }
    }
    final others = [
      for (final track in tracks)
        if (track.id != first?.id &&
            (first == null ||
                track.title == null ||
                track.title != first.title))
          track,
      for (final source in _sources)
        if (source.label != first?.title &&
            !tracks.any((t) => t.title == source.label) &&
            (source.file?.isNotEmpty ?? false))
          _ofSource(source),
    ];
    if (pick != null) {
      final i = sameTrackIndex(
        [for (final t in others) (title: t.title, language: t.language)],
        pick.title,
        pick.language,
      );
      return i < 0 ? null : others[i];
    }
    final language = options.secondSubtitle;
    if (language == null) return null;
    return others
        .where(
          (t) =>
              audioTrackLanguagesMatch(t.language, language) ||
              audioTrackLanguagesMatch(t.title, language),
        )
        .firstOrNull;
  }

  /// What mpv can be given for a source's track, which may be its very text.
  static Future<String> _fileOf(String track) async {
    if (track.startsWith('http') ||
        track.startsWith('file') ||
        !track.contains('\n')) {
      return track;
    }
    final file = File(
      p.join(
        Directory.systemTemp.path,
        'second-${md5.convert(utf8.encode(track))}.srt',
      ),
    );
    await file.writeAsString(track);
    return file.path;
  }

  /// What the second line can be given: mpv's tracks and the source's.
  Future<List<LineTrack>> choices() async {
    final mpv = this.mpv;
    final tracks = mpv == null ? <LineTrack>[] : await _tracks(mpv);
    final firstId = mpv == null ? '' : await mpv.get('current-tracks/sub/id');
    return [
      for (final track in tracks)
        if (track.id != firstId) track,
      for (final source in _sources)
        if (!tracks.any((t) => t.title == source.label) &&
            (source.file?.isNotEmpty ?? false))
          _ofSource(source),
    ];
  }

  static LineTrack _ofSource(vid.Track source) => (
    id: null,
    title: source.label,
    language: source.label,
    file: source.file,
    codec: null,
    external: true,
  );

  /// The one picked while this page is up, for tracks without a name.
  String? _pickedId;

  /// Puts [track] on the second line for the series; null takes it away.
  Future<void> pickSecond(SubtitleTrack? track, {String? id}) async {
    _pickedId = id;
    picks.forgetSubtitle(_episode, second: true);
    picks.second = track == null
        ? const TrackPick(off: true)
        : TrackPick.subtitle(track);
    await update();
  }

  /// A file of the viewer's own or one found online, kept for this episode.
  Future<void> addSecond(SubtitleTrack track) async {
    final episode = _episode;
    _pickedId = null;
    picks.second = TrackPick.subtitle(track);
    if (episode != null) {
      try {
        final bytes = await File(track.id).readAsBytes();
        await picks.keepSubtitle(episode, bytes, track, second: true);
      } catch (error, stack) {
        recordError(error, stack: stack, source: 'second subtitle');
      }
    }
    await update();
  }

  /// mpv draws the first line while [take] runs, as a screenshot needs.
  Future<T> drawnByMpv<T>(Future<T> Function() take) async {
    final mpv = this.mpv;
    if (mpv == null || !_hidden || !useLibass) return take();
    await mpv.set('sub-visibility', 'yes');
    try {
      return await take();
    } finally {
      await mpv.set('sub-visibility', 'no');
    }
  }

  /// Seeks [by] lines of the first subtitle on or back, 0 to its start.
  Future<void> stepLine(int by) =>
      mpv?.command(['sub-seek', '$by']) ?? Future.value();

  /// Where a time of the subtitle's file is in the video, as it is timed now.
  Duration timeInVideo(Duration time) =>
      time * (picks.subSpeed ?? 1) +
      Duration(milliseconds: picks.subDelayMs ?? 0);

  /// The lines read as they played, of each track, and a count of them.
  final _heard = <String, Map<Duration, SubtitleLine>>{};
  final heard = ValueNotifier(0);
  final _files = <String, List<SubtitleLine>>{};

  /// The first subtitle's lines, as far as they can be had.
  Future<FirstLines> firstLines() async {
    const nothing = <SubtitleLine>[];
    final mpv = this.mpv;
    if (mpv == null) return (found: LinesFound.none, lines: nothing);
    final tracks = await _tracks(mpv);
    final id = await mpv.get('current-tracks/sub/id');
    final first = tracks.where((t) => t.id == id).firstOrNull;
    if (first == null) return (found: LinesFound.none, lines: nothing);
    if (_isPictures(first.codec)) {
      return (found: LinesFound.pictures, lines: nothing);
    }
    final file = first.file;
    var all = known[first.title] ?? _files[file];
    if (all == null && first.external && file != null) {
      try {
        all = _files[file] = parseSubtitleLines(
          decodeText(
            await fetchSubtitle(
              file,
              MClient.httpClient(settings: MClient.downloadSettings),
              video: _video?.url ?? '',
              headers: _video?.headers,
            ),
          ),
        );
      } catch (error, stack) {
        recordError(error, stack: stack, source: 'subtitle lines');
      }
    }
    if (all != null && all.isNotEmpty) {
      return (found: LinesFound.all, lines: all);
    }
    return (
      found: LinesFound.soFar,
      lines: [...?_heard[id]?.values]
        ..sort((a, b) => a.start.compareTo(b.start)),
    );
  }

  Future<void> _collect(String text) async {
    final mpv = this.mpv;
    if (mpv == null) return;
    final id = await mpv.get('current-tracks/sub/id');
    final start = double.tryParse(await mpv.get('sub-start'));
    final end = double.tryParse(await mpv.get('sub-end'));
    if (_disposed || id.isEmpty || start == null) return;
    final from = Duration(milliseconds: (start * 1000).round());
    final lines = _heard[id] ??= {};
    if (lines[from]?.text == text) return;
    lines[from] = (
      start: from,
      end: Duration(milliseconds: ((end ?? start) * 1000).round()),
      text: text,
      second: null,
    );
    heard.value++;
  }

  /// The lines of the files the app has read, by their tracks' titles.
  final known = <String, List<SubtitleLine>>{};

  /// The first lines that have been up, the latest last.
  final _seen = <String>[];

  String _firstText = '';

  void _read(List<String> lines) {
    final text = lines.firstOrNull?.trim() ?? '';
    if (text == _firstText) return;
    _firstText = text;
    if (text.isNotEmpty) {
      _seen.add(text);
      if (_seen.length > 4) _seen.removeAt(0);
      unawaited(_collect(text));
    }
  }

  /// [line] with the lines around it, as far as they are known.
  String around(String line, {bool second = false}) {
    final title = second ? _second?.title : player.state.track.subtitle.title;
    final file = known[title];
    if (file != null) {
      final at = player.state.position;
      var i = file.indexWhere((l) => timeInVideo(l.end) >= at);
      if (i >= 0) {
        return [
          for (var n = i - 2; n <= i + 2; n++)
            if (n >= 0 && n < file.length) file[n].text,
        ].join('\n');
      }
    }
    if (second) return line;
    return [..._seen.where((s) => s != line), line].join('\n');
  }

  /// Whether a covered line is held open.
  bool get revealed => _revealed;
  bool _revealed = false, _ranBeforeReveal = false, _stays = false;

  /// Opens a covered line. A word can be tapped with the same hand where
  /// that is on: the video waits, and the line stays open until it goes on.
  /// A locked player only shows it.
  void reveal({bool locked = false}) {
    if (_revealed) return;
    _revealed = true;
    _stays = learning().tapSubtitle && !locked;
    _ranBeforeReveal = _stays && player.state.playing;
    if (_ranBeforeReveal) unawaited(player.pause());
    notifyListeners();
  }

  /// The finger is off the line again.
  void letGo() {
    if (!_stays) cover();
  }

  void cover() {
    if (!_revealed) return;
    _revealed = _ranBeforeReveal = false;
    notifyListeners();
  }

  void _playing(bool playing) {
    if (!playing) return;
    if (marks.isNotEmpty) {
      marks = const [];
      notifyListeners();
    }
    cover();
  }

  /// A held finger at a place on the screen; true where the words of the
  /// picture are read there instead of the video being sped up.
  bool Function(Offset at)? holdPicture;

  /// The word card that is up.
  final card = ValueNotifier<BookLookup?>(null);
  LineWord? get word => _word;
  LineWord? _word;
  bool _resume = false;

  /// The boxes of a word marked in the picture, in parts of its size.
  List<Rect> marks = const [];

  /// Opens or moves the card; the video waits meanwhile.
  void open(BookLookup lookup, {LineWord? word, List<Rect> marks = const []}) {
    if (card.value == null) {
      _resume = player.state.playing || _ranBeforeReveal;
      if (player.state.playing) unawaited(player.pause());
    }
    _word = word;
    this.marks = marks;
    card.value = lookup;
    notifyListeners();
  }

  /// Closes the card, and the video goes on if it ran before.
  void close() {
    if (card.value == null) return;
    card.value = null;
    _word = null;
    marks = const [];
    if (_resume) unawaited(player.play());
    notifyListeners();
  }

  /// Stopped from outside meanwhile, as by headphones taken out: closing the
  /// card starts nothing.
  void stayPaused() => _resume = _ranBeforeReveal = false;

  /// The frame on screen, without the lines, for a word's Anki card.
  Future<Uint8List?> frame() => player.screenshot(format: 'image/jpeg');

  @override
  void dispose() {
    _disposed = true;
    picks.removeListener(update);
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    card.dispose();
    heard.dispose();
    super.dispose();
  }
}
