import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/novel/book_reader/book_reader_options.dart';
import 'package:mangayomi/modules/novel/tts/speech_rules.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/router/router.dart';

/// Opens the pronunciation rules, a page of their own.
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
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(l10n.speech_rule_deleted),
            action: SnackBarAction(
              label: l10n.undo,
              onPressed: () =>
                  edit((r) => r..insert(index.clamp(0, r.length), rule)),
            ),
          ),
        );
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.speech_rules)),
      floatingActionButton: FloatingActionButton(
        tooltip: l10n.speech_rule_add,
        onPressed: open,
        child: const Icon(Icons.add),
      ),
      body: rules.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  l10n.speech_rules_empty,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            )
          : ReorderableListView.builder(
              padding: const EdgeInsets.only(bottom: 88),
              itemCount: rules.length,
              onReorderItem: (from, to) =>
                  edit((r) => r..insert(to, r.removeAt(from))),
              itemBuilder: (context, i) {
                final rule = rules[i];
                return Dismissible(
                  key: ObjectKey(rule),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    color: Theme.of(context).colorScheme.errorContainer,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 24),
                    child: const Icon(Icons.delete_outline),
                  ),
                  onDismissed: (_) => remove(i),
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
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Switch(
                          value: rule.enabled,
                          onChanged: (v) =>
                              edit((r) => r..[i] = rule.copyWith(enabled: v)),
                        ),
                        ReorderableDragStartListener(
                          index: i,
                          child: const Padding(
                            padding: EdgeInsets.all(8),
                            child: Icon(Icons.drag_handle),
                          ),
                        ),
                      ],
                    ),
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
    final scheme = Theme.of(context).colorScheme;
    final error = _regex ? validateSpeechPattern(_find.text) : null;
    final sample = _sample.text.isEmpty ? _find.text : _sample.text;
    final spoken = applySpeechRules(sample, [_draft]).text;
    return AlertDialog(
      title: Text(
        widget.rule == null ? l10n.speech_rule_add : l10n.speech_rule_edit,
      ),
      content: SingleChildScrollView(
        child: Column(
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
            const SizedBox(height: 8),
            TextField(
              controller: _replace,
              autocorrect: false,
              decoration: InputDecoration(labelText: l10n.speech_rule_replace),
              onChanged: (_) => setState(() {}),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              title: Text(l10n.speech_rule_regex),
              value: _regex,
              onChanged: (v) => setState(() => _regex = v),
            ),
            TextField(
              controller: _sample,
              decoration: InputDecoration(labelText: l10n.speech_rule_sample),
              onChanged: (_) => setState(() {}),
            ),
            if (_find.text.isNotEmpty && error == null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  spoken.trim().isEmpty
                      ? l10n.speech_rule_silent
                      : l10n.speech_rule_sounds(spoken),
                  style: TextStyle(color: scheme.primary),
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        TextButton(
          onPressed: _find.text.isEmpty || error != null
              ? null
              : () => Navigator.pop(context, _draft),
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
