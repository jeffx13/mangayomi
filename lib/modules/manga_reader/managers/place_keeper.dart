import 'dart:async';

import 'package:mangayomi/modules/manga_reader/managers/reader_position.dart';
import 'package:mangayomi/modules/reader_common/mixins/chapter_controller_mixin.dart';

/// Stores the place read and the time spent reading while the reader is open.
/// Nothing is written over another device's progress: see [LeftPlace].
class PlaceKeeper {
  PlaceKeeper(this.at);

  final ReaderPosition at;

  final _reading = Stopwatch()..start();
  int _counted = 0;
  Timer? _soon;
  final _left = LeftPlace();

  /// How far into its page the strip was last scrolled. Taken as it scrolls:
  /// the list is gone by the time the reader closes.
  double? spot;

  /// Saves the position and the history entry, unless another device has moved
  /// on in this title and nothing was turned here since.
  void save() {
    if (_left.overtaken(at.chapter, at.readIndex)) return;
    savePage();
    writeHistory();
  }

  /// Saves a few seconds after the last page change, so a kill loses little of
  /// the session.
  void saveSoon() {
    _soon?.cancel();
    _soon = Timer(const Duration(seconds: 4), save);
  }

  /// Writes the history entry and the reading time not yet counted.
  void writeHistory() {
    final seconds = _reading.elapsed.inSeconds;
    final glanced = _left.glanced(at.chapter, at.readIndex, seconds - _counted);
    final written = at.controller.setHistoryUpdate(
      elapsedSeconds: seconds - _counted,
      // A page only visited leaves the title's place in History too.
      glance: glanced || at.controller.visiting,
    );
    _counted = seconds;
    unawaited(_left.saved(at.chapter, at.readIndex, written: written));
  }

  // Runs from dispose: reads no provider, and a throw would skip the cleanup.
  void savePage() {
    final index = at.page?.index;
    if (index == null) return;
    at.controller.setPageIndex(
      index,
      true,
      at.urlModel.pageUrls,
      whole: at.showsWholePages,
    );
    // Only a single strip has one.
    if (spot case final spot?) at.controller.saveSpot(index, spot);
  }

  /// Time away from the app is no reading time.
  void pause() => _reading.stop();

  void resume() => _reading.start();

  /// The last save, as the reader closes.
  void close() {
    _reading.stop();
    _soon?.cancel();
    if (_left.overtaken(at.chapter, at.readIndex)) return;
    writeHistory();
    savePage();
  }
}
