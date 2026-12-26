import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/book_reader/book_reader_options.dart';
import 'package:mangayomi/modules/lookup/ask_answerers.dart';
import 'package:mangayomi/modules/lookup/ask_questions.dart';
import 'package:mangayomi/modules/lookup/ask_services.dart';
import 'package:mangayomi/modules/lookup/ask_settings.dart';
import 'package:mangayomi/modules/lookup/ask_texts.dart';
import 'package:mangayomi/modules/lookup/lookup_ask_view.dart' show askKindName;
import 'package:mangayomi/modules/settings/setting_segments.dart';
import 'package:mangayomi/modules/widgets/row_handle.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/reorder.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

class AskOverview extends ConsumerStatefulWidget {
  const AskOverview({super.key});

  @override
  ConsumerState<AskOverview> createState() => _AskOverviewState();
}

class _AskOverviewState extends ConsumerState<AskOverview> with AskDeviceWatch {
  @override
  Widget build(BuildContext context) {
    final o = ref.watch(bookReaderOptionsProvider);
    final l10n = context.l10n;
    final options = ref.read(bookReaderOptionsProvider.notifier);
    final inUse = serviceInUse(o);
    final ready = askServicesReady(o, device ?? '');
    final offers = askOffers(o);
    final ids = [for (final offer in offers) offer.id];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ShioriSettingsGroup(
          title: l10n.ask_who_answers,
          children: [
            for (final id in [
              ...ready,
              if (inUse.isNotEmpty && !ready.contains(inUse)) inUse,
            ])
              ShioriChoiceRow(
                key: ValueKey('who-$id'),
                title: askServiceName(context, id),
                subtitle: id == deviceService
                    ? askDeviceReason(context, device ?? '') ??
                          l10n.ask_device_about
                    : ready.contains(id)
                    ? '${l10n.ask_ready} · ${askConfig(o, id)!.model}'
                    : l10n.ask_not_ready,
                selected: id == inUse,
                onTap: () => options.set((x) => useAskService(x, id)),
                action: id == deviceService
                    ? null
                    : IconButton(
                        tooltip: l10n.settings,
                        icon: const Icon(Symbols.tune_rounded),
                        onPressed: () => openAskPage(context, service: id),
                      ),
              ),
            ShioriSettingRow(
              icon: Symbols.add_rounded,
              title: l10n.ask_add_service,
              subtitle: l10n.ask_add_service_about,
              arrow: true,
              onTap: () => openAskPage(context, add: true),
            ),
          ],
        ),
        ShioriSettingsGroup(
          title: l10n.ask_answers,
          children: [
            SettingSegments<bool>(
              title: l10n.ask_language,
              value: o.askInBook,
              values: {
                false: l10n.ask_language_app,
                true: l10n.ask_language_book,
              },
              // The card's own switches start over from this.
              onChanged: (v) => options.set(
                (x) => x
                  ..askInBook = v
                  ..askInBookFor = {},
              ),
            ),
            SettingSegments<bool>(
              title: l10n.ask_length,
              value: o.askLong,
              values: {
                false: l10n.ask_length_short,
                true: l10n.ask_length_long,
              },
              onChanged: (v) => options.set((x) => x.askLong = v),
            ),
            ShioriSwitchRow(
              title: l10n.ask_at_once,
              subtitle: l10n.ask_at_once_about,
              value: o.askAtOnce,
              onChanged: (v) => options.set((x) => x.askAtOnce = v),
            ),
            // Only where the phone has a model, ready or not.
            if (const {'available', 'downloading', 'off'}.contains(device))
              ShioriSwitchRow(
                title: l10n.ask_device_stand_in,
                value: o.askDeviceStandIn,
                onChanged: (v) => options.set((x) => x.askDeviceStandIn = v),
              ),
          ],
        ),
        ShioriSettingsGroup(
          title: l10n.ask_questions_on_card,
          children: [
            ReorderableListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              buildDefaultDragHandles: false,
              itemCount: offers.length,
              onReorderItem: (from, to) =>
                  options.set((x) => x.askQuestions = moveItem(ids, from, to)),
              itemBuilder: (context, i) => _question(context, o, offers[i], i),
            ),
            ShioriSettingRow(
              icon: Symbols.add_rounded,
              title: l10n.ask_own_question,
              onTap: () => _write(context),
            ),
          ],
        ),
      ],
    );
  }

  Widget _question(
    BuildContext context,
    BookReaderOptions o,
    AskOffer offer,
    int i,
  ) {
    final l10n = context.l10n;
    final options = ref.read(bookReaderOptionsProvider.notifier);
    final kind = offer.kind;
    final name = kind == null ? offer.own : askKindName(context, kind);
    final on = !o.askQuestionsOff.contains(offer.id);
    void toggle(bool value) => options.set(
      (x) => x.askQuestionsOff = [
        ...x.askQuestionsOff.where((id) => id != offer.id),
        if (!value) offer.id,
      ],
    );
    return Material(
      key: ValueKey(offer.id),
      type: MaterialType.transparency,
      child: Row(
        children: [
          RowHandle(i),
          Expanded(
            child: ShioriSettingRow(
              title: name,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (kind == null)
                    IconButton(
                      tooltip: l10n.delete,
                      icon: const Icon(Symbols.delete_rounded),
                      onPressed: () => options.set(
                        (x) => x
                          ..askQuestions = [
                            ...x.askQuestions.where((id) => id != offer.id),
                          ]
                          ..askQuestionsOff = [
                            ...x.askQuestionsOff.where((id) => id != offer.id),
                          ],
                      ),
                    ),
                  Semantics(
                    label: name,
                    child: Switch(value: on, onChanged: toggle),
                  ),
                ],
              ),
              onTap: kind == null
                  ? () => _write(context, offer)
                  : () => toggle(!on),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _write(BuildContext context, [AskOffer? old]) async {
    final l10n = context.l10n;
    final options = ref.read(bookReaderOptionsProvider.notifier);
    final text = await showShioriPrompt(
      context,
      title: l10n.ask_own_question,
      hint: l10n.ask_own_question_hint,
      initialValue: old?.own ?? '',
      confirmLabel: old == null ? l10n.add : l10n.save,
    );
    if (text == null || text.trim().isEmpty) return;
    final id = AskOffer.own(text).id;
    options.set((x) {
      final ids = [for (final offer in askOffers(x)) offer.id];
      final at = old == null ? -1 : ids.indexOf(old.id);
      at < 0 ? ids.add(id) : ids[at] = id;
      x.askQuestions = {...ids}.toList();
      x.askQuestionsOff = [
        for (final off in x.askQuestionsOff) off == old?.id ? id : off,
      ];
    });
  }
}
