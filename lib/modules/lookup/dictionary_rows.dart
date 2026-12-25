import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/modules/book_reader/book_reader_options.dart';

import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/lookup/lookup_texts.dart';
import 'package:mangayomi/modules/lookup/lookup_sources.dart';
import 'package:mangayomi/modules/lookup/offline_dictionary.dart';
import 'package:mangayomi/modules/widgets/row_handle.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/extensions/others.dart';
import 'package:mangayomi/utils/reorder.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

Future<void> showDictionaries(BuildContext context, String group) =>
    showShioriSheet<void>(
      context,
      title: dictionaryGroupName(context, group),
      useRootNavigator: false,
      scrollable: false,
      builder: (_) => DictionaryRows(
        group,
        footer: Padding(
          padding: const EdgeInsets.fromLTRB(
            ShioriSpace.s16,
            ShioriSpace.s4,
            ShioriSpace.s16,
            ShioriSpace.s8,
          ),
          child: Builder(
            builder: (context) => Text(
              context.l10n.book_dictionaries_order_note,
              style: context.shiori.text.meta.copyWith(
                color: context.shiori.color.fgMuted,
              ),
            ),
          ),
        ),
      ),
    );

/// Those that don't work here are left out.
class DictionaryRows extends ConsumerWidget {
  const DictionaryRows(this.group, {super.key, this.footer});

  /// A key of [dictionaryGroups].
  final String group;
  final Widget? footer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final o = ref.watch(bookReaderOptionsProvider);
    final options = ref.read(bookReaderOptionsProvider.notifier);
    final ids = dictionaryList(o, group);
    return ReorderableListView.builder(
      shrinkWrap: true,
      padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
      buildDefaultDragHandles: false,
      footer: footer,
      itemCount: ids.length,
      onReorderItem: (from, to) => options.set(
        (x) => x.dictionaryOrder = {
          ...x.dictionaryOrder,
          group: moveItem(ids, from, to),
        },
      ),
      itemBuilder: (context, i) {
        final id = ids[i];
        final files = switch (id) {
          'offline' => OfflineDictionaryFiles.english,
          'cedict' => OfflineDictionaryFiles.chinese,
          _ => null,
        };
        return Material(
          key: ValueKey('$group:$id'),
          type: MaterialType.transparency,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RowHandle(i),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ShioriSwitchRow(
                      title: dictionaryLabel(context, id),
                      subtitle: dictionaryAbout(context, id),
                      value: dictionaryOn(o, group, id),
                      onChanged: (on) => options.set(
                        (x) => x.dictionariesOff = [
                          ...x.dictionariesOff.where((e) => e != '$group:$id'),
                          if (!on) '$group:$id',
                        ],
                      ),
                    ),
                    if (files != null)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: ShioriSpace.s16,
                        ),
                        child: _OfflineState(files: files),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _OfflineState extends StatefulWidget {
  const _OfflineState({required this.files});
  final OfflineDictionaryFiles files;

  @override
  State<_OfflineState> createState() => _OfflineStateState();
}

class _OfflineStateState extends State<_OfflineState> {
  OfflineDictionaryFiles get _files => widget.files;
  int? _size;

  @override
  void initState() {
    super.initState();
    _files.changed.addListener(_refresh);
    _refresh();
  }

  @override
  void dispose() {
    _files.changed.removeListener(_refresh);
    super.dispose();
  }

  Future<void> _refresh() async {
    final size = await _files.size().then<int?>(
      (s) => s,
      onError: (Object _) => null,
    );
    if (mounted) setState(() => _size = size);
  }

  Future<void> _download() async {
    try {
      await _files.download();
    } catch (e) {
      debugPrint('offline dictionary download: $e');
      if (mounted) botToast(context.l10n.book_offline_failed);
    }
  }

  Future<void> _delete() async {
    final l10n = context.l10n;
    final confirmed = await showShioriConfirm(
      context,
      title: l10n.book_offline_dictionary,
      message: l10n.book_offline_delete_msg(
        _files.downloadBytes.formattedFileSize(),
      ),
      confirmLabel: l10n.delete,
      cancelLabel: l10n.cancel,
      destructive: true,
    );
    if (!confirmed) return;
    try {
      await _files.delete();
    } on FileSystemException {
      if (mounted) botToast(l10n.book_offline_delete_failed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final size = _size;
    final style = TextButton.styleFrom(
      minimumSize: Size.square(context.shiori.density.minTarget),
      padding: const EdgeInsets.symmetric(horizontal: 8),
    );
    return ValueListenableBuilder<double?>(
      valueListenable: _files.progress,
      builder: (context, progress, _) => Wrap(
        spacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: progress != null
            ? [
                SizedBox.square(
                  dimension: 16,
                  child: CircularProgressIndicator(
                    value: progress == 0 ? null : progress,
                    strokeWidth: 2,
                  ),
                ),
                Text(l10n.book_offline_downloading((progress * 100).round())),
              ]
            : size != null
            ? [
                Text(
                  '${l10n.book_lookup_on_device} · '
                  '${size.formattedFileSize()}',
                ),
                TextButton(
                  style: style,
                  onPressed: _delete,
                  child: Text(l10n.delete),
                ),
              ]
            : [
                Text(l10n.book_offline_state_missing),
                TextButton(
                  style: style,
                  onPressed: _download,
                  child: Text(
                    l10n.book_offline_download(
                      _files.downloadBytes.formattedFileSize(),
                    ),
                  ),
                ),
              ],
      ),
    );
  }
}
