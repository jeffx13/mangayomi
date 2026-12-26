import 'package:mangayomi/models/bar_buttons.dart';
import 'package:mangayomi/providers/settings_invalidation.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
part 'bar_buttons_provider.g.dart';

/// Which buttons a bar holds, and in which order.
@riverpod
class BarButtonsNotifier extends _$BarButtonsNotifier {
  @override
  BarButtons build(BarOf bar) {
    ref.watch(settingsRowProvider);
    return BarButtons.of(bar, settingsRepository.current.barButtons);
  }

  void show(String id, bool shown) => _set(state.withShown(id, shown));

  /// The one at [from] of [listed] dropped at [to].
  void move(List<String> listed, int from, int to) =>
      _set(state.moved(listed, from, to));

  void reset() => _set(null);

  void _set(BarButtons? buttons) {
    state = buttons ?? BarButtons.merge(bar);
    settingsRepository.update(
      (s) => s.barButtons = BarButtons.store(s.barButtons, bar, buttons),
    );
  }
}

/// Whether the buttons of all three bars stand with their names.
@riverpod
class BarNamesNotifier extends _$BarNamesNotifier {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.barNames ?? true;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.barNames = value);
  }
}
