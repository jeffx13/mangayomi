import 'package:mangayomi/modules/book_reader/book_reader_options.dart';
import 'package:mangayomi/modules/lookup/ask_answerers.dart';
import 'package:mangayomi/modules/lookup/ask_conversation.dart';
import 'package:mangayomi/modules/lookup/ask_texts.dart';
import 'package:mangayomi/modules/lookup/lookup_card_parts.dart';
import 'package:mangayomi/modules/lookup/lookup_texts.dart';
import 'package:mangayomi/modules/lookup/lookup_title.dart';
import 'package:mangayomi/modules/lookup/translate_language.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// Filled while [on].
class CardIconButton extends StatelessWidget {
  const CardIconButton(
    this.icon,
    this.tip,
    this.onPressed, {
    super.key,
    this.on = false,
  });

  final IconData icon;
  final String tip;
  final VoidCallback? onPressed;
  final bool on;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tip,
    iconSize: 22,
    padding: EdgeInsets.zero,
    isSelected: on,
    constraints: BoxConstraints.tight(
      Size.square(context.shiori.density.minTarget),
    ),
    icon: Icon(icon, fill: on ? 1 : 0),
    onPressed: onPressed,
  );
}

/// The word or the passage's start with [actions]; a wide card has [sub] and
/// [pills] beside it too.
class LookupCardHeader extends StatelessWidget {
  const LookupCardHeader(
    this.title, {
    super.key,
    required this.passage,
    required this.whole,
    required this.top,
    required this.onBack,
    this.sub,
    this.pills = const [],
    required this.actions,
    this.onPage = false,
  });

  final String title;
  final bool passage, whole;

  /// At the top of the screen, with no handle above this.
  final bool top;

  /// Whether it stands on a page, on that page's margins.
  final bool onPage;
  final VoidCallback? onBack;
  final Widget? sub;
  final List<Widget> pills, actions;

  @override
  Widget build(BuildContext context) {
    final target = context.shiori.density.minTarget;
    final word = ConstrainedBox(
      constraints: BoxConstraints(minHeight: target),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        widthFactor: 1,
        heightFactor: 1,
        child: LookupTitle(title, passage: passage, whole: whole),
      ),
    );
    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: onBack != null
            ? 4
            : onPage
            ? ShioriSpace.s16
            : 20,
        top: top ? 6 : 0,
        end: 4,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (onBack != null)
            CardIconButton(
              Symbols.arrow_back_rounded,
              context.l10n.book_lookup_back,
              onBack,
            ),
          Expanded(
            child: sub == null
                ? word
                // What a short word leaves is the subtitle's.
                : LayoutBuilder(
                    builder: (context, box) => Row(
                      children: [
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: box.maxWidth * 2 / 3,
                          ),
                          child: word,
                        ),
                        const SizedBox(width: 12),
                        Flexible(child: sub!),
                      ],
                    ),
                  ),
          ),
          for (final pill in pills)
            Padding(
              padding: EdgeInsetsDirectional.only(
                start: 6,
                top: (target - lookupRowHeight(context)) / 2,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 150),
                child: pill,
              ),
            ),
          ...actions,
        ],
      ),
    );
  }
}

class LookupCardSubtitle extends StatelessWidget {
  const LookupCardSubtitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: Theme.of(context).textTheme.bodyMedium
        ?.copyWith(color: context.shiori.color.fgMuted),
  );
}

/// The row under the title: [subtitle], then [clear] and the [pills].
class LookupCardSource extends StatelessWidget {
  const LookupCardSource(
    this.subtitle, {
    super.key,
    this.clear,
    required this.pills,
    this.onPage = false,
  });

  final String subtitle;
  final Widget? clear;
  final List<Widget> pills;

  /// As [LookupCardHeader.onPage].
  final bool onPage;

  @override
  Widget build(BuildContext context) {
    if (pills.isEmpty && clear == null && subtitle.isEmpty) {
      return const SizedBox.shrink();
    }
    final line = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 6,
      children: [
        ?clear,
        for (final pill in pills) Flexible(child: pill),
      ],
    );
    return Padding(
      padding: onPage
          ? const EdgeInsets.symmetric(horizontal: ShioriSpace.s16)
          : const EdgeInsetsDirectional.only(start: 20, end: 12),
      child: pills.length > 1
          // Two would be left with a letter or two each: they go below.
          ? OverflowBar(
              alignment: MainAxisAlignment.spaceBetween,
              overflowAlignment: OverflowBarAlignment.start,
              spacing: 8,
              children: [LookupCardSubtitle(subtitle), line],
            )
          : SizedBox(
              height: lookupRowHeight(context),
              child: LayoutBuilder(
                // The pill's name yields to the subtitle, up to most of the row.
                builder: (context, box) => Row(
                  children: [
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: box.maxWidth * 0.64,
                      ),
                      child: LookupCardSubtitle(subtitle),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: line,
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

/// There once a question stands.
class ClearAskButton extends StatelessWidget {
  const ClearAskButton(this.conversation, {super.key, required this.onPressed});

  final AskConversation conversation;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: conversation,
    builder: (context, _) =>
        conversation.turns.every((t) => t.failure?.kind == 'setup')
        ? const SizedBox.shrink()
        : TextButton.icon(
            style: TextButton.styleFrom(
              minimumSize: Size(0, lookupRowHeight(context)),
              padding: const EdgeInsets.symmetric(horizontal: 8),
            ),
            icon: Icon(
              Symbols.ink_eraser_rounded,
              size: context.shiori.scaled(18),
            ),
            label: Text(context.l10n.clear),
            onPressed: onPressed,
          ),
  );
}

Widget servicePill(
  BuildContext context,
  String id,
  void Function(BuildContext pill) onTap,
) => LookupPill(
  askServiceName(context, id, short: true),
  tooltip: context.l10n.ask_who_answers,
  onTap: onTap,
);

Widget dictionaryPill(
  BuildContext context,
  String? id,
  void Function(BuildContext pill) onTap,
) => LookupPill(
  switch (id) {
    null => context.l10n.book_dictionaries,
    final id => dictionaryLabel(context, id, short: true),
  },
  tooltip: context.l10n.book_dictionaries,
  onTap: onTap,
);

List<Widget> translationPills(
  BuildContext context,
  BookReaderOptions o, {
  required String target,
  required String translator,
  required void Function(BuildContext pill) onLanguage,
  required void Function(BuildContext pill) onTranslator,
}) => [
  LookupPill(
    languageName(target),
    tooltip: context.l10n.book_translate_into,
    onTap: onLanguage,
  ),
  LookupPill(
    switch (translator) {
      'google' => 'Google',
      'apple' => 'Apple',
      'azure' => 'Microsoft',
      'ai' when askServiceId(o).isNotEmpty => askServiceName(
        context,
        askServiceId(o),
        short: true,
      ),
      final id => translatorLabel(context, id, o),
    },
    tooltip: context.l10n.book_translator,
    onTap: onTranslator,
  ),
];
