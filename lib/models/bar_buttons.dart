import 'dart:convert';

/// The bars whose buttons a person chooses.
enum BarOf { manga, book, player, audio }

/// Every button each bar can hold, in the order of a new install, and whether
/// it is in the bar there.
const barButtonDefaults = <BarOf, Map<String, bool>>{
  BarOf.manga: {
    'chapters': true,
    'pages': true,
    'mode': true,
    'crop': true,
    'double': true,
    'autoScroll': true,
    'lock': true,
    'settings': true,
    'rotate': false,
    'brightness': false,
    'bookmark': false,
    'savePage': false,
    'share': false,
    'webView': false,
    'translate': false,
  },
  BarOf.book: {
    'contents': true,
    'text': true,
    'search': true,
    'listen': true,
    'translate': true,
    'lock': true,
    'highlights': false,
    'autoScroll': false,
    'rotate': false,
    'brightness': false,
    'bookmark': false,
    'pictures': false,
    'story': false,
    'webView': false,
    'details': false,
    'fullscreen': false,
  },
  BarOf.player: {
    // There while Learning's line buttons are on.
    'lineBack': true,
    'lineAgain': true,
    'lineNext': true,
    'skip': true,
    'danmaku': true,
    'quality': false,
    'subtitle': true,
    'audio': false,
    'speed': true,
    'fit': false,
    'settings': true,
    'full': true,
    'frameBack': false,
    'frameForward': false,
  },
  // The player of a file of sound.
  BarOf.audio: {
    'chapters': true,
    'text': true,
    'speed': true,
    'sleep': true,
    'lock': true,
    'settings': true,
    'skip': false,
    'danmaku': false,
    'quality': false,
    'subtitle': false,
    'audio': false,
    'full': false,
  },
};

/// Buttons that can be moved but not switched off.
const fixedBarButtons = {'settings'};

/// Which buttons one bar holds: all of them in [order], those in [off] left
/// out.
class BarButtons {
  const BarButtons(this.order, this.off);

  /// The default list with [order] and [off], as the person left them, laid
  /// over it: a button they haven't met comes where the default list has it.
  factory BarButtons.merge(
    BarOf bar, {
    Iterable<String> order = const [],
    Iterable<String> off = const [],
  }) {
    final defaults = barButtonDefaults[bar]!;
    final merged = {...order.where(defaults.containsKey)}.toList();
    final left = {...off.where(defaults.containsKey)};
    var before = -1;
    for (final MapEntry(key: id, value: on) in defaults.entries) {
      var at = merged.indexOf(id);
      if (at < 0) {
        at = before + 1;
        merged.insert(at, id);
        if (!on) left.add(id);
      }
      before = at;
    }
    return BarButtons(merged, left..removeAll(fixedBarButtons));
  }

  /// [bar]'s part of what [stored] holds, the defaults where it holds none.
  factory BarButtons.of(BarOf bar, String? stored) {
    final kept = _decode(stored)[bar.name] as Map<String, dynamic>?;
    return BarButtons.merge(
      bar,
      order: (kept?['order'] as List?)?.cast<String>() ?? const [],
      off: (kept?['off'] as List?)?.cast<String>() ?? const [],
    );
  }

  final List<String> order;
  final Set<String> off;

  /// The buttons of the bar, in order.
  List<String> get shown => [
    for (final id in order)
      if (!off.contains(id)) id,
  ];

  /// The buttons left out, for the menu at the top.
  List<String> get leftOut => [
    for (final id in order)
      if (off.contains(id)) id,
  ];

  BarButtons withShown(String id, bool shown) => BarButtons(
    order,
    shown || fixedBarButtons.contains(id)
        ? ({...off}..remove(id))
        : {...off, id},
  );

  /// [from] and [to] count in [listed]; buttons not listed keep their places.
  BarButtons moved(List<String> listed, int from, int to) {
    final moved = [...listed];
    moved.insert(to, moved.removeAt(from));
    var next = 0;
    return BarButtons([
      for (final id in order) listed.contains(id) ? moved[next++] : id,
    ], off);
  }

  /// [stored] with [bar] set to [buttons], or back to the defaults with none.
  static String store(String? stored, BarOf bar, BarButtons? buttons) {
    final all = _decode(stored);
    if (buttons == null) {
      all.remove(bar.name);
    } else {
      all[bar.name] = {
        'order': buttons.order,
        'off': [...buttons.off],
      };
    }
    return jsonEncode(all);
  }

  static Map<String, dynamic> _decode(String? stored) =>
      stored == null ? {} : jsonDecode(stored) as Map<String, dynamic>;
}
