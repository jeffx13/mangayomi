import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/updates/widgets/updates_line.dart';
import 'package:mangayomi/providers/date_format_state_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/services/new_chapters/new_chapters.dart';
import 'package:mangayomi/services/new_chapters/notification_channel.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// Whether the device lets them come.
Future<bool> switchNewChapterNotifications(bool on) async {
  if (on) {
    await settingsRepository.update(
      (s) => s.newChapterNotificationsOffered = true,
    );
  }
  return setNewChapterNotifications(on);
}

void sayNotificationsRefused(AppLocalizations l10n) => botToast(
  l10n.notify_new_chapters_refused(mobileSystem),
  actions: [
    ShioriToastAction(l10n.open_settings, NewChapterNotifications.openSettings),
  ],
);

/// The one offer of the notifications, over Updates, until it is answered.
class NewChaptersOffer extends ConsumerWidget {
  const NewChaptersOffer({super.key, required this.kind});

  final ItemType kind;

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
    return NoticeLine(
      said: [
        Text(
          l10n.new_chapters_offer_line(kind.name),
          style: context.shiori.text.row.copyWith(
            color: context.shiori.color.fgMuted,
          ),
        ),
      ],
      actions: [
        ShioriButton.quiet(
          label: l10n.turn_on,
          onPressed: () async {
            if (!await switchNewChapterNotifications(true)) {
              sayNotificationsRefused(l10n);
            }
          },
        ),
        IconButton(
          tooltip: l10n.not_now,
          icon: const Icon(Symbols.close_rounded),
          onPressed: () => settingsRepository.update(
            (s) => s.newChapterNotificationsOffered = true,
          ),
        ),
      ],
    );
  }
}
