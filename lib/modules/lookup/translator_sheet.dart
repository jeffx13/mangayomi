import 'package:mangayomi/utils/toast.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/modules/book_reader/book_reader_options.dart';
import 'package:mangayomi/modules/lookup/ask_answerers.dart';
import 'package:mangayomi/modules/lookup/ask_settings.dart';
import 'package:mangayomi/modules/lookup/ask_texts.dart';
import 'package:mangayomi/modules/lookup/lookup_field.dart';
import 'package:mangayomi/modules/lookup/lookup_keys.dart';
import 'package:mangayomi/modules/lookup/lookup_texts.dart';
import 'package:mangayomi/modules/lookup/lookup_sources.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

Future<void> pickTranslator(BuildContext context, WidgetRef ref) async {
  await LookupKeys.load();
  if (!context.mounted) return;
  await showShioriSheet<void>(
    context,
    title: context.l10n.book_translator,
    useRootNavigator: false,
    builder: (_) => const _TranslatorSheet(),
  );
}

class _TranslatorSheet extends ConsumerWidget {
  const _TranslatorSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final o = ref.watch(bookReaderOptionsProvider);
    void pick(String id) => ref
        .read(bookReaderOptionsProvider.notifier)
        .set((x) => x.translator = id);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final id in translators)
          if (availableHere(id)) ...[
            ShioriChoiceRow(
              title: translatorLabel(context, id, o),
              subtitle: translatorAbout(context, id),
              selected: o.translator == id,
              onTap: () {
                pick(id);
                // A keyed one stays open for its key, a model for its service.
                if (translatorReady(id, o) || id == 'google' || id == 'apple') {
                  Navigator.pop(context);
                }
              },
            ),
            if (o.translator == id) ?_keyFields(context, ref, id, o),
          ],
        const SizedBox(height: ShioriSpace.s16),
      ],
    );
  }

  Widget? _keyFields(
    BuildContext context,
    WidgetRef ref,
    String id,
    BookReaderOptions o,
  ) {
    final l10n = context.l10n;
    // Its address, model and key are Ask AI's, set up in one place.
    if (id == 'ai') {
      final ready = askConfig(o)?.ready ?? false;
      return ShioriSettingRow(
        title: l10n.ask_ai,
        value: ready ? askServiceName(context, askServiceId(o)) : null,
        subtitle: ready ? null : l10n.ask_translator_needs,
        arrow: true,
        onTap: () => showAskSettings(context),
      );
    }
    // Not `ref`: a field commits as the sheet closes.
    final options = ref.read(bookReaderOptionsProvider.notifier);
    void option(void Function(BookReaderOptions x) change) =>
        options.set(change);
    Widget labeled(String label, Widget field) =>
        ShioriSettingsGroup(title: label, children: [field]);
    final fields = switch (id) {
      'deepl' => [
        labeled(
          l10n.book_translator_key,
          LookupField(
            label: l10n.book_translator_key,
            initial: LookupKeys.get(LookupKeys.deepl),
            secret: true,
            onChanged: (v) => _storeKey(l10n, LookupKeys.deepl, v),
          ),
        ),
      ],
      'azure' => [
        labeled(
          l10n.book_translator_key,
          LookupField(
            label: l10n.book_translator_key,
            initial: LookupKeys.get(LookupKeys.azure),
            secret: true,
            onChanged: (v) => _storeKey(l10n, LookupKeys.azure, v),
          ),
        ),
        labeled(
          l10n.book_translator_region,
          LookupField(
            label: l10n.book_translator_region,
            hint: 'eastasia',
            initial: o.azureRegion,
            onChanged: (v) => option((x) => x.azureRegion = v.trim()),
          ),
        ),
      ],
      _ => null,
    };
    if (fields == null) return null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ...fields,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: ShioriSpace.s16),
          child: Text(
            l10n.book_translator_keys_stay,
            style: context.shiori.text.meta.copyWith(
              color: context.shiori.color.fgMuted,
            ),
          ),
        ),
      ],
    );
  }
}

/// A changed key restarts the open card's lookup.
Future<void> _storeKey(AppLocalizations l10n, String key, String v) async {
  if (!await LookupKeys.set(key, v)) botToast(l10n.book_translator_key_failed);
}
