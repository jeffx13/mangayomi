import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/library/providers/add_torrent.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:shiori/shiori.dart';

/// Adds a torrent by its URL or its .torrent file, to [manga] where given.
void addTorrent(BuildContext context, {Manga? manga}) {
  final l10n = context.l10n;
  String torrentUrl = "";
  // Not disposed: the closing dialog still reads it.
  final url = TextEditingController();
  bool isLoading = false;
  showDialog(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => Consumer(
        builder: (context, ref, _) {
          Future<void> add({required bool fromUrl}) async {
            setState(() => isLoading = true);
            try {
              await ref.read(
                addTorrentFromUrlOrFromFileProvider(
                  manga,
                  init: true,
                  url: fromUrl ? torrentUrl : null,
                ).future,
              );
            } catch (e) {
              // The dialog stays open to fix the link or pick again.
              botToast(errorToastMessage(e, maxLength: 120), second: 4);
              if (context.mounted) setState(() => isLoading = false);
              return;
            }
            if (!context.mounted) return;
            setState(() => isLoading = false);
            Navigator.pop(context);
          }

          return PopScope(
            canPop: !isLoading,
            child: ShioriDialog(
              title: l10n.add_torrent,
              content: TextField(
                enabled: !isLoading,
                keyboardType: TextInputType.url,
                onChanged: (value) => setState(() => torrentUrl = value),
                controller: url,
                decoration: pasteDecoration(
                  InputDecoration(
                    labelText: l10n.torrent_url,
                    hintText: l10n.enter_torrent_hint_text,
                  ),
                  url,
                  onPasted: (value) => setState(() => torrentUrl = value),
                  enabled: !isLoading,
                ),
              ),
              actions: [
                ShioriButton.quiet(
                  label: l10n.cancel,
                  onPressed: isLoading ? null : () => Navigator.pop(context),
                ),
                if (isLoading)
                  const Padding(
                    padding: EdgeInsets.all(ShioriSpace.s8),
                    child: ShioriLoading.inline(),
                  )
                else ...[
                  ShioriButton.secondary(
                    icon: Symbols.file_open_rounded,
                    label: l10n.import_files,
                    onPressed: () => add(fromUrl: false),
                  ),
                  ShioriButton(
                    label: l10n.add,
                    onPressed: torrentUrl.trim().isEmpty
                        ? null
                        : () => add(fromUrl: true),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    ),
  );
}
