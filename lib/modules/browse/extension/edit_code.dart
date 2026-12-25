// shiori-file: a code editor: its syntax colours and type are the editor's, not the app's
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/repositories/source_repository.dart';
import 'package:mangayomi/modules/browse/extension/widgets/extension_code_selection_toolbar.dart';
import 'package:mangayomi/modules/browse/extension/source_test_run.dart';
import 'package:mangayomi/modules/browse/extension/widgets/source_console.dart';
import 'package:mangayomi/modules/browse/extension/widgets/source_test_panel.dart';
import 'package:mangayomi/providers/app_font_family.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/extensions/build_context_extensions.dart';
import 'package:mangayomi/utils/language.dart';
import 'package:re_editor/re_editor.dart';
import 'package:re_highlight/languages/dart.dart';
import 'package:re_highlight/languages/javascript.dart';
import 'package:re_highlight/styles/vs2015.dart';

class CodeEditorPage extends ConsumerStatefulWidget {
  final int? sourceId;
  const CodeEditorPage({super.key, this.sourceId});

  @override
  ConsumerState<CodeEditorPage> createState() => _CodeEditorPageState();
}

class _CodeEditorPageState extends ConsumerState<CodeEditorPage> {
  late final source = widget.sourceId == null
      ? null
      : sourceRepository.getById(widget.sourceId!);
  final CodeLineEditingController _controller = CodeLineEditingController();
  late final SelectionToolbarController _selectionToolbarController =
      createExtensionCodeSelectionToolbar();
  Timer? _saveDebounceTimer;
  late final _run = SourceTestRun(source, _controller);
  final _log = SourceLog();

  void _persistSourceCodeNow() {
    if (source == null) return;
    sourceRepository.save(source!);
  }

  /// The phone shows one of these at a time; a wide screen shows them all.
  _CodeView _view = _CodeView.code;

  @override
  void initState() {
    super.initState();
    _controller.text = source?.sourceCode ?? "";
  }

  @override
  void dispose() {
    if (_saveDebounceTimer?.isActive ?? false) {
      _saveDebounceTimer!.cancel();
      _persistSourceCodeNow();
    }
    _log.dispose();
    _run.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appFontFamily = ref.watch(appFontFamilyProvider.select((t) => t.$2));
    final tokens = context.shiori;
    final editor = _editor(context, appFontFamily);
    final runPanel = SourceTestPanel(run: _run);
    final console = SourceConsole(log: _log);
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              source?.name ?? context.l10n.code_editor,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: tokens.text.row.copyWith(
                color: tokens.color.fg,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (source != null)
              Text(
                languageName(context, source!.lang ?? ''),
                style: tokens.caption,
              ),
          ],
        ),
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: const BackButtonIcon(),
          onPressed: () {
            if (source != null) sourceRepository.save(source!);
            Navigator.pop(context, source);
          },
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          // Side by side when wide; on a phone one at a time.
          if (context.isTablet) {
            return Padding(
              padding: const EdgeInsets.all(ShioriSpace.s12),
              child: Column(
                spacing: ShioriSpace.s12,
                children: [
                  Expanded(
                    child: Row(
                      spacing: ShioriSpace.s12,
                      children: [
                        Expanded(flex: 7, child: _panel(context, editor)),
                        Expanded(flex: 3, child: _panel(context, runPanel)),
                      ],
                    ),
                  ),
                  SizedBox(height: 200, child: console),
                ],
              ),
            );
          }
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  ShioriSpace.s16,
                  ShioriSpace.s4,
                  ShioriSpace.s16,
                  ShioriSpace.s8,
                ),
                child: ShioriSegmentedControl<_CodeView>(
                  segments: [
                    ShioriSegment(
                      value: _CodeView.code,
                      label: context.l10n.code_view_code,
                      icon: Symbols.code_rounded,
                    ),
                    ShioriSegment(
                      value: _CodeView.test,
                      label: context.l10n.code_view_test,
                      icon: Symbols.play_arrow_rounded,
                    ),
                    ShioriSegment(
                      value: _CodeView.console,
                      label: context.l10n.code_view_console,
                      icon: Symbols.terminal_rounded,
                    ),
                  ],
                  selected: _view,
                  onSelected: (view) => setState(() => _view = view),
                ),
              ),
              Expanded(
                child: switch (_view) {
                  _CodeView.code => editor,
                  _CodeView.test => runPanel,
                  _CodeView.console => Padding(
                    padding: const EdgeInsets.fromLTRB(
                      ShioriSpace.s12,
                      0,
                      ShioriSpace.s12,
                      ShioriSpace.s12,
                    ),
                    child: console,
                  ),
                },
              ),
            ],
          );
        },
      ),
    );
  }

  /// A pane of the wide layout: the app's hairline round the content.
  Widget _panel(BuildContext context, Widget child) {
    final tokens = context.shiori;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tokens.color.ink1,
        borderRadius: BorderRadius.circular(ShioriShape.card),
        border: Border.all(color: tokens.color.hairline),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(ShioriShape.card),
        child: child,
      ),
    );
  }

  Widget _editor(BuildContext context, String? appFontFamily) {
    return CodeEditor(
      toolbarController:
          defaultTargetPlatform == TargetPlatform.iOS ||
              defaultTargetPlatform == TargetPlatform.android
          ? _selectionToolbarController
          : null,
      style: CodeEditorStyle(
        fontSize: 15,
        fontFamily: appFontFamily,
        codeTheme: CodeHighlightTheme(
          languages: {
            'dart': CodeHighlightThemeMode(mode: langDart),
            'javascript': CodeHighlightThemeMode(mode: langJavascript),
          },
          theme: vs2015Theme,
        ),
      ),
      controller: _controller,
      onChanged: (_) {
        source?.sourceCode = _controller.text;
        if (source != null && context.mounted) {
          _saveDebounceTimer?.cancel();
          _saveDebounceTimer = Timer(
            const Duration(milliseconds: 1500),
            _persistSourceCodeNow,
          );
        }
      },
      wordWrap: false,
      indicatorBuilder:
          (context, editingController, chunkController, notifier) {
            return Row(
              children: [
                DefaultCodeLineNumber(
                  controller: editingController,
                  notifier: notifier,
                ),
                DefaultCodeChunkIndicator(
                  width: 20,
                  controller: chunkController,
                  notifier: notifier,
                ),
              ],
            );
          },
      leadingDivider: Container(width: 1, color: context.shiori.color.hairline),
    );
  }
}

enum _CodeView { code, test, console }
