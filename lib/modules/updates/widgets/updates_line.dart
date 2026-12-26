import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/updates/update_errors_screen.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/today_provider.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/router/router.dart';
import 'package:mangayomi/services/library_updater.dart';
import 'package:mangayomi/services/update_errors_provider.dart';
import 'package:mangayomi/utils/date.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// A sentence over a list, with what can be done about it at its end.
class NoticeLine extends StatelessWidget {
  const NoticeLine({super.key, required this.said, required this.actions});

  /// Words, and words to tap, which wrap where the line is narrow.
  final List<Widget> said;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(start: ShioriSpace.s16),
    child: ConstrainedBox(
      constraints: BoxConstraints(minHeight: context.shiori.density.minTarget),
      child: Row(
        children: [
          Expanded(
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: said,
            ),
          ),
          ...actions,
        ],
      ),
    ),
  );
}

final _checkedAtProvider = StreamProvider.autoDispose.family<int, ItemType>(
  (ref, kind) => settingsRepository
      .watch()
      .map((s) => s.libraryCheckedAt?.elementAtOrNull(kind.index) ?? 0)
      .distinct(),
);

/// When the library was last looked at, what failed, and the way to look now.
class UpdatesLine extends ConsumerWidget {
  const UpdatesLine({super.key, required this.kind, required this.onCheck});

  final ItemType kind;
  final VoidCallback onCheck;

  String _when(BuildContext context, WidgetRef ref, int at) {
    final l10n = context.l10n;
    if (at == 0) return l10n.not_checked_yet;
    final then = DateTime.fromMillisecondsSinceEpoch(at);
    final now = DateTime.now();
    final ago = now.difference(then);
    if (ago.inMinutes < 1) return l10n.checked_just_now;
    if (ago.inHours < 1) {
      return l10n.checked_when(
        ago.inMinutes == 1
            ? l10n.n_minute_ago(1)
            : l10n.n_minutes_ago(ago.inMinutes),
      );
    }
    if (ago.inHours < 24) {
      return l10n.checked_when(
        ago.inHours == 1 ? l10n.n_hour_ago(1) : l10n.n_hours_ago(ago.inHours),
      );
    }
    if (DateUtils.isSameDay(then, DateTime(now.year, now.month, now.day - 1))) {
      return l10n.checked_yesterday;
    }
    return l10n.checked_when(
      dateFormat(
        '$at',
        ref: ref,
        context: context,
        useRelativeTimesTamps: false,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final tokens = context.shiori;
    final quiet = tokens.text.row.copyWith(color: tokens.color.fgMuted);
    final strong = tokens.text.row.copyWith(
      color: tokens.color.fg,
      fontWeight: FontWeight.w700,
    );
    // For "yesterday", anew each day.
    ref.watch(todayProvider);
    final checking = ref.watch(libraryUpdateProvider);
    final failed = ref.watch(updateErrorsProvider.select((e) => e.length));
    final at = ref.watch(_checkedAtProvider(kind)).value ?? 0;
    return NoticeLine(
      said: [
        Text(
          checking ? l10n.source_check_asking : _when(context, ref, at),
          style: quiet,
        ),
        if (failed > 0) ...[
          Text(' · ', style: quiet),
          Semantics(
            button: true,
            child: InkWell(
              onTap: () => Navigator.push(
                context,
                createRoute(page: const UpdateErrorsScreen()),
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: tokens.density.minTarget,
                  minWidth: tokens.density.minTarget,
                ),
                child: Center(
                  widthFactor: 1,
                  heightFactor: 1,
                  child: Text(l10n.n_failed(failed), style: strong),
                ),
              ),
            ),
          ),
        ],
      ],
      actions: [
        ShioriButton.quiet(
          label: l10n.check_now,
          onPressed: checking ? null : onCheck,
        ),
      ],
    );
  }
}
