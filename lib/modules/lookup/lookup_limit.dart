import 'package:mangayomi/modules/lookup/ask_services.dart';
import 'package:mangayomi/modules/lookup/ask_texts.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// A service at its limit: which one it is, when it goes on, and ways past it.
class LookupLimit extends StatelessWidget {
  const LookupLimit(
    this.failure, {
    super.key,
    required this.service,
    required this.seconds,
    required this.ways,
  });

  final AiFailure failure;
  final String service;

  /// Until it goes on by itself; 0 where it doesn't.
  final int seconds;
  final List<Widget> ways;

  @override
  Widget build(BuildContext context) {
    final tokens = context.shiori;
    final what = askLimitText(
      context,
      failure,
      askServiceName(context, service),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: ShioriSpace.s8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: ShioriSpace.s4,
        children: [
          Semantics(
            liveRegion: true,
            child: Text(
              what,
              style: tokens.text.body.copyWith(color: tokens.color.fg),
            ),
          ),
          Text(
            seconds > 0
                ? context.l10n.ask_limit_goes_on(seconds)
                : askLimitFrees(context, failure),
            style: tokens.text.meta.copyWith(color: tokens.color.fgMuted),
          ),
          Padding(
            padding: const EdgeInsets.only(top: ShioriSpace.s4),
            child: Wrap(
              spacing: ShioriSpace.s8,
              runSpacing: ShioriSpace.s4,
              children: ways,
            ),
          ),
        ],
      ),
    );
  }
}
