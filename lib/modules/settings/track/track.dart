import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/repositories/track_repository.dart';
import 'package:mangayomi/providers/track_providers.dart';
import 'package:mangayomi/modules/settings/track/bangumi_token_sheet.dart';
import 'package:mangayomi/modules/settings/track/discord_settings.dart';
import 'package:mangayomi/modules/settings/track/kitsu_login_dialog.dart';
import 'package:mangayomi/modules/settings/track/widgets/track_listile.dart';
import 'package:mangayomi/modules/tracker_library/tracker_library_screen.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/services/trackers/anilist.dart';
import 'package:mangayomi/services/trackers/bangumi_tracker.dart';
import 'package:mangayomi/services/trackers/kitsu.dart';
import 'package:mangayomi/services/trackers/local_tracker.dart';
import 'package:mangayomi/services/trackers/myanimelist.dart';
import 'package:mangayomi/services/trackers/simkl.dart';
import 'package:mangayomi/services/trackers/trakt_tv.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/utils/localized_message.dart';
import 'package:mangayomi/utils/constant.dart';

class TrackScreen extends ConsumerWidget {
  const TrackScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final updateProgressAfterReading = ref.watch(
      updateProgressAfterReadingStateProvider,
    );
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.tracking)),
      body: SingleChildScrollView(
        padding: pageInsets(context),
        child: StreamBuilder(
          stream: trackRepository.watchAllWithSyncId(),
          initialData: trackRepository.getAllPreferences(),
          builder: (context, snapshot) {
            final entries = snapshot.data!;
            return Column(
              children: [
                ShioriSettingsGroup(
                  children: [
                    ShioriSwitchRow(
                      autofocus: isTv,
                      title: l10n.updateProgressAfterReading,
                      value: updateProgressAfterReading,
                      onChanged: (v) => ref
                          .read(
                            updateProgressAfterReadingStateProvider.notifier,
                          )
                          .set(v),
                    ),
                  ],
                ),
                ShioriSettingsGroup(
                  title: l10n.services,
                  footer: l10n.tracking_warning_info,
                  children: [
                    TrackListile(
                      onTap: () => _signIn(
                        TrackerProviders.anilist.syncId,
                        () => ref
                            .read(
                              anilistProvider(
                                syncId: TrackerProviders.anilist.syncId,
                                widgetRef: ref,
                              ).notifier,
                            )
                            .login(),
                      ),
                      id: TrackerProviders.anilist.syncId,
                      entries: entries,
                    ),
                    TrackListile(
                      onTap: () => showBangumiTokenSheet(
                        context,
                        login: (token) => ref
                            .read(
                              bangumiTrackerProvider(
                                syncId: TrackerProviders.bangumi.syncId,
                                widgetRef: ref,
                              ).notifier,
                            )
                            .login(token),
                      ),
                      id: TrackerProviders.bangumi.syncId,
                      entries: entries,
                    ),
                    TrackListile(
                      onTap: () => showKitsuLoginDialog(
                        context,
                        login: (email, password) => ref
                            .read(
                              kitsuProvider(
                                syncId: TrackerProviders.kitsu.syncId,
                                widgetRef: ref,
                              ).notifier,
                            )
                            .login(email, password),
                      ),
                      id: TrackerProviders.kitsu.syncId,
                      entries: entries,
                    ),
                    TrackListile(
                      onTap: () => _signIn(
                        TrackerProviders.myAnimeList.syncId,
                        () => ref
                            .read(
                              myAnimeListProvider(
                                syncId: TrackerProviders.myAnimeList.syncId,
                                itemType: null,
                                widgetRef: ref,
                              ).notifier,
                            )
                            .login(),
                      ),
                      id: TrackerProviders.myAnimeList.syncId,
                      entries: entries,
                    ),
                    TrackListile(
                      onTap: () => _signIn(
                        TrackerProviders.simkl.syncId,
                        () => ref
                            .read(
                              simklProvider(
                                syncId: TrackerProviders.simkl.syncId,
                                itemType: null,
                                widgetRef: ref,
                              ).notifier,
                            )
                            .login(),
                      ),
                      id: TrackerProviders.simkl.syncId,
                      entries: entries,
                    ),
                    TrackListile(
                      onTap: () => _signIn(
                        TrackerProviders.trakt.syncId,
                        () => ref
                            .read(
                              traktTvProvider(
                                syncId: TrackerProviders.trakt.syncId,
                                itemType: null,
                                widgetRef: ref,
                              ).notifier,
                            )
                            .login(),
                      ),
                      id: TrackerProviders.trakt.syncId,
                      entries: entries,
                    ),
                  ],
                ),
                ShioriSettingsGroup(
                  title: l10n.on_this_device,
                  children: [
                    ShioriSwitchRow(
                      title: l10n.local_tracking,
                      subtitle: l10n.local_tracking_desc,
                      value: entries.any(
                        (e) => e.syncId == TrackerProviders.local.syncId,
                      ),
                      onChanged: (on) {
                        final local = ref.read(
                          localTrackerProvider(
                            syncId: TrackerProviders.local.syncId,
                            itemType: null,
                            widgetRef: ref,
                          ).notifier,
                        );
                        on ? local.enable() : local.disable();
                      },
                    ),
                  ],
                ),
                ShioriSettingsGroup(
                  children: [
                    ShioriSettingRow(
                      icon: Symbols.tune_rounded,
                      title: l10n.manage_trackers,
                      arrow: true,
                      onTap: () => context.push('/manageTrackers'),
                    ),
                  ],
                ),
                if (isDesktop) const DiscordSettings(),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Signs in, reporting a failure; a cancelled sign-in (null) shows nothing.
Future<void> _signIn(int syncId, Future<bool?> Function() login) async {
  if (await login() == false) {
    botToast(
      localizedMessage(
        (l10n) => l10n.tracker_login_failed(trackInfos(syncId).$2),
      ),
      tone: ShioriToastTone.error,
      second: 5,
    );
  }
}
