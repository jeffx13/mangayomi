import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' as riv;
import 'package:mangayomi/models/skip_times.dart';
import 'package:mangayomi/modules/player/find_subtitles/subtitle_providers.dart';
import 'package:mangayomi/modules/player/mixins/anime_track_selection_mixin.dart';
import 'package:mangayomi/providers/player_state_provider.dart';
import 'package:mangayomi/providers/show_info_provider.dart';
import 'package:mangayomi/services/aniskip.dart';
import 'package:mangayomi/services/discovery/discovery_media.dart';
import 'package:mangayomi/services/marked_times.dart';
import 'package:mangayomi/services/skip_show.dart';
import 'package:mangayomi/services/subtitles/cinemeta.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/log/logger.dart';

enum SkipLookup { off, searching, done, noShow, failed }

/// What came of asking what viewers marked in the episode: the parts [found],
/// and the [show] it was taken for.
typedef SkipReport = ({SkipLookup state, List<SkipSpan> found, String? show});

/// The show an episode is of, as the viewer picked it: an anime of AniList's
/// or any other series.
typedef SkipChoice = ({DiscoveryMedia? anime, CinemetaTitle? series});

/// Follows the position, so it works in picture-in-picture and with the
/// screen off too.
mixin AnimeSkipMixin<T extends riv.ConsumerStatefulWidget>
    on riv.ConsumerState<T>, AnimeTrackSelectionMixin<T> {
  ValueNotifier<Duration> get skipPosition;
  ValueNotifier<Duration?> get skipTotal;

  /// Called in place of skipping an ending that nothing follows.
  void endEpisode();

  /// Seeks what plays.
  void skipSeek(Duration to) => unawaited(trackPlayer.seek(to));

  /// Whether the file is a local recording, with no show to ask about.
  bool get skipsNothing;

  SkipGuide _guide = SkipGuide();
  List<SkipSpan> _found = const [];
  int _lookup = 0;

  /// What a single person marked, for which the show's own times go first.
  List<SkipSpan> _unsure = const [];

  /// Whether there is an answer, or it takes too long to wait for. Until then
  /// the show's own times skip nothing: viewers may know better.
  bool _answered = false;
  late final riv.ProviderSubscription<bool> _aniSkip;
  late final riv.ProviderSubscription<bool> _automatic;

  final ValueNotifier<SkipReport> skipReport = ValueNotifier((
    state: SkipLookup.off,
    found: const [],
    show: null,
  ));

  /// The part playing now, for a button to skip.
  final ValueNotifier<SkipSpan?> skipOffer = ValueNotifier(null);

  /// The part last skipped by itself, and where from.
  final ValueNotifier<({SkipSpan span, Duration from})?> skipUndo =
      ValueNotifier(null);

  /// Every part, in milliseconds, for the timeline to mark.
  final ValueNotifier<List<(int, int)>> skipRanges = ValueNotifier(const []);

  void startSkips() {
    seriesPicks.addListener(_ownTimesSet);
    skipTotal.addListener(_placeSkips);
    _aniSkip = ref.listenManual(
      enableAniSkipStateProvider,
      (_, _) => lookUpSkips(),
    );
    _automatic = ref.listenManual(enableAutoSkipStateProvider, (_, _) {});
  }

  void disposeSkips() {
    _lookup++;
    _aniSkip.close();
    _automatic.close();
    seriesPicks.removeListener(_ownTimesSet);
    skipTotal.removeListener(_placeSkips);
    skipReport.dispose();
    skipOffer.dispose();
    skipUndo.dispose();
    skipRanges.dispose();
  }

  /// Forgets the last episode's, for another in the same player.
  void resetSkips() {
    _lookup++;
    _guide = SkipGuide();
    _found = _unsure = const [];
    _answered = false;
    skipOffer.value = null;
    skipUndo.value = null;
    skipRanges.value = const [];
  }

  /// Asks what viewers marked in the episode.
  Future<void> lookUpSkips() async {
    final lookup = ++_lookup;
    bool current() => mounted && lookup == _lookup;
    void report(
      SkipLookup state, {
      List<SkipSpan> found = const [],
      List<SkipSpan> unsure = const [],
      String? show,
    }) {
      if (!current()) return;
      _found = found;
      _unsure = unsure;
      _answered = state != SkipLookup.searching;
      skipReport.value = (
        state: state,
        found: [...found, ...unsure],
        show: show,
      );
      _placeSkips();
    }

    if (!_aniSkip.read() || skipsNothing) return report(SkipLookup.off);
    report(SkipLookup.searching);
    Timer? patience;
    try {
      final length = await _length();
      if (!current()) return;
      patience = Timer(const Duration(seconds: 8), () {
        if (!current()) return;
        _answered = true;
        _placeSkips();
      });
      var byAnyone = false;
      final (show, times) = await skipTimesOf(
        trackEpisode,
        webInfo: ref.read(webEpisodeInfoStateProvider),
        picked: seriesPicks.show,
        found: seriesPicks.foundShow,
        series: seriesPicks.series,
        aniSkip: (malId, number) => skipTimes(malId, number, length),
        marked: () {
          byAnyone = true;
          return markedTimes(length);
        },
      );
      if (show == null) return report(SkipLookup.noShow);
      bool unsure(SkipSpan span) => byAnyone && span.mixed;
      report(
        SkipLookup.done,
        found: [...times.whereNot(unsure)],
        unsure: [...times.where(unsure)],
        show: show,
      );
    } on StateError {
      // The player closed before it knew the video's length.
    } catch (error, stack) {
      recordError(
        error,
        stack: stack,
        source: 'skip_times',
        level: LogLevel.warning,
      );
      report(SkipLookup.failed);
    } finally {
      patience?.cancel();
    }
  }

  @protected
  Future<List<SkipSpan>> skipTimes(
    int malId,
    int episode,
    Duration length,
  ) async => fetchSkipTimes(
    malId,
    episode,
    length,
    keptIn: await skipTimesDirectory(),
  );

  @protected
  Future<(SkipSeries?, List<SkipSpan>)> markedTimes(Duration length) async =>
      MarkedTimes(
        ref.read(subtitleNetProvider),
        keptIn: await skipTimesDirectory(),
      ).of(trackEpisode, length, picked: seriesPicks.series);

  Future<Duration> _length() async {
    final known = skipTotal.value ?? Duration.zero;
    return known > Duration.zero
        ? known
        : trackPlayer.stream.duration.firstWhere((d) => d > Duration.zero);
  }

  /// How long the show's own opening is: as far as the skip button goes.
  int get openingLength =>
      seriesPicks.introLength ?? ref.read(defaultSkipIntroLengthStateProvider);

  void _placeSkips() {
    final own = seriesPicks;
    _guide.spans = episodeSkips(
      _found,
      skipTotal.value ?? Duration.zero,
      opening: _answered && own.skipOpening
          ? (
              Duration(seconds: own.openingStart),
              Duration(seconds: openingLength),
            )
          : null,
      ending: _answered && own.skipEnding
          ? Duration(seconds: own.endingLength)
          : null,
      endingTail: Duration(seconds: own.endingTail),
      unsure: _unsure,
    );
    skipRanges.value = [
      for (final s in _guide.spans)
        (s.start.inMilliseconds, s.end.inMilliseconds),
    ];
  }

  /// Times set while their part plays don't throw the viewer out of it.
  void _ownTimesSet() {
    final before = skipRanges.value;
    _placeSkips();
    if (!listEquals(before, skipRanges.value)) {
      _guide.stayAt(skipPosition.value);
    }
  }

  /// Skips what is to be skipped at [position], or offers to, and returns
  /// where the episode is over.
  Duration followSkips(Duration position) {
    final total = skipTotal.value ?? Duration.zero;
    if (total <= Duration.zero) return total;
    final automatic = _automatic.read();
    final (:skip, :offer) = _guide.follow(position, automatic: automatic);
    final over = _guide.endOf(total, automatic: automatic);
    if (skip != null) skipPart(skip, automatic: true);
    if (skipOffer.value != offer) skipOffer.value = offer;
    // Skipped while nobody looked, it is no news by now.
    if (skipUndo.value case final undo?
        when position > undo.span.end + const Duration(minutes: 1)) {
      skipUndo.value = null;
    }
    return over;
  }

  void skipPart(SkipSpan span, {bool automatic = false}) {
    final from = skipPosition.value;
    _guide.leave(span);
    skipOffer.value = null;
    AppLogger.log(
      '[player] ${automatic ? 'skips' : 'skipped'} the ${span.part.name} '
      'at ${from.inSeconds} s, to ${span.end.inSeconds} s',
    );
    if (runsToEnd(span, skipTotal.value ?? Duration.zero)) return endEpisode();
    skipSeek(span.end);
    if (automatic) skipUndo.value = (span: span, from: from);
  }

  /// Goes back to where the last part was skipped from; it plays this time.
  void undoSkip() {
    final undo = skipUndo.value;
    skipUndo.value = null;
    if (undo != null) skipSeek(undo.from);
  }

  /// Lets the ending play: the viewer stays on this episode.
  void keepEnding() => _guide.keep(SkipPart.ending);

  /// Asks about another show, picked by the viewer.
  void pickSkipShow(SkipChoice picked) {
    switch (picked) {
      case (anime: final anime?, series: _):
        seriesPicks.show = (malId: anime.idMal!, title: anime.title);
      case (anime: _, series: final series?):
        seriesPicks.series = (imdb: series.imdb, title: series.label);
        unawaited(lookUpSkips());
        return;
      case _:
        return;
    }
    unawaited(lookUpSkips());
    // The episodes' titles and pictures are of the show picked.
    if (trackEpisode.mangaId case final id?) {
      unawaited(ref.read(showInfoProvider(id).notifier).refresh());
    }
  }
}
