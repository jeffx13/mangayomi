import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/services/external_browser.dart';
import 'package:mangayomi/services/source_failure.dart';
import 'package:mangayomi/services/trackers/bangumi_tracker.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// Signs in to Bangumi by a token made on its own page: true with [login]
/// where it takes it, false where it refuses it.
Future<void> showBangumiTokenSheet(
  BuildContext context, {
  required Future<bool> Function(String token) login,
}) => showShioriSheet<void>(
  context,
  title: context.l10n.login_into('Bangumi'),
  builder: (_) => _TokenSheet(login: login),
);

class _TokenSheet extends StatefulWidget {
  const _TokenSheet({required this.login});

  final Future<bool> Function(String token) login;

  @override
  State<_TokenSheet> createState() => _TokenSheetState();
}

class _TokenSheetState extends State<_TokenSheet> {
  final _token = TextEditingController();
  String? _error;
  bool _checking = false;

  @override
  void dispose() {
    _token.dispose();
    super.dispose();
  }

  Future<void> _check() async {
    final token = _token.text.trim();
    if (token.isEmpty || _checking) return;
    setState(() {
      _checking = true;
      _error = null;
    });
    String? error;
    try {
      if (!await widget.login(token) && mounted) {
        error = context.l10n.bangumi_token_refused;
      }
    } catch (e, stack) {
      recordError(e, stack: stack, source: 'bangumi');
      error = failureInWords(e);
    }
    if (!mounted) return;
    if (error == null) return Navigator.pop(context);
    setState(() {
      _checking = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.shiori;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        ShioriSpace.s16,
        0,
        ShioriSpace.s16,
        ShioriSpace.s16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: ShioriSpace.s12,
        children: [
          Text(
            l10n.bangumi_token_how,
            style: tokens.text.meta.copyWith(color: tokens.color.fgMuted),
          ),
          ShioriButton.secondary(
            label: l10n.bangumi_token_open,
            onPressed: () => ExternalBrowser.open(bangumiTokenPage),
          ),
          TextField(
            controller: _token,
            autocorrect: false,
            enableSuggestions: false,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _check(),
            decoration: pasteDecoration(
              InputDecoration(
                labelText: l10n.bangumi_token,
                errorText: _error,
                errorMaxLines: 3,
              ),
              _token,
              onPasted: (_) => _check(),
              trailing: _checking
                  ? const Padding(
                      padding: EdgeInsets.all(ShioriSpace.s12),
                      child: ShioriLoading.inline(),
                    )
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}
