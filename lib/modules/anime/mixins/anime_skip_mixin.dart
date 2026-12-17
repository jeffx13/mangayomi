import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' as riv;
import 'package:mangayomi/models/skip_times.dart';
import 'package:mangayomi/modules/anime/mixins/anime_track_selection_mixin.dart';
import 'package:mangayomi/providers/player_state_provider.dart';
import 'package:mangayomi/repositories/track_repository.dart';
import 'package:mangayomi/services/aniskip.dart';
import 'package:mangayomi/services/discovery/anilist_discovery.dart';
import 'package:mangayomi/services/discovery/show_search.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/log/logger.dart';

enum SkipLookup { off, searching, done, noShow, failed }

/// What came of asking AniSkip about the episode: the parts it [found], and
/// the [show] it was asked about.
typedef SkipReport = ({SkipLookup state, List<SkipSpan> found, String? show});

/// Finds an episode's opening, ending and recap, and skips them by itself or
/// offers to. It follows the position, so it works in picture-in-picture and
/// with the screen off too.
mixin AnimeSkipMixin<T extends riv.ConsumerStatefulWidget>
    on riv.ConsumerState<T>, AnimeTrackSelectionMixin<T> {
  ValueNotifier<Duration> get skipPosition;
  ValueNotifier<Duration?> get skipTotal;

  /// Called in place of skipping an ending that nothing follows.
  void endEpisode();

  SkipGuide _guide = SkipGuide();
  List<SkipSpan> _found = const [];
  int _lookup = 0;

  /// Whether AniSkip has answered, or takes too long to wait for. Until then
  /// the show's own times skip nothing: AniSkip may know better.
  bool _answered = false;
  SkipShow? _askedAbout;
  late final riv.ProviderSubscription<bool> _aniSkip;
  late final riv.ProviderSubscription<bool> _automatic;

  /// Titles no show was found for, not to be searched for in every episode.
  static final _unnamed = <String>{};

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
    _found = const [];
    _answered = false;
    skipOffer.value = null;
    skipUndo.value = null;
    skipRanges.value = const [];
  }

  /// Asks AniSkip about the episode.
  Future<void> lookUpSkips() async {
    final lookup = ++_lookup;
    bool current() => mounted && lookup == _lookup;
    void report(SkipLookup state, [List<SkipSpan> found = const []]) {
      if (!current()) return;
      _found = found;
      _answered = state != SkipLookup.searching;
      skipReport.value = (state: state, found: found, show: _askedAbout?.title);
      _placeSkips();
    }

    if (!_aniSkip.read()) return report(SkipLookup.off);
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
      final show = _askedAbout = await _showToAskAbout();
      if (!current()) return;
      if (show == null) return report(SkipLookup.noShow);
      final number = episodeNumberIn(
        show,
        trackEpisode.manga.value!.name ?? '',
        trackEpisode,
      );
      report(
        SkipLookup.done,
        number == null
            ? const []
            : await fetchSkipTimes(show.malId, number, length),
      );
    } on StateError {
      // The player closed before it knew the video's length.
    } catch (error, stack) {
      recordError(
        error,
        stack: stack,
        source: 'aniskip',
        level: LogLevel.warning,
      );
      report(SkipLookup.failed);
    } finally {
      patience?.cancel();
    }
  }

  Future<Duration> _length() async {
    final known = skipTotal.value ?? Duration.zero;
    return known > Duration.zero
        ? known
        : trackPlayer.stream.duration.firstWhere((d) => d > Duration.zero);
  }

  /// The show found or picked before, else the tracked one, else the one that
  /// the title names.
  Future<SkipShow?> _showToAskAbout() async {
    if (seriesPicks.show case final show?) return show;
    final manga = trackEpisode.manga.value!;
    final title = manga.name ?? '';
    final mal = trackRepository.getMediaIdBySyncAndManga(1, manga.id!);
    if (mal != null) return (malId: mal, title: title);
    final aniList = trackRepository.getMediaIdBySyncAndManga(2, manga.id!);
    if (aniList == null && _unnamed.contains(title)) return null;
    final found = aniList == null
        ? await findShow(title)
        : (await fetchMediaWithRelations(aniList)).$1;
    if (found?.idMal case final malId?) {
      return seriesPicks.show = (malId: malId, title: found!.title);
    }
    _unnamed.add(title);
    return null;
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
    unawaited(trackPlayer.seek(span.end));
    if (automatic) skipUndo.value = (span: span, from: from);
  }

  /// Goes back to where the last part was skipped from; it plays this time.
  void undoSkip() {
    final undo = skipUndo.value;
    skipUndo.value = null;
    if (undo != null) unawaited(trackPlayer.seek(undo.from));
  }

  /// Lets the ending play: the viewer stays on this episode.
  void keepEnding() => _guide.keep(SkipPart.ending);

  /// Asks about another show, picked by the viewer.
  void pickSkipShow(DiscoveryMedia picked) {
    seriesPicks.show = (malId: picked.idMal!, title: picked.title);
    unawaited(lookUpSkips());
  }
}
