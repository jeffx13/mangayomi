import 'dart:async';

import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/modules/reader_common/widgets/padlock_button.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// Taps still turn pages while locked. One for the app, so it lasts from
/// chapter to chapter.
class ReaderLock {
  final locked = ValueNotifier(false);

  /// Whether the padlock is up.
  final padlock = ValueNotifier(false);
  Timer? _hide;

  /// Locks, saying how to unlock the first time.
  void lock(BuildContext context) {
    locked.value = true;
    if (settingsRepository.current.readerLockExplained == true) return;
    botToast(context.l10n.reader_locked_hint, second: 5);
    settingsRepository.update((s) => s.readerLockExplained = true);
  }

  void unlock() {
    _hide?.cancel();
    padlock.value = false;
    locked.value = false;
  }

  /// Unlocks for a reader that closes. What listens can't be told while the
  /// page is taken down, so it hears of it right after.
  void release() => scheduleMicrotask(unlock);

  /// Puts the padlock up for a moment.
  void showPadlock() {
    if (!locked.value) return;
    padlock.value = true;
    _hide?.cancel();
    // shiori: long enough to be seen and tapped, not a motion
    _hide = Timer(const Duration(seconds: 2), () => padlock.value = false);
  }
}

final readerLock = ReaderLock();

/// A locked reader's padlock, at the right edge of the page.
class ReaderPadlock extends StatelessWidget {
  const ReaderPadlock({super.key, required this.onUnlock});

  /// Called once the padlock has unlocked.
  final VoidCallback onUnlock;

  @override
  Widget build(BuildContext context) {
    // A screen reader needs longer than the moment to reach it.
    final stays = MediaQuery.accessibleNavigationOf(context);
    return ListenableBuilder(
      listenable: Listenable.merge([readerLock.locked, readerLock.padlock]),
      builder: (context, _) => AnimatedSwitcher(
        duration: ShioriMotion.of(context, ShioriMotion.fast),
        child: readerLock.locked.value && (stays || readerLock.padlock.value)
            ? SafeArea(
                // Clear of the cutout, which sits at the middle of that edge.
                minimum: const EdgeInsets.symmetric(
                  horizontal: ShioriSpace.s16,
                  vertical: ShioriSpace.s24,
                ),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: PadlockButton(
                    key: const ValueKey('reader-unlock'),
                    label: context.l10n.unlock,
                    onPressed: () {
                      readerLock.unlock();
                      onUnlock();
                    },
                  ),
                ),
              )
            : const SizedBox.expand(),
      ),
    );
  }
}
