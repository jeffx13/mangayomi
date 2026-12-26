import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:json_view/json_view.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/modules/browse/extension/source_test_run.dart';
import 'package:mangayomi/modules/source/widget/filter_widget.dart';
import 'package:mangayomi/providers/browse_state_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/services/get_filter_list.dart';
import 'package:mangayomi/services/search.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// What to run and with what, the buttons, then what came back.
class SourceTestPanel extends ConsumerWidget {
  const SourceTestPanel({super.key, required this.run});

  final SourceTestRun run;
  Source? get source => run.source;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ListenableBuilder(
    listenable: run,
    builder: (context, _) => _panel(context, ref),
  );

  Widget _panel(BuildContext context, WidgetRef ref) {
    final filterList = source != null
        ? getFilterList(source: source!)
        : <dynamic>[];
    final l10n = context.l10n;
    final services = _services(source);
    final inputs = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ShioriValueRow<int>(
          title: l10n.code_function,
          icon: _serviceIcon(run.serviceIndex),
          value: run.serviceIndex,
          options: [
            for (final (name, index) in services)
              ShioriChoice(index, name, icon: _serviceIcon(index)),
          ],
          onChanged: run.select,
        ),
        if (run.serviceIndex <= 2)
          _TestField(
            label: l10n.code_page,
            hint: "1",
            icon: Symbols.numbers_rounded,
            initialValue: '${run.page}',
            number: true,
            onChanged: (v) => run.page = int.tryParse(v) ?? 1,
          ),
        if (run.serviceIndex == 2)
          _TestField(
            label: l10n.code_query,
            hint: "one piece",
            icon: Symbols.search_rounded,
            initialValue: run.query,
            onChanged: (v) => run.query = v,
          ),
        if (run.serviceIndex >= 3 && run.serviceIndex <= 6)
          _TestField(
            label: l10n.code_url,
            hint: "https://…",
            icon: Symbols.link_rounded,
            initialValue: run.url,
            address: true,
            onChanged: (v) => run.url = v,
          ),
        if (run.serviceIndex == 7)
          _TestField(
            label: l10n.code_html,
            hint: "<p>Text</p>",
            icon: Symbols.code_rounded,
            initialValue: run.html,
            onChanged: (v) => run.html = v,
          ),
        Padding(
          padding: const EdgeInsets.all(ShioriSpace.s12),
          child: Wrap(
            spacing: ShioriSpace.s8,
            runSpacing: ShioriSpace.s8,
            alignment: WrapAlignment.center,
            children: [
              ShioriButton(
                icon: Symbols.play_arrow_rounded,
                label: l10n.code_execute,
                onPressed: run.isLoading
                    ? null
                    : () => run.execute(
                        filterList,
                        ref.read(androidProxyServerStateProvider),
                      ),
              ),
              if (run.serviceIndex == 2 && filterList.isNotEmpty)
                ShioriButton.secondary(
                  icon: Symbols.filter_alt_rounded,
                  label: l10n.filter,
                  onPressed: run.isLoading
                      ? null
                      : () => _searchWithFilters(context, filterList),
                ),
              ShioriButton.quiet(
                icon: Symbols.refresh_rounded,
                label: l10n.reset,
                onPressed: run.reset,
              ),
            ],
          ),
        ),
      ],
    );
    // A phone on its side is shorter than the inputs: they scroll then.
    return LayoutBuilder(
      builder: (context, constraints) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: constraints.maxHeight * 3 / 4,
            ),
            child: SingleChildScrollView(primary: false, child: inputs),
          ),
          Divider(height: 1, color: context.shiori.color.hairline),
          Expanded(child: _result(context)),
        ],
      ),
    );
  }

  /// Picks the search's filters in a sheet, then searches with them.
  Future<void> _searchWithFilters(
    BuildContext context,
    List<dynamic> filterList,
  ) async {
    if (source == null) return;
    if (run.filters.isEmpty) run.filters = filterList;
    // A turned phone drops this panel while the sheet is up.
    final container = ProviderScope.containerOf(context, listen: false);
    final res = await _filterSheet(context);
    if (res != 'filter') return;
    await run.show(
      () => container.read(
        searchProvider(
          source: source!,
          query: run.query,
          page: run.page,
          filterList: run.filters,
        ).future,
      ),
    );
  }

  Future<String?> _filterSheet(BuildContext context) {
    return showShioriSheet<String>(
      context,
      title: context.l10n.filter,
      scrollable: false,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setState) => FilterSheetBody(
          filters: run.filters,
          onChanged: (values) => setState(() => run.filters = values),
          onReset: () =>
              setState(() => run.filters = getFilterList(source: source!)),
          onApply: () => Navigator.pop(sheetContext, 'filter'),
          resetLabel: context.l10n.reset,
          applyLabel: context.l10n.filter,
        ),
      ),
    );
  }

  Widget _result(BuildContext context) {
    final tokens = context.shiori;
    final l10n = context.l10n;
    if (run.error) {
      return SingleChildScrollView(
        padding: const EdgeInsets.all(ShioriSpace.s16),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.errorContainer,
            borderRadius: BorderRadius.circular(ShioriShape.card),
          ),
          child: Padding(
            padding: const EdgeInsets.all(ShioriSpace.s16),
            child: SelectableText(
              run.errorText,
              style: tokens.text.meta.copyWith(
                fontFamily: 'monospace',
                color: Theme.of(context).colorScheme.onErrorContainer,
              ),
            ),
          ),
        ),
      );
    }
    if (run.isLoading) {
      return Center(child: ShioriLoading(label: l10n.code_executing));
    }
    if (run.result != null) {
      return Padding(
        padding: const EdgeInsets.all(ShioriSpace.s12),
        child: JsonConfig(
          data: JsonConfigData(
            gap: 100,
            style: const JsonStyleScheme(
              quotation: JsonQuotation.same('"'),
              openAtStart: false,
              arrow: Icon(Symbols.arrow_forward_rounded, fill: 1),
              depth: 4,
            ),
            color: const JsonColorScheme(),
          ),
          child: JsonView(json: run.result),
        ),
      );
    }
    return Center(
      child: SingleChildScrollView(
        child: ShioriEmptyState(
          mood: ShioriMood.smiling,
          title: l10n.code_no_result,
          message: l10n.code_no_result_message,
          compact: true,
        ),
      ),
    );
  }
}

List<(String, int)> _services(Source? source) => [
  ("getPopular", 0),
  ("getLatestUpdates", 1),
  ("search", 2),
  ("getDetail", 3),
  if (source?.itemType == ItemType.manga) ("getPageList", 4),
  if (source?.itemType == ItemType.anime) ("getVideoList", 5),
  if (source?.itemType == ItemType.novel) ("getHtmlContent", 6),
  if (source?.itemType == ItemType.novel) ("cleanHtmlContent", 7),
];

IconData _serviceIcon(int index) => switch (index) {
  0 => Symbols.star_rounded,
  1 => Symbols.update_rounded,
  2 => Symbols.search_rounded,
  3 => Symbols.info_rounded,
  4 => Symbols.image_rounded,
  5 => Symbols.video_library_rounded,
  6 => Symbols.article_rounded,
  7 => Symbols.cleaning_services_rounded,
  _ => Symbols.code_rounded,
};

/// An input of the test: the app's text field, with what it is for.
class _TestField extends StatefulWidget {
  const _TestField({
    required this.label,
    required this.hint,
    required this.icon,
    required this.initialValue,
    required this.onChanged,
    this.number = false,
    this.address = false,
  });

  final String label;
  final String hint;
  final IconData icon;
  final String initialValue;
  final ValueChanged<String> onChanged;
  final bool number;

  /// An address, which is mostly pasted.
  final bool address;

  @override
  State<_TestField> createState() => _TestFieldState();
}

class _TestFieldState extends State<_TestField> {
  late final _field = TextEditingController(text: widget.initialValue);

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final plain = InputDecoration(
      labelText: widget.label,
      hintText: widget.hint,
      isDense: true,
      prefixIcon: Icon(widget.icon, size: 20),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: ShioriSpace.s16,
        vertical: ShioriSpace.s4,
      ),
      child: TextFormField(
        controller: _field,
        keyboardType: widget.number ? TextInputType.number : TextInputType.text,
        onChanged: widget.onChanged,
        style: context.shiori.text.row,
        decoration: widget.address
            ? pasteDecoration(plain, _field, onPasted: widget.onChanged)
            : plain,
      ),
    );
  }
}
