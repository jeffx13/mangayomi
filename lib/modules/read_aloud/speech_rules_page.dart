import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/book_reader/book_reader_options.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/modules/read_aloud/speech_rules.dart';
import 'package:mangayomi/modules/widgets/row_handle.dart';
import 'package:mangayomi/modules/widgets/swipe_to_delete.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/router/router.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:shiori/shiori.dart';

Future<void> showSpeechRules(BuildContext context) =>
    Navigator.of(context).push(createRoute(page: const SpeechRulesPage()));

class SpeechRulesPage extends ConsumerWidget {
  const SpeechRulesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final rules = ref.watch(bookReaderOptionsProvider).speechRules;
    final notifier = ref.read(bookReaderOptionsProvider.notifier);
    void edit(List<SpeechRule> Function(List<SpeechRule> rules) change) =>
        notifier.set((o) => o.speechRules = change([...o.speechRules]));

    Future<void> open([int? index]) async {
      final rule = await showDialog<SpeechRule>(
        context: context,
        builder: (_) => _RuleDialog(rule: index == null ? null : rules[index]),
      );
      if (rule == null) return;
      edit(
        (r) => index == null
            ? (r..add(rule))
            : (r..[index] = rule.copyWith(enabled: r[index].enabled)),
      );
    }

    void remove(int index) {
      final rule = rules[index];
      edit((r) => r..removeAt(index));
      botToast(
        l10n.speech_rule_deleted,
        second: 10,
        actions: [
          ShioriToastAction(
            l10n.undo,
            () => edit((r) => r..insert(index.clamp(0, r.length), rule)),
          ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.speech_rules)),
      floatingActionButton: rules.isEmpty
          ? null
          : FloatingActionButton.extended(
              tooltip: l10n.speech_rule_add,
              onPressed: open,
              icon: const Icon(Symbols.add_rounded),
              label: Text(l10n.add),
            ),
      body: rules.isEmpty
          ? ShioriEmptyState(
              mood: ShioriMood.smiling,
              title: l10n.speech_rules_none,
              message: l10n.speech_rules_empty,
              actionLabel: l10n.speech_rule_add,
              onAction: open,
            )
          : ReorderableListView.builder(
              buildDefaultDragHandles: false,
              // Room for the button over the last row.
              padding:
                  const EdgeInsets.only(bottom: ShioriSpace.s48 * 2) +
                  pageBottomInsets(context),
              itemCount: rules.length,
              onReorderItem: (from, to) =>
                  edit((r) => r..insert(to, r.removeAt(from))),
              itemBuilder: (context, i) {
                final rule = rules[i];
                return SwipeToDelete(
                  key: ObjectKey(rule),
                  onDelete: () => remove(i),
                  child: Row(
                    children: [
                      RowHandle(i),
                      Expanded(
                        child: ListTile(
                          title: Text(
                            rule.find,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: rule.regex
                                ? const TextStyle(fontFamily: 'monospace')
                                : null,
                          ),
                          subtitle: Text(
                            rule.replace.isEmpty
                                ? l10n.speech_rule_silent
                                : '→ ${rule.replace}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          onTap: () => open(i),
                          trailing: Semantics(
                            label: rule.find,
                            child: Switch(
                              value: rule.enabled,
                              onChanged: (v) => edit(
                                (r) => r..[i] = rule.copyWith(enabled: v),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}

class _RuleDialog extends StatefulWidget {
  const _RuleDialog({this.rule});
  final SpeechRule? rule;

  @override
  State<_RuleDialog> createState() => _RuleDialogState();
}

class _RuleDialogState extends State<_RuleDialog> {
  late final _find = TextEditingController(text: widget.rule?.find);
  late final _replace = TextEditingController(text: widget.rule?.replace);
  final _sample = TextEditingController();
  late bool _regex = widget.rule?.regex ?? false;

  @override
  void dispose() {
    _find.dispose();
    _replace.dispose();
    _sample.dispose();
    super.dispose();
  }

  SpeechRule get _draft =>
      SpeechRule(find: _find.text, replace: _replace.text, regex: _regex);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final error = _regex ? validateSpeechPattern(_find.text) : null;
    final sample = _sample.text.isEmpty ? _find.text : _sample.text;
    final spoken = applySpeechRules(sample, [_draft]).text;
    return ShioriDialog(
      title: widget.rule == null ? l10n.speech_rule_add : l10n.speech_rule_edit,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _find,
            autofocus: true,
            autocorrect: false,
            decoration: InputDecoration(
              labelText: l10n.speech_rule_find,
              errorText: error,
              errorMaxLines: 3,
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: ShioriSpace.s8),
          TextField(
            controller: _replace,
            autocorrect: false,
            decoration: InputDecoration(labelText: l10n.speech_rule_replace),
            onChanged: (_) => setState(() {}),
          ),
          // The row's own margin would set it in from the fields.
          ListTileTheme.merge(
            contentPadding: EdgeInsets.zero,
            child: ShioriSwitchRow(
              title: l10n.speech_rule_regex,
              value: _regex,
              onChanged: (v) => setState(() => _regex = v),
            ),
          ),
          TextField(
            controller: _sample,
            decoration: InputDecoration(labelText: l10n.speech_rule_sample),
            onChanged: (_) => setState(() {}),
          ),
          if (_find.text.isNotEmpty && error == null)
            Padding(
              padding: const EdgeInsets.only(top: ShioriSpace.s12),
              child: Text(
                spoken.trim().isEmpty
                    ? l10n.speech_rule_silent
                    : l10n.speech_rule_sounds(spoken),
              ),
            ),
        ],
      ),
      actions: [
        ShioriButton.quiet(
          label: l10n.cancel,
          onPressed: () => Navigator.pop(context),
        ),
        ShioriButton(
          label: l10n.save,
          onPressed: _find.text.isEmpty || error != null
              ? null
              : () => Navigator.pop(context, _draft),
        ),
      ],
    );
  }
}
