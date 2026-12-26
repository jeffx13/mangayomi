import 'package:material_ui/material_ui.dart';
import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/modules/migration/mass_migration_preview_screen.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/modules/browse/extension/widgets/update_extension.dart';
import 'package:mangayomi/modules/browse/sources/widgets/source_list_tile.dart';
import 'package:mangayomi/modules/main_view/nav_groups.dart';
import 'package:mangayomi/providers/browse_state_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';
import 'package:mangayomi/repositories/source_repository.dart';
import 'package:mangayomi/services/extension_update.dart';
import 'package:mangayomi/services/get_source_baseurl.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/services/http/site_checks.dart';
import 'package:mangayomi/services/source_check.dart';
import 'package:mangayomi/services/source_failure.dart';
import 'package:mangayomi/utils/date.dart';
import 'package:mangayomi/utils/item_type_localization.dart';
import 'package:mangayomi/utils/language.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:shiori/shiori.dart';
import 'package:mangayomi/modules/browse/show_extensions.dart';

/// Which installed sources answer, and what to do about those that don't.
class SourceCheckScreen extends ConsumerStatefulWidget {
  const SourceCheckScreen({super.key});

  @override
  ConsumerState<SourceCheckScreen> createState() => _SourceCheckScreenState();
}

class _SourceCheckScreenState extends ConsumerState<SourceCheckScreen> {
  final check = sourceCheck;
  final installed = sourceRepository.watchInstalled();

  @override
  void initState() {
    super.initState();
    check.load();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && check.lastRun == null) {
        check.start(_checkable(sourceRepository.getAll()));
      }
    });
  }

  /// The sources Browse lists: installed, shown, and able to run here.
  List<Source> _checkable(List<Source> sources) {
    final showNsfw = ref.read(showNSFWStateProvider);
    final hidden = ref.read(hideItemsStateProvider);
    return sources
        .where(
          (s) =>
              (s.isAdded ?? false) &&
              (s.isActive ?? true) &&
              sourceRunsHere(s) &&
              (showNsfw || !(s.isNsfw ?? false)) &&
              !hidden.contains(libraryRouteFor(s.itemType)) &&
              !(s.name == 'local' && s.lang == ''),
        )
        .sortedBy((s) => (s.name ?? '').toLowerCase());
  }

  /// Once the check is over, what needs doing comes first.
  List<Source> _ordered(List<Source> sources) {
    if (check.running) return sources;
    return sources.sortedByCompare((s) {
      final result = check.results[s.id];
      if (result == null) return 3;
      if (result.problem != null) return 0;
      return result.slow ? 1 : 2;
    }, Comparable.compare);
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(showNSFWStateProvider);
    ref.watch(hideItemsStateProvider);
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.source_check_title)),
      body: StreamBuilder(
        stream: installed,
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const SizedBox.shrink();
          final sources = _checkable(snapshot.data!);
          if (sources.isEmpty) {
            return ShioriEmptyState(
              mood: ShioriMood.smiling,
              title: context.l10n.no_sources_installed,
              actionLabel: context.l10n.show_extensions,
              onAction: () => showExtensionsPage(ref, context, ItemType.manga),
            );
          }
          return ListenableBuilder(
            listenable: check,
            builder: (context, _) {
              final ordered = _ordered(sources);
              return ListView.builder(
                padding: pageInsets(context),
                itemCount: ordered.length + 1,
                itemBuilder: (context, i) => i == 0
                    ? _header(context, sources)
                    : _SourceRow(
                        key: ValueKey(ordered[i - 1].id),
                        source: ordered[i - 1],
                        check: check,
                      ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _header(BuildContext context, List<Source> sources) {
    final l10n = context.l10n;
    final tokens = context.shiori;
    final answered = check.results.length;
    final attention = sources
        .where((s) => check.results[s.id]?.problem != null)
        .length;
    final lastRun = check.lastRun;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        ShioriSpace.s16,
        ShioriSpace.s8,
        ShioriSpace.s16,
        ShioriSpace.s16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: ShioriSpace.s8,
        children: [
          if (check.running) ...[
            Text(
              l10n.source_check_progress(answered, check.total),
              style: tokens.text.body,
            ),
            ShioriProgressBar(
              value: check.total == 0 ? null : answered / check.total,
            ),
          ] else if (lastRun != null) ...[
            Text(
              l10n.source_check_attention(attention),
              style: tokens.text.body,
            ),
            Text(
              l10n.source_check_last(
                dateWithHour(
                  '${lastRun.millisecondsSinceEpoch}',
                  ref: ref,
                  context: context,
                ),
              ),
              style: tokens.caption,
            ),
          ],
          check.running
              ? ShioriButton.secondary(
                  label: l10n.source_check_stop,
                  icon: Symbols.stop_rounded,
                  onPressed: check.stop,
                )
              : ShioriButton.secondary(
                  label: l10n.source_check_start,
                  icon: Symbols.refresh_rounded,
                  onPressed: () => check.start(sources),
                ),
        ],
      ),
    );
  }
}

class _SourceRow extends ConsumerWidget {
  const _SourceRow({super.key, required this.source, required this.check});

  final Source source;
  final SourceCheck check;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final tokens = context.shiori;
    final result = check.results[source.id];
    final asking = check.asking.contains(source.id);
    final problem = result?.problem;
    final (IconData? icon, Color color, String words) = switch (result) {
      _ when asking => (null, tokens.color.fgMuted, l10n.source_check_asking),
      null when check.running => (
        Symbols.schedule_rounded,
        tokens.color.fgMuted,
        l10n.source_check_waiting,
      ),
      null => (
        Symbols.help_rounded,
        tokens.color.fgMuted,
        l10n.source_check_unchecked,
      ),
      _ when problem != null => (
        Symbols.error_rounded,
        Theme.of(context).colorScheme.error,
        [
          problem.text(l10n),
          // A check and a limit say what to do without their number.
          if (result.status case final status?
              when problem != SourceProblem.browserCheck &&
                  problem != SourceProblem.busy)
            '($status)',
        ].join(' '),
      ),
      _ when result.slow => (
        Symbols.hourglass_bottom_rounded,
        tokens.color.fgMuted,
        l10n.source_check_slow(result.took.inSeconds),
      ),
      _ => (
        Symbols.check_circle_rounded,
        tokens.color.accentInk,
        l10n.source_check_works,
      ),
    };
    final detail = problem == SourceProblem.extension ? result?.detail : null;
    final actions = problem == null || asking
        ? const <Widget>[]
        : [
            if (hasWebView &&
                problem != SourceProblem.siteNotFound &&
                (source.baseUrl ?? '').isNotEmpty)
              ShioriButton.quiet(
                label: problem == SourceProblem.browserCheck
                    ? l10n.site_check_open
                    : l10n.source_check_open_web,
                onPressed: () async {
                  final url = ref.read(sourceBaseUrlProvider(source: source));
                  if (problem != SourceProblem.browserCheck) {
                    await context.push(
                      '/mangawebview',
                      extra: {'url': url, 'title': ''},
                    );
                  } else if (await siteChecks.open(url)) {
                    await check.again(source);
                  }
                },
              ),
            if (hasUpdate(source))
              ShioriButton.quiet(
                label: l10n.update,
                onPressed: () async {
                  if (!await confirmExtensionUpdate(context, source)) return;
                  if (context.mounted) await fetchExtension(ref, source);
                },
              ),
            if (mangaRepository.hasFavoritesOf(source))
              ShioriButton.quiet(
                label: l10n.mass_migration_title,
                // Some may have moved since this row was built.
                onPressed: () {
                  final left = mangaRepository.getFavoritesOf(source);
                  if (left.isNotEmpty) moveTitles(context, left);
                },
              ),
            ShioriButton.quiet(
              label: l10n.source_check_hide,
              onPressed: () {
                sourceRepository.save(source..isActive = false);
                botToast(l10n.source_hidden(source.name ?? ''));
              },
            ),
          ];
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: ShioriSpace.s16,
        vertical: ShioriSpace.s8,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: ShioriSpace.s16,
        children: [
          SourceIcon(iconUrl: source.iconUrl),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: ShioriSpace.s4,
              children: [
                MergeSemantics(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: ShioriSpace.s4,
                    children: [
                      Text(source.name ?? '', style: tokens.text.row),
                      Text(
                        '${languageName(context, (source.lang ?? '').toLowerCase())}'
                        ' · ${source.itemType.localized(l10n)}',
                        style: tokens.caption,
                      ),
                      Row(
                        spacing: ShioriSpace.s8,
                        children: [
                          SizedBox.square(
                            dimension: tokens.scaled(18),
                            child: icon == null
                                ? const CircularProgressIndicator(
                                    strokeWidth: 2,
                                  )
                                : Icon(
                                    icon,
                                    size: tokens.scaled(18),
                                    color: color,
                                  ),
                          ),
                          Expanded(child: Text(words, style: tokens.text.meta)),
                        ],
                      ),
                    ],
                  ),
                ),
                if (detail != null)
                  Text(
                    detail,
                    style: tokens.caption,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                if (actions.isNotEmpty)
                  // Back by a quiet button's padding, so its word starts
                  // where the texts above do.
                  Transform.translate(
                    offset: Offset(
                      Directionality.of(context) == TextDirection.rtl
                          ? ShioriSpace.s16
                          : -ShioriSpace.s16,
                      0,
                    ),
                    child: Wrap(spacing: ShioriSpace.s4, children: actions),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
