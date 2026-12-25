import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/reader_common/widgets/reader_lock.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';

/// What the reader lays over its pages for a while: the bars, the map of the
/// tap zones, a flash between pages and the hint a chapter opens with.
class ReaderChrome extends ChangeNotifier {
  ReaderChrome(this.ref);

  final WidgetRef ref;
  bool _disposed = false;

  bool barsShown = false;

  void toggleBars() {
    barsShown = !barsShown;
    notifyListeners();
  }

  bool zonesShown = false;
  Timer? _zonesTimer;

  /// Shows where the tap zones are. It stays until it is closed, unless
  /// [hideSoon] is called.
  void showZones() {
    if (readerLock.locked.value) return;
    zonesShown = true;
    notifyListeners();
  }

  void hideZonesSoon() {
    _zonesTimer?.cancel();
    _zonesTimer = Timer(const Duration(seconds: 3), () {
      if (zonesShown) closeZones();
    });
  }

  void closeZones() {
    zonesShown = false;
    notifyListeners();
  }

  /// Leaves the page alone on the screen, as the lock does.
  void clear() {
    barsShown = false;
    zonesShown = false;
    notifyListeners();
  }

  bool isFlashing = false;
  Color flashColor = Colors.black;
  int _pagesTurned = 0;

  /// Flashes the screen as a page turns, where an e-ink screen asks for it.
  Future<void> flash() async {
    if (_disposed || !ref.read(flashOnPageChangeStateProvider)) return;
    if (++_pagesTurned % ref.read(flashIntervalStateProvider) != 0) return;

    final duration = ref.read(flashDurationStateProvider);
    final option = ref.read(flashColorStateProvider);

    void show(Color color) {
      isFlashing = true;
      flashColor = color;
      notifyListeners();
    }

    show(option == 0 ? Colors.black : Colors.white);
    if (option == 2) {
      await Future.delayed(Duration(milliseconds: duration ~/ 2));
      if (_disposed) return;
      show(Colors.black);
      await Future.delayed(Duration(milliseconds: duration ~/ 2));
    } else {
      await Future.delayed(Duration(milliseconds: duration));
    }
    if (_disposed) return;
    isFlashing = false;
    notifyListeners();
  }

  /// Whether the reading mode's name is shown, as a chapter opens.
  bool hintShown = true;

  /// Whether a paged mode names the chapter it has just turned into instead.
  bool namingChapter = false;
  Timer? _hintTimer;

  void hint({required bool chapter}) {
    hintShown = true;
    namingChapter = chapter;
    notifyListeners();
    _hintTimer?.cancel();
    // A chapter's name stays two seconds, the mode's a little less.
    _hintTimer = Timer(Duration(milliseconds: chapter ? 2000 : 1800), () {
      hintShown = false;
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _disposed = true;
    _zonesTimer?.cancel();
    _hintTimer?.cancel();
    super.dispose();
  }
}
