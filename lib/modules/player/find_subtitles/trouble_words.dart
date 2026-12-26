import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/services/http/service_net.dart';

/// What went wrong with a source, in a word or two.
String troubleWord(AppLocalizations l10n, ServiceTrouble trouble) =>
    switch (trouble) {
      ServiceTrouble.keyRefused => l10n.subtitle_word_key,
      ServiceTrouble.limit => l10n.subtitle_word_limit,
      ServiceTrouble.timeout => l10n.subtitle_word_timeout,
      ServiceTrouble.unreachable => l10n.subtitle_word_unreachable,
      ServiceTrouble.refused => l10n.subtitle_word_refused,
    };
