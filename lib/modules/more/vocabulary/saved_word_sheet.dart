import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/vocabulary_word.dart';
import 'package:mangayomi/modules/lookup/book_extras.dart' show editBookNote;
import 'package:mangayomi/modules/lookup/lookup_card_parts.dart'
    show SavedSentence;
import 'package:mangayomi/modules/more/vocabulary/saved_word_actions.dart';
import 'package:mangayomi/modules/read_aloud/novel_tts_service.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/repositories/vocabulary_repository.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// [onDelete] takes it off the list.
Future<void> showSavedWord(
  BuildContext context,
  WidgetRef ref,
  VocabularyWord opened, {
  required VoidCallback onDelete,
}) {
  final l10n = context.l10n;
  var w = opened;
  final voice = NovelTtsService.instance, waits = voice.waiting;
  final sheet = showShioriSheet<void>(
    context,
    builder: (_) => StatefulBuilder(
      builder: (sheet, redraw) {
        final theme = Theme.of(sheet);
        Future<void> edit({required bool note}) async {
          final edited = await editSavedWord(sheet, w, note: note);
          if (edited != null && sheet.mounted) redraw(() => w = edited);
        }

        return Padding(
          padding: const EdgeInsets.all(ShioriSpace.s16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(w.word, style: theme.textTheme.headlineSmall),
                  ),
                  if (canSpeakSaved)
                    IconButton(
                      tooltip: l10n.book_lookup_speak,
                      icon: const Icon(Symbols.volume_up_rounded),
                      onPressed: () => speakSaved(sheet, ref, w),
                    ),
                ],
              ),
              if (w.reading case final r? when r.isNotEmpty)
                Text(r, style: TextStyle(color: context.shiori.color.fgMuted)),
              if (w.base case final b? when b.isNotEmpty)
                Text('→ $b', style: theme.textTheme.bodySmall),
              const SizedBox(height: 12),
              InkWell(
                onTap: () => edit(note: false),
                child: w.meaning.isEmpty
                    ? Text(
                        l10n.book_lookup_saved_empty,
                        style: TextStyle(color: context.shiori.color.fgMuted),
                      )
                    : Text(w.meaning),
              ),
              if (w.note case final note? when note.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(l10n.book_note, style: theme.textTheme.labelMedium),
                SelectableText(note, onTap: () => edit(note: true)),
              ],
              if (w.sentence.isNotEmpty && w.sentence != w.word) ...[
                const SizedBox(height: 12),
                SavedSentence(w.sentence, w.word),
              ],
              if (w.bookTitle.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(w.bookTitle, style: theme.textTheme.bodySmall),
              ],
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  // AnkiDroid supports neither AnkiMobile's links nor
                  // AnkiConnect, so Android only gets the export.
                  if (isIOS || isDesktop)
                    ShioriButton.secondary(
                      icon: Symbols.style_rounded,
                      label: w.ankiSent == null
                          ? l10n.anki_add
                          : l10n.anki_added,
                      onPressed: () => addToAnki(sheet, ref, w),
                    ),
                  if (w.note?.isEmpty ?? true)
                    ShioriButton.secondary(
                      icon: Symbols.edit_note_rounded,
                      label: l10n.book_note_hint,
                      onPressed: () => edit(note: true),
                    ),
                  if (w.link != null)
                    ShioriButton.secondary(
                      icon: Symbols.menu_book_rounded,
                      label: l10n.vocabulary_go_to_place,
                      onPressed: () {
                        Navigator.pop(sheet);
                        goToPlace(context, w);
                      },
                    ),
                  ShioriButton.secondary(
                    icon: Symbols.delete_rounded,
                    label: l10n.delete,
                    destructive: true,
                    onPressed: () {
                      Navigator.pop(sheet);
                      onDelete();
                    },
                  ),
                ],
              ),
            ],
          ),
        );
      },
    ),
  );
  // Read aloud waits while a word is heard.
  // Over a word card the voice waits for that one.
  return waits ? sheet : sheet.whenComplete(voice.goOn);
}

/// The meaning, or the [note], edited by hand; null when nothing changed.
Future<VocabularyWord?> editSavedWord(
  BuildContext sheet,
  VocabularyWord w, {
  required bool note,
}) async {
  final old = note ? w.note ?? '' : w.meaning;
  final text = await editBookNote(
    sheet,
    text: w.word,
    note: old,
    color: sheet.shiori.color.fgMuted,
    hint: note ? null : '',
  );
  if (text == null || text == old) return null;
  // As it is by now: a sync may have brought another version meanwhile.
  final row = vocabularyRepository.find(w.word, w.sentence);
  if (row == null || row.id != w.id) return null;
  // Emptied, not null: sync keeps the old note where none comes.
  note ? row.note = text : row.meaning = text;
  await vocabularyRepository.save(row);
  return row;
}
