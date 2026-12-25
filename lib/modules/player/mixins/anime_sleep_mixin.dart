import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' as riv;
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/modules/cast/casting.dart';
import 'package:mangayomi/modules/player/providers/auto_play_next_provider.dart';
import 'package:mangayomi/modules/player/utils/file_chapters.dart';
import 'package:mangayomi/modules/player/utils/player_sleep.dart';
import 'package:mangayomi/modules/player/utils/series_picks.dart';
import 'package:mangayomi/modules/player/widgets/book_chapters.dart';
import 'package:mangayomi/modules/widgets/sleep_panel.dart';
import 'package:mangayomi/providers/incognito_mode_state_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/player_state_provider.dart';
import 'package:mangayomi/utils/duration_text.dart';
import 'package:mangayomi/utils/extensions/manga_extensions.dart';
import 'package:mangayomi/utils/localized_message.dart';
import 'package:mangayomi/utils/sleep_timer.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:media_kit/media_kit.dart';

/// The player's sleep timer: what it can wait for, where it was set and what
/// happens once it has run out.
mixin AnimeSleepMixin<T extends riv.ConsumerStatefulWidget>
    on riv.ConsumerState<T> {
  Player get trackPlayer;
  Chapter get settingsEpisode;
  ChapterSteps get fileChapters;
  SeriesPicks get seriesPicks;
  RemotePlayback? get backgroundRemote;
  bool get controlsHasPicture;

  /// The speed set, whatever a finger held on it plays at.
  ValueNotifier<double> get settingsPlaybackSpeed;

  /// Where the timer that runs was set.
  ({int file, Duration at})? _setAt;

  /// Where the timer stops the book, as last told.
  Duration? _stopsAt;

  /// Which file of its book plays, and of how many; asked once a file.
  ({int? id, int at, int of})? _fileOf;

  Duration get _place =>
      backgroundRemote?.position ?? trackPlayer.state.position;
  Duration get _length =>
      backgroundRemote?.duration ?? trackPlayer.state.duration;
  double get _rate => backgroundRemote?.rate ?? settingsPlaybackSpeed.value;

  void startSleep() => playerSleep.attach(
    this,
    plays: () => backgroundRemote?.playing ?? trackPlayer.state.playing,
    asleep: _fellAsleep,
  );

  void stopSleep() => playerSleep.detach(this);

  /// Sets it to the time it had last.
  void startLastSleep() => setSleep(
    Sleep.after(Duration(minutes: ref.read(sleepMinutesStateProvider))),
  );

  void setSleep(Sleep? sleep) {
    _stopsAt = null;
    playerSleep.set(sleep);
    if (sleep == null) return;
    followSleep();
    final file = settingsEpisode.id;
    _setAt = file == null ? null : (file: file, at: _place);
    // A new night.
    if (seriesPicks.slept != null) seriesPicks.slept = null;
  }

  /// Set once more by whoever plays on soon after it ran out.
  void sleepAgain() {
    final sleep = playerSleep.again();
    if (sleep == null) return;
    setSleep(sleep);
    botToast(
      localizedMessage((l10n) => l10n.sleep_timer_again(sleepSaid(sleep))),
    );
  }

  /// What [sleep] was set to: "30 min", "1 chapter".
  String sleepSaid(Sleep sleep) => switch (sleep.end) {
    null => localizedMessage((l10n) => listeningTime(l10n, sleep.length!)),
    final end => _stopOf(end).said,
  };

  void _fellAsleep() {
    final remote = backgroundRemote;
    remote == null ? unawaited(trackPlayer.pause()) : remote.pause();
    botToast(localizedMessage((l10n) => l10n.sleep_timer_paused));
    final from = _setAt;
    final file = settingsEpisode.id;
    if (from == null ||
        file == null ||
        controlsHasPicture ||
        ref.read(incognitoModeStateProvider)) {
      return;
    }
    seriesPicks.slept = (
      file: from.file,
      at: from.at,
      endFile: file,
      end: _place,
    );
  }

  /// Keeps how far off the end waited for is, and forgets where last night's
  /// timer was set once the book is well past where that stopped.
  void followSleep() {
    if (playerSleep.value?.end case final end?) {
      final (length, left) = _partOf(end);
      playerSleep.follow(length: length, left: left);
    }
    final slept = seriesPicks.slept;
    if (slept == null) return;
    final file = settingsEpisode.id;
    final awake = _place - (file == slept.endFile ? slept.end : Duration.zero);
    if (awake > const Duration(minutes: 5) &&
        (file == slept.endFile || file != slept.file)) {
      seriesPicks.slept = null;
    }
  }

  /// How long the part that ends with [end] lasts and still goes on, at the
  /// speed set.
  (Duration?, Duration?) _partOf(SleepEnd end) {
    final length = _length;
    if (length <= Duration.zero) return (null, null);
    final (from, to) =
        switch (end) {
          SleepEnd.chapter => fileChapters.spanAt(_place, length),
          SleepEnd.file => null,
        } ??
        (Duration.zero, length);
    final left = to - _place;
    return (
      (to - from) * (1 / _rate),
      left > Duration.zero ? left * (1 / _rate) : Duration.zero,
    );
  }

  /// Where in the file playing the timer stops it, or else where the one that
  /// ran out was set; null where neither is in it.
  Duration? sleepMark() {
    final sleep = playerSleep.value;
    if (sleep == null) {
      final slept = seriesPicks.slept;
      return slept?.file == settingsEpisode.id ? slept!.at : null;
    }
    final length = _length;
    if (length <= Duration.zero) return null;
    if (sleep.end == SleepEnd.file) return length;
    if (sleep.end == SleepEnd.chapter) {
      return fileChapters.spanAt(_place, length)?.$2 ?? length;
    }
    final at = _place + sleep.left! * _rate;
    final said = _stopsAt;
    // It would tremble with the seconds counted.
    if (said == null ||
        (at - said).abs() > const Duration(seconds: 2) * _rate) {
      _stopsAt = at;
    }
    return _stopsAt! <= length ? _stopsAt : null;
  }

  /// [sleepMark] with its file, which can be a later one of the book, or an
  /// earlier one for the timer that ran out.
  SleepPlace? get sleepPlace {
    final file = settingsEpisode.id;
    if (file == null) return null;
    if (sleepMark() case final at?) return (file: file, at: at);
    if (playerSleep.value == null) {
      final slept = seriesPicks.slept;
      return slept == null ? null : (file: slept.file, at: slept.at);
    }
    final stopsAt = _stopsAt;
    if (stopsAt == null || !ref.read(autoPlayNextFileProvider)) return null;
    var over = stopsAt - _length;
    final files = settingsEpisode.manga.value?.chaptersInOrder() ?? const [];
    final here = files.indexWhere((other) => other.id == file);
    for (final next in files.skip(here + 1)) {
      final length = Duration(
        milliseconds: int.tryParse(next.duration ?? '') ?? 0,
      );
      // How long it lasts is known once it was played.
      if (length == Duration.zero) return null;
      if (over <= length) return (file: next.id!, at: over);
      over -= length;
    }
    return null;
  }

  /// The ends there are to wait for, the nearest first.
  List<SleepStop> sleepStops() => [
    if (fileChapters.apply) _stopOf(SleepEnd.chapter),
    _stopOf(SleepEnd.file),
  ];

  SleepStop _stopOf(SleepEnd end) {
    final l10n = context.l10n;
    final (length, left) = _partOf(end);
    SleepStop stop(String name, String said, [(int, int)? place]) => (
      end: end,
      name: name,
      said: said,
      place: place == null || place.$2 < 2
          ? null
          : l10n.book_page_of('${place.$1 + 1}', '${place.$2}'),
      length: length,
      left: left,
    );
    if (controlsHasPicture) {
      return stop(l10n.sleep_this_episode, l10n.n_episodes(1));
    }
    if (end == SleepEnd.chapter) {
      final (:at, :of) = placeInBook;
      return stop(l10n.sleep_this_chapter, l10n.n_chapters(1), (at, of));
    }
    final (id: _, :at, :of) = _whichFile();
    return of < 2 && settingsEpisode.manga.value?.isLocalArchive == true
        ? stop(l10n.sleep_the_book, l10n.sleep_whole_book)
        : stop(l10n.sleep_this_file, l10n.n_files(1), (at, of));
  }

  /// Which chapter plays, of how many in its file, or else which file of the
  /// book.
  ({int at, int of}) get placeInBook {
    if (fileChapters.apply) {
      final marks = fileChapters.chapters;
      return (at: chapterAt(marks, _place), of: marks.length);
    }
    final (id: _, :at, :of) = _whichFile();
    return (at: at, of: of);
  }

  ({int? id, int at, int of}) _whichFile() {
    final id = settingsEpisode.id;
    if (_fileOf case final known? when known.id == id) return known;
    final files = settingsEpisode.manga.value?.chaptersInOrder() ?? const [];
    final at = files.indexWhere((file) => file.id == id);
    return _fileOf = (id: id, at: at, of: at < 0 ? 0 : files.length);
  }
}
