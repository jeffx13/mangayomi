import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/lookup/translate_language.dart';
import 'package:mangayomi/modules/lookup/translate_passage.dart';
import 'package:mangayomi/modules/title/widgets/readmore.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/services/source_failure.dart';
import 'package:mangayomi/services/synopsis_translations.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/text_language.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// A title's synopsis, which can be translated once it is open.
class TitleSynopsis extends ConsumerStatefulWidget {
  const TitleSynopsis({
    super.key,
    required this.manga,
    required this.onExpanded,
  });

  final Manga manga;
  final ValueChanged<bool> onExpanded;

  @override
  ConsumerState<TitleSynopsis> createState() => _TitleSynopsisState();
}

class _TitleSynopsisState extends ConsumerState<TitleSynopsis> {
  KeptSynopsis? _kept;
  bool _translating = false;

  String get _source => widget.manga.description!.trim();

  @override
  void initState() {
    super.initState();
    if (widget.manga.id case final id?) {
      unawaited(
        synopsisTranslations.load(id).then((kept) {
          if (mounted && kept != null) setState(() => _kept = kept);
        }),
      );
    }
  }

  void _keep(KeptSynopsis kept) {
    if (mounted) setState(() => _kept = kept);
    if (widget.manga.id case final id?) {
      unawaited(synopsisTranslations.keep(id, kept));
    }
  }

  Future<void> _translate(String target, String language) async {
    final source = _source;
    setState(() => _translating = true);
    try {
      final text = await translatePassage(
        ref,
        source,
        language: language,
        target: target,
      );
      // Also of a page left meanwhile: it is there the next time.
      _keep((source: source, target: target, text: text, shown: true));
    } catch (error, stack) {
      if (!mounted) return;
      final words = passageFailure(
        context,
        ref,
        error,
        language: language,
        target: target,
      );
      if (words == null) recordError(error, stack: stack, source: 'translate');
      botToast(
        words ?? failureInWords(error),
        second: 6,
        tone: ShioriToastTone.warning,
      );
    } finally {
      if (mounted) setState(() => _translating = false);
    }
  }

  /// "Translate" for a synopsis in another language than the app's, or the way
  /// back and forth once there is a translation.
  Widget? _action(BuildContext context, KeptSynopsis? kept) {
    final l10n = context.l10n;
    final String label;
    final VoidCallback? onPressed;
    if (kept != null) {
      label = kept.shown ? l10n.show_original : l10n.book_translate;
      onPressed = () => _keep((
        source: kept.source,
        target: kept.target,
        text: kept.text,
        shown: !kept.shown,
      ));
    } else {
      final target = languageCodeOf(currentLocale(context));
      final language = languageOfText(_source);
      if (language == null || target.split('-').first == language) return null;
      label = l10n.book_translate;
      onPressed = _translating ? null : () => _translate(target, language);
    }
    // Back by a quiet button's padding, so its word starts where the text does.
    return Transform.translate(
      offset: Offset(
        Directionality.of(context) == TextDirection.rtl
            ? ShioriSpace.s16
            : -ShioriSpace.s16,
        0,
      ),
      child: Row(
        spacing: ShioriSpace.s8,
        children: [
          ShioriButton.quiet(label: label, onPressed: onPressed),
          if (_translating) const ShioriLoading.inline(),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Of another synopsis, or for another language, it is no use any more.
    final kept = _kept;
    final current =
        kept != null &&
            kept.source == _source &&
            kept.target == languageCodeOf(currentLocale(context))
        ? kept
        : null;
    return ReadMoreWidget(
      text: current != null && current.shown ? current.text : _source,
      maxLines: 2,
      onChanged: widget.onExpanded,
      whenOpen: _source.isEmpty ? null : _action(context, current),
    );
  }
}
