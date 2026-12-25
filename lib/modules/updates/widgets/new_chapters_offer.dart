import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/providers/date_format_state_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/services/new_chapters/new_chapters.dart';
import 'package:mangayomi/services/new_chapters/notification_channel.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

Future<void> switchNewChapterNotifications(
  AppLocalizations l10n,
  bool on,
) async {
  if (on) {
    await settingsRepository.update(
      (s) => s.newChapterNotificationsOffered = true,
    );
  }
  if (await setNewChapterNotifications(on)) return;
  botToast(
    l10n.notify_new_chapters_refused(mobileSystem),
    actions: [
      ShioriToastAction(
        l10n.open_settings,
        NewChapterNotifications.openSettings,
      ),
    ],
  );
}

/// The one offer of the notifications, over Updates, until it is answered.
class NewChaptersOffer extends ConsumerWidget {
  const NewChaptersOffer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsStreamProvider).asData?.value;
    if (!NewChapterNotifications.isSupported ||
        settings == null ||
        (settings.notifyNewChapters ?? false) ||
        (settings.newChapterNotificationsOffered ?? false)) {
      return const SizedBox.shrink();
    }
    final l10n = context.l10n;
    return Card(
      margin: const EdgeInsets.fromLTRB(
        ShioriSpace.s16,
        ShioriSpace.s8,
        ShioriSpace.s16,
        ShioriSpace.s8,
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          ShioriSpace.s16,
          ShioriSpace.s16,
          ShioriSpace.s8,
          ShioriSpace.s8,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.only(end: ShioriSpace.s8),
              child: Text(
                l10n.notify_new_chapters_offer,
                style: context.shiori.text.body,
              ),
            ),
            const SizedBox(height: ShioriSpace.s8),
            OverflowBar(
              alignment: MainAxisAlignment.end,
              overflowAlignment: OverflowBarAlignment.end,
              spacing: ShioriSpace.s8,
              children: [
                ShioriButton.quiet(
                  label: l10n.not_now,
                  onPressed: () => settingsRepository.update(
                    (s) => s.newChapterNotificationsOffered = true,
                  ),
                ),
                ShioriButton(
                  label: l10n.turn_on,
                  onPressed: () => switchNewChapterNotifications(l10n, true),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
