import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/providers/date_format_state_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/services/new_chapters/new_chapters.dart';
import 'package:mangayomi/services/new_chapters/notification_channel.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

class NewChapterBell extends ConsumerWidget {
  const NewChapterBell({required this.manga, super.key});

  final Manga manga;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!NewChapterNotifications.isSupported ||
        !(manga.favorite ?? false) ||
        (manga.isLocalArchive ?? false)) {
      return const SizedBox.shrink();
    }
    final settings = ref.watch(settingsStreamProvider).asData?.value;
    if (!(settings?.notifyNewChapters ?? false)) return const SizedBox.shrink();
    final muted =
        settings?.mutedNotificationTitles?.contains(manga.id) ?? false;
    return IconButton(
      tooltip: muted
          ? context.l10n.unmute_title_notifications
          : context.l10n.mute_title_notifications,
      splashRadius: 20,
      onPressed: () => toggleMutedTitle(manga.id!),
      icon: Icon(
        muted
            ? Symbols.notifications_off_rounded
            : Symbols.notifications_rounded,
      ),
    );
  }
}
