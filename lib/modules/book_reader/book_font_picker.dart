import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/modules/book_reader/book_reader_options.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/book_reader/book_fonts.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/extensions/others.dart';
import 'package:shiori/shiori.dart';

class BookFontPicker extends ConsumerWidget {
  const BookFontPicker({super.key, required this.chinese});

  /// Whether the open book is Chinese; null in Settings, for both kinds.
  final bool? chinese;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final o = ref.watch(bookReaderOptionsProvider);
    void set(void Function(BookReaderOptions o) change) =>
        ref.read(bookReaderOptionsProvider.notifier).set(change);
    final l10n = context.l10n;

    Widget group(String title, List<Widget> children) =>
        ShioriSettingsGroup(title: title, children: children);

    Widget chips(List<Widget> chips) => SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: ShioriSpace.s16),
      child: Row(spacing: ShioriSpace.s8, children: chips),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (chinese != true)
          group(l10n.book_font, [
            chips([
              for (final f in bookFonts)
                ChoiceChip(
                  label: Text(
                    f.css == 'original' ? l10n.book_font_original : f.label,
                    style: TextStyle(fontFamily: f.family),
                  ),
                  selected: o.font == f.css,
                  onSelected: (_) => set((x) => x.font = f.css),
                ),
            ]),
          ]),
        if (chinese != false)
          group(chinese == null ? l10n.book_font_zh : l10n.book_font, [
            chips([
              for (final f in chineseFonts)
                _ChineseFontChip(f, deletable: chinese == null),
            ]),
          ]),
      ],
    );
  }
}

class _ChineseFontChip extends ConsumerStatefulWidget {
  const _ChineseFontChip(this.font, {required this.deletable});
  final ChineseFont font;

  final bool deletable;

  @override
  ConsumerState<_ChineseFontChip> createState() => _ChineseFontChipState();
}

class _ChineseFontChipState extends ConsumerState<_ChineseFontChip> {
  static final _noProgress = ValueNotifier<double?>(null);

  late final _options = ref.read(bookReaderOptionsProvider.notifier);
  late final _id = widget.font.id;
  late final _file = widget.font.file;
  late bool _here = _file == null;

  @override
  void initState() {
    super.initState();
    _file?.changed.addListener(_look);
    _look();
  }

  @override
  void dispose() {
    _file?.changed.removeListener(_look);
    super.dispose();
  }

  Future<void> _look() async {
    final size = await _file?.size().then<int?>(
      (s) => s,
      onError: (Object _) => null,
    );
    if (mounted) setState(() => _here = _file == null || size != null);
  }

  Future<void> _pick() async {
    final failed = context.l10n.book_font_failed;
    final options = _options;
    if (_file case final file? when !_here) {
      if (file.progress.value != null) return;
      try {
        await file.download();
      } catch (e) {
        debugPrint('font download: $e');
        botToast(failed);
        return;
      }
    }
    options.set((o) => o.fontZh = _id);
  }

  Future<void> _delete() async {
    final l10n = context.l10n;
    final file = _file!;
    final confirmed = await showShioriConfirm(
      context,
      title: widget.font.label,
      message: l10n.book_font_delete_msg(
        file.downloadBytes.formattedFileSize(),
      ),
      confirmLabel: l10n.delete,
      cancelLabel: l10n.cancel,
      destructive: true,
    );
    if (!confirmed) return;
    _options.set((o) {
      if (o.fontZh == _id) o.fontZh = 'original';
    });
    await file.delete();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final selected = ref.watch(
      bookReaderOptionsProvider.select((o) => o.fontZh == _id),
    );
    final name = _id == 'original'
        ? l10n.book_font_original
        : widget.font.label;
    final size = _file?.downloadBytes.formattedFileSize();
    return ValueListenableBuilder<double?>(
      valueListenable: _file?.progress ?? _noProgress,
      builder: (context, progress, _) => InputChip(
        avatar: progress != null
            ? CircularProgressIndicator(
                value: progress == 0 ? null : progress,
                strokeWidth: 2,
              )
            : _here
            ? null
            : const Icon(Symbols.download_rounded),
        label: Text(_here ? name : '$name · $size'),
        selected: selected && _here,
        onSelected: (_) => _pick(),
        onDeleted: widget.deletable && _here && _file != null ? _delete : null,
        deleteIcon: const Icon(Symbols.delete_rounded),
        deleteButtonTooltipMessage: l10n.delete,
      ),
    );
  }
}
