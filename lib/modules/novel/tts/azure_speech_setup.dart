import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/eval/model/m_bridge.dart' show botToast;
import 'package:mangayomi/modules/novel/tts/azure_speech_settings.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:shiori/shiori.dart';

const _commonRegions = [
  'eastus',
  'westus2',
  'westeurope',
  'southeastasia',
  'japaneast',
];

/// Asks for the Azure Speech key and region; true when they were saved or
/// removed, false when left as they were.
Future<bool> showAzureSpeechSetup(BuildContext context) async {
  final current = await AzureSpeechSettings.load();
  final used = await (await azureUsage()).charactersThisMonth();
  if (!context.mounted) return false;
  final changed = await showDialog<bool>(
    context: context,
    builder: (_) => _SetupDialog(current: current, used: used),
  );
  return changed ?? false;
}

class _SetupDialog extends StatefulWidget {
  const _SetupDialog({required this.current, required this.used});

  final AzureSpeechSettings current;
  final int used;

  @override
  State<_SetupDialog> createState() => _SetupDialogState();
}

class _SetupDialogState extends State<_SetupDialog> {
  late final _key = TextEditingController(text: widget.current.key);
  late final _region = TextEditingController(
    text: widget.current.region.isEmpty ? 'eastus' : widget.current.region,
  );
  var _hidden = true;
  var _checking = false;
  String? _result;
  var _failed = false;

  AzureSpeechSettings get _entered => AzureSpeechSettings(
    key: _key.text.trim(),
    // The portal also writes it East US.
    region: _region.text.replaceAll(RegExp(r'\s'), '').toLowerCase(),
  );

  @override
  void dispose() {
    _key.dispose();
    _region.dispose();
    super.dispose();
  }

  Future<void> _check() async {
    final l10n = context.l10n;
    setState(() {
      _checking = true;
      _result = null;
    });
    String message;
    var failed = false;
    try {
      final voices = await _entered.client(null).voices();
      message = l10n.tts_azure_ok(voices.length);
    } catch (e) {
      message = '$e';
      failed = true;
    }
    if (!mounted) return;
    setState(() {
      _checking = false;
      _result = message;
      _failed = failed;
    });
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final ok = await AzureSpeechSettings.save(_entered);
    if (!ok) botToast(l10n.book_translator_key_failed);
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final canUse = _entered.isSet;
    return ShioriDialog(
      title: l10n.tts_azure,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _key,
            obscureText: _hidden,
            autocorrect: false,
            enableSuggestions: false,
            onChanged: (_) => setState(() => _result = null),
            decoration: InputDecoration(
              isDense: true,
              labelText: l10n.tts_azure_key,
              border: const OutlineInputBorder(),
              suffixIcon: IconButton(
                tooltip: _hidden
                    ? l10n.book_translator_show_key
                    : l10n.book_translator_hide_key,
                icon: Icon(
                  _hidden
                      ? Symbols.visibility_rounded
                      : Symbols.visibility_off_rounded,
                  fill: 1,
                ),
                onPressed: () => setState(() => _hidden = !_hidden),
              ),
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _region,
            autocorrect: false,
            enableSuggestions: false,
            onChanged: (_) => setState(() => _result = null),
            decoration: InputDecoration(
              isDense: true,
              labelText: l10n.tts_azure_region,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            children: [
              for (final r in _commonRegions)
                ActionChip(
                  label: Text(r),
                  visualDensity: VisualDensity.compact,
                  onPressed: () => setState(() {
                    _region.text = r;
                    _result = null;
                  }),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              ShioriButton.secondary(
                label: l10n.tts_azure_check,
                onPressed: canUse && !_checking ? _check : null,
              ),
              const SizedBox(width: 12),
              if (_checking)
                const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
            ],
          ),
          if (_result != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                _result!,
                style: _failed
                    ? TextStyle(color: Theme.of(context).colorScheme.error)
                    : null,
              ),
            ),
          const SizedBox(height: 10),
          Text(
            l10n.tts_azure_usage(
              NumberFormat.decimalPattern().format(widget.used),
            ),
          ),
          const SizedBox(height: 6),
          Text(l10n.tts_azure_help),
        ],
      ),
      actions: [
        if (widget.current.isSet)
          ShioriButton.quiet(
            label: l10n.remove,
            destructive: true,
            onPressed: () async {
              await AzureSpeechSettings.clear();
              if (context.mounted) Navigator.pop(context, true);
            },
          ),
        ShioriButton.quiet(
          label: l10n.cancel,
          onPressed: () => Navigator.pop(context, false),
        ),
        ShioriButton(label: l10n.save, onPressed: canUse ? _save : null),
      ],
    );
  }
}
