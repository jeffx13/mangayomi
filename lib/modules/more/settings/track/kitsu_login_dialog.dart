import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/platform_utils.dart';

/// Asks for a Kitsu email and password and signs in with [login]: true when
/// signed in, false when the credentials were rejected, null for any other
/// failure.
Future<void> showKitsuLoginDialog(
  BuildContext context, {
  required Future<bool?> Function(String email, String password) login,
}) => showDialog<void>(
  context: context,
  builder: (_) => _KitsuLoginDialog(login: login),
);

class _KitsuLoginDialog extends StatefulWidget {
  const _KitsuLoginDialog({required this.login});

  final Future<bool?> Function(String email, String password) login;

  @override
  State<_KitsuLoginDialog> createState() => _KitsuLoginDialogState();
}

class _KitsuLoginDialogState extends State<_KitsuLoginDialog> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  String _error = '';
  bool _loading = false;
  bool _obscure = true;

  bool get _canLogin =>
      _email.text.trim().isNotEmpty && _password.text.isNotEmpty;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  Future<void> _doLogin() async {
    setState(() {
      _loading = true;
      _error = '';
    });
    final result = await widget.login(_email.text.trim(), _password.text);
    if (!mounted) return;
    if (result == true) {
      TextInput.finishAutofillContext();
      Navigator.pop(context);
      return;
    }
    final l10n = context.l10n;
    setState(() {
      _loading = false;
      _error = result == false
          ? l10n.wrong_email_or_password
          : l10n.tracker_login_failed('Kitsu');
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PopScope(
      canPop: !_loading,
      child: ShioriDialog(
        title: l10n.login_into('Kitsu'),
        content: AutofillGroup(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: ShioriSpace.s16,
            children: [
              TextField(
                controller: _email,
                focusNode: _emailFocus,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [
                  AutofillHints.email,
                  AutofillHints.username,
                ],
                autofocus: !isTv,
                onChanged: (_) => setState(() {}),
                onSubmitted: (_) => _passwordFocus.requestFocus(),
                decoration: InputDecoration(labelText: l10n.email_adress),
              ),
              TextField(
                controller: _password,
                focusNode: _passwordFocus,
                obscureText: _obscure,
                onChanged: (_) => setState(() {}),
                keyboardType: TextInputType.visiblePassword,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) {
                  if (_canLogin && !_loading) _doLogin();
                },
                enableSuggestions: false,
                autocorrect: false,
                autofillHints: const [AutofillHints.password],
                decoration: InputDecoration(
                  labelText: l10n.password,
                  errorText: _error.isEmpty ? null : _error,
                  errorMaxLines: 3,
                  suffixIcon: IconButton(
                    tooltip: _obscure ? l10n.show_password : l10n.hide_password,
                    onPressed: () => setState(() => _obscure = !_obscure),
                    icon: Icon(
                      _obscure
                          ? Symbols.visibility_rounded
                          : Symbols.visibility_off_rounded,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          ShioriButton.quiet(
            label: l10n.cancel,
            onPressed: _loading ? null : () => Navigator.pop(context),
          ),
          if (_loading)
            const Padding(
              padding: EdgeInsets.all(ShioriSpace.s8),
              child: ShioriLoading.inline(),
            )
          else
            ShioriButton(
              label: l10n.login,
              onPressed: _canLogin ? _doLogin : null,
            ),
        ],
      ),
    );
  }
}
