import 'dart:async';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/manga_reader/managers/reader_position.dart';
import 'package:mangayomi/modules/manga_reader/managers/reader_views.dart';
import 'package:mangayomi/modules/manga_reader/managers/reader_zoom.dart';
import 'package:mangayomi/modules/manga_reader/words/page_texts.dart';
import 'package:mangayomi/modules/manga_reader/words/page_words.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';
import 'package:mangayomi/services/panels/panel_finder.dart';
import 'package:mangayomi/services/reader/u_chap_data_preload.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:material_ui/material_ui.dart';
import 'package:photo_view/photo_view.dart';
import 'package:shiori/shiori.dart';

/// What a tap forward or back did while reading by panel.
enum PanelStep {
  /// Not reading by panel.
  off,

  /// To another panel of what is on show.
  within,

  /// Past the last one, or before the first: the page is to be turned.
  beyond,
}

/// A panel in its page's picture; null for a page that is shown whole.
typedef _Panel = ({UChapDataPreload page, Rect? area});

/// Reads paged pages panel by panel: a double tap fits the panel under the
/// finger, and turning goes through the panels in reading order.
class PanelReading {
  PanelReading(
    this.at, {
    required this.views,
    required this.zoom,
    required this.words,
    required TickerProvider vsync,
  }) : _move = AnimationController(vsync: vsync);

  final ReaderPosition at;
  final ReaderViews views;
  final ReaderZoom zoom;
  final PageWords words;

  /// Moves a spread to its panel.
  final AnimationController _move;

  bool _on = false;

  /// The panels of the page or spread on show, once it is in place.
  List<_Panel> _panels = const [];
  int _index = 0;
  late int _shown = at.currentIndex;

  /// Waits for the page turned to to stand still and be drawn.
  Timer? _arriving;

  final _asked = <String, Future<List<Rect>>>{};
  final _found = <String, List<Rect>>{};
  bool _disposed = false;

  bool get reading => _on;

  bool get _enabled =>
      !_disposed &&
      !at.mode.value.isContinuous &&
      at.ref.read(doubleTapPanelsStateProvider);

  /// The pages on show, in reading order.
  List<UChapDataPreload> _pagesAt(int index) {
    final spreads = at.math.spreads;
    if (index < 0 || index >= spreads.length) return const [];
    final spread = spreads[index];
    return [
      for (final i in [spread.firstIndex, spread.secondIndex])
        if (i != null && !at.pages[i].isTransitionPage && !at.pages[i].animated)
          at.pages[i],
    ];
  }

  String _key(UChapDataPreload page) =>
      '${page.widgetKey}|${at.mode.value.isRTL}|'
      '${at.ref.read(cropBordersStateProvider)}';

  Future<List<Rect>> _panelsOf(UChapDataPreload page) {
    final key = _key(page);
    final rightToLeft = at.mode.value.isRTL;
    return _asked[key] ??= () async {
      try {
        final file = await words.picture(page);
        if (file == null || _disposed) {
          _asked.remove(key);
          return const <Rect>[];
        }
        final pixels = await picturePixels(file, maxWidth: 700);
        final parts = await _find(
          pixels.rgba,
          pixels.width,
          pixels.height,
          rightToLeft,
        );
        final size = pixels.size;
        return _found[key] = [
          for (final part in parts)
            Rect.fromLTRB(
              part.left * size.width,
              part.top * size.height,
              part.right * size.width,
              part.bottom * size.height,
            ).shift(pixels.at),
        ];
      } catch (error, stack) {
        recordError(error, stack: stack, source: 'reader_panels');
        _asked.remove(key);
        return const <Rect>[];
      }
    }();
  }

  /// The panels of [pages] from what is found; empty where no page has any.
  List<_Panel> _sequence(List<UChapDataPreload> pages) {
    final found = [for (final page in pages) _found[_key(page)] ?? const []];
    if (found.every((panels) => panels.isEmpty)) return const [];
    return [
      for (final (i, page) in pages.indexed)
        if (found[i].isEmpty)
          (page: page, area: null)
        else
          for (final area in found[i]) (page: page, area: area),
    ];
  }

  /// A double tap at [global]: true where it is taken, else it zooms as ever.
  /// [zoom] does that later, for a page found to have no panels.
  bool take(Offset global, VoidCallback zoomInstead) {
    if (!_enabled) return false;
    if (_on) {
      end();
      return true;
    }
    final under = words.under(global);
    if (under == null) return false;
    final (spot, _, point) = under;
    final index = at.currentIndex;
    final pages = _pagesAt(index);
    if (!pages.contains(spot.page)) return false;
    bool enter() {
      final panels = _sequence(pages);
      if (panels.isEmpty) return false;
      _on = true;
      _shown = index;
      _panels = panels;
      _index = _nearest(spot.page, point);
      _fit();
      return true;
    }

    if (pages.every((page) => _found.containsKey(_key(page)))) return enter();
    unawaited(
      Future.wait(pages.map(_panelsOf)).then((_) {
        if (_disposed || _on || at.currentIndex != index) return;
        if (!enter()) zoomInstead();
      }),
    );
    return true;
  }

  /// The panel of [page] under [point], or else the one closest to it.
  int _nearest(UChapDataPreload page, Offset point) {
    var best = 0;
    var least = double.infinity;
    for (final (i, panel) in _panels.indexed) {
      if (panel.page != page) continue;
      final area = panel.area;
      if (area == null) return i;
      final away = Offset(
        max(0, max(area.left - point.dx, point.dx - area.right)),
        max(0, max(area.top - point.dy, point.dy - area.bottom)),
      ).distance;
      if (away < least) (best, least) = (i, away);
    }
    return best;
  }

  PanelStep step({required bool forward}) {
    if (!_on) return PanelStep.off;
    if (!_enabled) {
      drop();
      return PanelStep.off;
    }
    final next = _index + (forward ? 1 : -1);
    if (next < 0 || next >= _panels.length) return PanelStep.beyond;
    _index = next;
    _fit();
    return PanelStep.within;
  }

  /// Another page or spread is on show: its first panel is read next, or its
  /// last where one turned back to it.
  void turned() {
    final index = at.currentIndex;
    final back = index < _shown;
    _shown = index;
    _arriving?.cancel();
    _panels = const [];
    if (!_enabled) return;
    final pages = _pagesAt(index);
    // The next one's too, so that a double tap there answers at once.
    for (final page in _pagesAt(index + 1)) {
      unawaited(_panelsOf(page));
    }
    final found = Future.wait(pages.map(_panelsOf));
    if (!_on) return;
    unawaited(
      found.then((_) {
        if (_disposed || !_on || at.currentIndex != index) return;
        _arriving?.cancel();
        // shiori: how often a page on its way is looked for
        _arriving = Timer.periodic(const Duration(milliseconds: 50), (timer) {
          final pager = views.pager;
          if (_disposed || !_on || at.currentIndex != index) {
            return timer.cancel();
          }
          if (!pager.hasClients || (pager.page! - index).abs() > 0.001) return;
          _panels = _sequence(pages);
          if (_panels.isEmpty) return timer.cancel();
          _index = back ? _panels.length - 1 : 0;
          if (_fit()) timer.cancel();
        });
      }),
    );
  }

  /// Fits the panel at hand to the screen; false while its view is not ready.
  bool _fit() {
    final (:page, :area) = _panels[_index];
    final spread = at.isDoublePage ? zoom.spreads[at.currentIndex] : null;
    return spread == null
        ? _fitPage(page, area)
        : _fitSpread(spread, page, area);
  }

  bool _fitPage(UChapDataPreload page, Rect? area) {
    final view = zoom.page;
    if (view == null || !view.isReady) return false;
    if (area == null) {
      view.animateScaleAndCenter(
        view.minScale,
        Offset(view.sWidth / 2, view.sHeight / 2),
        duration: ShioriMotion.standard,
      );
      return true;
    }
    final source = area.shift(-(page.srcRect?.topLeft ?? Offset.zero));
    final turned = view.rotation % 180 != 0;
    final shown = turned ? source.size.flipped : source.size;
    view.animateScaleAndCenter(
      min(
        view.viewSize.width / shown.width,
        view.viewSize.height / shown.height,
      ),
      source.center,
      duration: ShioriMotion.standard,
      // Every panel in the middle, so that each step shows.
      withinEdges: false,
    );
    return true;
  }

  bool _fitSpread(
    PhotoViewController spread,
    UChapDataPreload page,
    Rect? area,
  ) {
    final spot = words.spotOf(page);
    final view = spot?.view, frame = spot?.frame;
    if (spot == null || view == null || frame == null) return false;
    final from = spread.scale ?? 1;
    final position = spread.position;
    var to = 1.0;
    var target = Offset.zero;
    if (area != null) {
      final shown = view.toView(area);
      // As the unzoomed spread has it, from its middle.
      Offset rest(Offset local) =>
          (spot.toGlobal(local) - frame.center - position) / from;
      final panel = Rect.fromPoints(
        rest(shown.topLeft),
        rest(shown.bottomRight),
      );
      to = max(1, min(frame.width / panel.width, frame.height / panel.height));
      target = -panel.center * to;
    }
    final curve = CurvedAnimation(parent: _move, curve: Curves.easeOutCubic);
    void frameStep() => spread.updateMultiple(
      scale: from + (to - from) * curve.value,
      position: Offset.lerp(position, target, curve.value),
    );
    _move
      ..stop()
      ..clearListeners()
      ..duration = ShioriMotion.standard
      ..addListener(frameStep)
      ..forward(from: 0);
    return true;
  }

  /// Ends the reading by panel and shows the page whole.
  void end() {
    if (!_on) return;
    final shown = _panels.isEmpty ? null : _panels[_index].page;
    drop();
    if (shown != null) {
      _panels = [(page: shown, area: null)];
      _index = 0;
      _fit();
      _panels = const [];
    }
  }

  /// Ends it and leaves the page as it is.
  void drop() {
    _on = false;
    _panels = const [];
    _arriving?.cancel();
    _move.stop();
  }

  final _fingers = <int, Offset>{};
  double? _spread;

  void pointerDown(PointerDownEvent event) {
    _fingers[event.pointer] = event.position;
    _spread = _apart;
  }

  /// Pinching out, two fingers coming together, ends it.
  void pointerMove(PointerMoveEvent event) {
    if (!_fingers.containsKey(event.pointer)) return;
    _fingers[event.pointer] = event.position;
    final from = _spread, now = _apart;
    if (_on && from != null && now != null && now < from * 0.85) drop();
  }

  void pointerUp(PointerEvent event) {
    _fingers.remove(event.pointer);
    _spread = _apart;
  }

  double? get _apart => _fingers.length == 2
      ? (_fingers.values.first - _fingers.values.last).distance
      : null;

  void dispose() {
    _disposed = true;
    _arriving?.cancel();
    _move.dispose();
  }
}

Future<List<Rect>> _find(
  Uint8List rgba,
  int width,
  int height,
  bool rightToLeft,
) => Isolate.run(
  () => findPanels(rgba, width, height, rightToLeft: rightToLeft),
);

/// Gives the pages under it the reading by panel, and hears a pinch.
class PanelScope extends InheritedWidget {
  PanelScope({super.key, required this.panels, required Widget child})
    : super(
        child: Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: panels.pointerDown,
          onPointerMove: panels.pointerMove,
          onPointerUp: panels.pointerUp,
          onPointerCancel: panels.pointerUp,
          child: child,
        ),
      );

  final PanelReading panels;

  static PanelReading? of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<PanelScope>()?.panels;

  @override
  bool updateShouldNotify(PanelScope old) => panels != old.panels;
}
