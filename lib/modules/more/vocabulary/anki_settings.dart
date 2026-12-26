import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/book_reader/book_reader_options.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// Shown in Vocabulary and in Settings.
class AnkiSettings extends ConsumerWidget {
  const AnkiSettings({super.key, this.headed = false});

  /// Where nothing above it says what these are.
  final bool headed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final o = ref.watch(bookReaderOptionsProvider);
    final notifier = ref.read(bookReaderOptionsProvider.notifier);
    final l10n = context.l10n;
    Widget field(
      String label,
      String value,
      void Function(BookReaderOptions o, String v) set,
    ) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: TextFormField(
        initialValue: value,
        decoration: InputDecoration(
          // Scaled down: a field's name has one line.
          label: FittedBox(fit: BoxFit.scaleDown, child: Text(label)),
          isDense: true,
        ),
        onChanged: (v) => notifier.set((x) => set(x, v.trim())),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (headed)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              ShioriSpace.s16,
              ShioriSpace.s16,
              ShioriSpace.s16,
              ShioriSpace.s4,
            ),
            child: ShioriGroupLabel(l10n.anki_settings, maxLines: 2),
          ),
        // AnkiDroid takes neither AnkiMobile's links nor AnkiConnect.
        if (isIOS || isDesktop) ...[
          ShioriSwitchRow(
            title: l10n.anki_button,
            subtitle: l10n.anki_button_info,
            value: o.ankiButton,
            onChanged: (on) => notifier.set((x) => x.ankiButton = on),
          ),
          ShioriSwitchRow(
            title: l10n.anki_word_audio,
            value: o.ankiWordAudio,
            onChanged: (on) => notifier.set((x) => x.ankiWordAudio = on),
          ),
          ShioriSwitchRow(
            title: l10n.anki_picture,
            value: o.ankiPicture,
            onChanged: (on) => notifier.set((x) => x.ankiPicture = on),
          ),
        ],
        field(l10n.anki_deck, o.ankiDeck, (x, v) => x.ankiDeck = v),
        field(
          l10n.anki_note_type,
          o.ankiNoteType,
          (x, v) => x.ankiNoteType = v,
        ),
        field(l10n.anki_front_field, o.ankiFront, (x, v) => x.ankiFront = v),
        field(l10n.anki_back_field, o.ankiBack, (x, v) => x.ankiBack = v),
        if (isIOS)
          field(l10n.anki_profile, o.ankiProfile, (x, v) => x.ankiProfile = v),
        SizedBox(
          height:
              16 +
              MediaQuery.viewInsetsOf(context).bottom +
              MediaQuery.paddingOf(context).bottom,
        ),
      ],
    );
  }
}
