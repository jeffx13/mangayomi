import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/widgets/cover_view_widget.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/services/discovery/recommendation.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/utils/cached_network.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:shiori/shiori.dart';

/// What is said of a title besides its name and cover.
typedef TitleFacts = ({
  int? year,
  String? rating,
  List<String> genres,
  String? description,
});

TitleFacts titleFactsOf(RecommendationResult title) => (
  year: title.year,
  rating: title.rating?.valueLabel,
  genres: title.genres,
  description: title.description,
);

/// Tells what a title outside the library is about before the sources are
/// searched for it; true to search. What [more] answers replaces [facts].
Future<bool> showAboutTitleSheet(
  BuildContext context, {
  required String title,
  required String? cover,
  required TitleFacts facts,
  Future<TitleFacts?> Function()? more,
}) async =>
    await showShioriSheet<bool>(
      context,
      scrollable: false,
      builder: (_) => _AboutTitle(title, cover, facts, more),
    ) ??
    false;

class _AboutTitle extends StatefulWidget {
  const _AboutTitle(this.title, this.cover, this.facts, this.more);

  final String title;
  final String? cover;
  final TitleFacts facts;
  final Future<TitleFacts?> Function()? more;

  @override
  State<_AboutTitle> createState() => _AboutTitleState();
}

class _AboutTitleState extends State<_AboutTitle> {
  static const _coverWidth = 88.0;

  final _scroll = ScrollController();
  late Future<TitleFacts?>? _more = _ask();

  Future<TitleFacts?>? _ask() {
    final asked = widget.more?.call();
    asked?.then(
      (_) {},
      onError: (Object e, StackTrace stack) => recordError(
        e,
        stack: stack,
        source: 'discover',
        level: LogLevel.warning,
      ),
    );
    return asked;
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  // A remote and a keyboard stay on the button: their arrows move the text.
  void _move(double by) {
    if (!_scroll.hasClients) return;
    _scroll.jumpTo(
      (_scroll.offset + by).clamp(0.0, _scroll.position.maxScrollExtent),
    );
  }

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _more,
    builder: (context, more) {
      final tokens = context.shiori;
      final fg = tokens.color.fg;
      final muted = tokens.text.meta.copyWith(color: tokens.color.fgMuted);
      final (:year, :rating, :genres, :description) = more.data ?? widget.facts;
      final line = [if (year != null) '$year', ?rating].join(' · ');
      final cover = widget.cover ?? '';
      return Padding(
        padding: EdgeInsets.fromLTRB(
          ShioriSpace.s16,
          ShioriSpace.s16,
          ShioriSpace.s16,
          ShioriSpace.s16 + MediaQuery.paddingOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: ShioriSpace.s16,
          children: [
            Flexible(
              child: SingleChildScrollView(
                controller: _scroll,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: ShioriSpace.s16,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: ShioriSpace.s16,
                      children: [
                        SizedBox(
                          width: _coverWidth,
                          child: Semantics(
                            label: widget.title,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(
                                ShioriShape.cover,
                              ),
                              child: AspectRatio(
                                aspectRatio: coverAspect,
                                child: ColoredBox(
                                  color: tokens.color.ink2,
                                  child: CoverPicture(
                                    image: cover.isEmpty
                                        ? null
                                        : coverProvider(cover),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: ShioriSpace.s4,
                            children: [
                              Text(
                                widget.title,
                                style: tokens.text.section.copyWith(color: fg),
                              ),
                              if (line.isNotEmpty) Text(line, style: muted),
                              if (genres.isNotEmpty)
                                Text(genres.take(4).join(', '), style: muted),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (more.connectionState == ConnectionState.waiting)
                      const Center(child: ShioriLoading.inline())
                    else ...[
                      if (description != null && description.isNotEmpty)
                        Text(
                          description,
                          style: tokens.text.body.copyWith(color: fg),
                        ),
                      // What was known before stays above.
                      if (more.hasError)
                        Row(
                          spacing: ShioriSpace.s8,
                          children: [
                            Expanded(
                              child: Text(
                                context.l10n.description_not_loaded,
                                style: muted,
                              ),
                            ),
                            ShioriButton.quiet(
                              label: context.l10n.retry,
                              onPressed: () => setState(() => _more = _ask()),
                            ),
                          ],
                        ),
                    ],
                  ],
                ),
              ),
            ),
            CallbackShortcuts(
              bindings: {
                const SingleActivator(LogicalKeyboardKey.arrowDown): () =>
                    _move(ShioriSpace.s48),
                const SingleActivator(LogicalKeyboardKey.arrowUp): () =>
                    _move(-ShioriSpace.s48),
              },
              child: ShioriButton(
                label: context.l10n.creator_search_all,
                icon: Symbols.search_rounded,
                expand: true,
                autofocus: isTv,
                onPressed: () => Navigator.pop(context, true),
              ),
            ),
          ],
        ),
      );
    },
  );
}
