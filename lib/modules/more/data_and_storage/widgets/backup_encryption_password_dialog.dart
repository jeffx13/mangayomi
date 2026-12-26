import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/services/backup_password_storage.dart';

/// True only once a password was stored; only then turn encryption on.
Future<bool?> showBackupEncryptionPasswordDialog(BuildContext context) {
  return showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (context) => const _BackupEncryptionPasswordDialog(),
  );
}

/// Shows or hides what a password field holds.
Widget _eye(AppLocalizations l10n, bool obscure, VoidCallback onPressed) =>
    IconButton(
      tooltip: obscure ? l10n.show_password : l10n.hide_password,
      icon: Icon(
        obscure ? Symbols.visibility_rounded : Symbols.visibility_off_rounded,
      ),
      onPressed: onPressed,
    );

/// With [offerStored] the stored one can be taken, returned as a null password.
/// Null when cancelled.
Future<({String? password})?> showBackupLockDialog(
  BuildContext context, {
  required bool offerStored,
}) {
  return showDialog<({String? password})>(
    context: context,
    builder: (context) => _BackupLockDialog(offerStored: offerStored),
  );
}

class _BackupLockDialog extends StatefulWidget {
  final bool offerStored;
  const _BackupLockDialog({required this.offerStored});

  @override
  State<_BackupLockDialog> createState() => _BackupLockDialogState();
}

class _BackupLockDialogState extends State<_BackupLockDialog> {
  final _password = TextEditingController();
  final _again = TextEditingController();
  late bool _stored = widget.offerStored;
  bool _obscure = true;

  @override
  void dispose() {
    _password.dispose();
    _again.dispose();
    super.dispose();
  }

  bool get _ready =>
      _stored || (_password.text.isNotEmpty && _password.text == _again.text);

  void _submit() {
    if (!_ready) return;
    Navigator.pop(context, (password: _stored ? null : _password.text));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = l10nLocalizations(context)!;
    return ShioriDialog(
      title: l10n.backup_lock_title,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.backup_lock_info),
          if (widget.offerStored)
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.backup_use_saved_password),
              value: _stored,
              onChanged: (value) => setState(() => _stored = value),
            ),
          if (!_stored) ...[
            const SizedBox(height: ShioriSpace.s8),
            TextField(
              controller: _password,
              obscureText: _obscure,
              autofocus: true,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: l10n.password,
                suffixIcon: _eye(
                  l10n,
                  _obscure,
                  () => setState(() => _obscure = !_obscure),
                ),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: ShioriSpace.s8),
            TextField(
              controller: _again,
              obscureText: _obscure,
              decoration: InputDecoration(
                labelText: l10n.confirm_password,
                errorText:
                    _again.text.isNotEmpty && _again.text != _password.text
                    ? l10n.passwords_do_not_match
                    : null,
              ),
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => _submit(),
            ),
          ],
        ],
      ),
      actions: [
        ShioriButton.quiet(
          label: l10n.cancel,
          onPressed: () => Navigator.pop(context),
        ),
        ShioriButton(label: l10n.create, onPressed: _ready ? _submit : null),
      ],
    );
  }
}

/// No secure storage (Linux without a keyring): true to store it unencrypted.
Future<bool?> showSecureStorageFallbackPrompt(BuildContext context) {
  final l10n = l10nLocalizations(context)!;
  return showDialog<bool>(
    context: context,
    builder: (context) => ShioriDialog(
      title: l10n.no_secure_storage,
      content: Text(l10n.no_keyring_warning),
      actions: [
        ShioriButton.quiet(
          label: l10n.cancel,
          onPressed: () => Navigator.pop(context, false),
        ),
        ShioriButton(
          label: l10n.backup_store_unencrypted,
          destructive: true,
          onPressed: () => Navigator.pop(context, true),
        ),
      ],
    ),
  );
}

/// False if it was stored nowhere because the user declined the fallback.
Future<bool> persistResolvedPassword(
  String password,
  BuildContext context,
) async {
  try {
    await BackupPasswordStorage.save(password);
    return true;
  } on SecureStorageUnavailableException {
    if (!context.mounted) return false;
    final useFallback = await showSecureStorageFallbackPrompt(context);
    if (useFallback == true) {
      await BackupPasswordStorage.savePlaintextFallback(password);
      return true;
    }
    return false;
  }
}

/// [wasIncorrect] shows a hint, [holdsSecrets] is a file locked over keys. Null
/// if cancelled.
Future<String?> showBackupDecryptPasswordDialog(
  BuildContext context, {
  bool wasIncorrect = false,
  bool holdsSecrets = false,
}) {
  return showDialog<String>(
    context: context,
    barrierDismissible: false,
    builder: (context) => _BackupDecryptPasswordDialog(
      wasIncorrect: wasIncorrect,
      holdsSecrets: holdsSecrets,
    ),
  );
}

class _BackupDecryptPasswordDialog extends StatefulWidget {
  final bool wasIncorrect;
  final bool holdsSecrets;
  const _BackupDecryptPasswordDialog({
    required this.wasIncorrect,
    required this.holdsSecrets,
  });

  @override
  State<_BackupDecryptPasswordDialog> createState() =>
      _BackupDecryptPasswordDialogState();
}

class _BackupDecryptPasswordDialogState
    extends State<_BackupDecryptPasswordDialog> {
  final _controller = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = l10nLocalizations(context)!;
    return ShioriDialog(
      title: l10n.enter_backup_password,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.holdsSecrets)
            Padding(
              padding: const EdgeInsets.only(bottom: ShioriSpace.s8),
              child: Text(l10n.backup_locked_keys_info),
            ),
          if (widget.wasIncorrect)
            Padding(
              padding: const EdgeInsets.only(bottom: ShioriSpace.s8),
              child: Text(
                l10n.incorrect_password_try_again,
                style: TextStyle(color: context.shiori.color.error.foreground),
              ),
            ),
          TextField(
            controller: _controller,
            obscureText: _obscure,
            autofocus: true,
            decoration: InputDecoration(
              labelText: l10n.password,
              suffixIcon: _eye(
                l10n,
                _obscure,
                () => setState(() => _obscure = !_obscure),
              ),
            ),
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) {
              if (_controller.text.isNotEmpty) {
                Navigator.pop(context, _controller.text);
              }
            },
          ),
        ],
      ),
      actions: [
        ShioriButton.quiet(
          label: l10n.cancel,
          onPressed: () => Navigator.pop(context, null),
        ),
        ShioriButton(
          label: l10n.unlock,
          onPressed: _controller.text.isEmpty
              ? null
              : () => Navigator.pop(context, _controller.text),
        ),
      ],
    );
  }
}

class _BackupEncryptionPasswordDialog extends StatefulWidget {
  const _BackupEncryptionPasswordDialog();

  @override
  State<_BackupEncryptionPasswordDialog> createState() =>
      _BackupEncryptionPasswordDialogState();
}

class _BackupEncryptionPasswordDialogState
    extends State<_BackupEncryptionPasswordDialog> {
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _obscure = true;
  bool _saving = false;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  bool get _canSubmit {
    if (_passwordController.text.isEmpty) return false;
    if (!_obscure) return true; // single visible field, nothing to match
    return _passwordController.text == _confirmController.text;
  }

  Future<void> _submit() async {
    setState(() => _saving = true);
    final password = _passwordController.text;
    final persisted = await persistResolvedPassword(password, context);
    if (!mounted) return;
    if (persisted) {
      Navigator.pop(context, true);
    } else {
      // No encryption without anywhere to keep the password.
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = l10nLocalizations(context)!;
    return ShioriDialog(
      title: l10n.set_backup_password,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _passwordController,
            obscureText: _obscure,
            autofocus: true,
            decoration: InputDecoration(
              labelText: l10n.password,
              suffixIcon: _eye(
                l10n,
                _obscure,
                () => setState(() => _obscure = !_obscure),
              ),
            ),
            onChanged: (_) => setState(() {}),
          ),
          if (_obscure) ...[
            const SizedBox(height: ShioriSpace.s8),
            TextField(
              controller: _confirmController,
              obscureText: true,
              decoration: InputDecoration(
                labelText: l10n.confirm_password,
                errorText:
                    _confirmController.text.isNotEmpty &&
                        _confirmController.text != _passwordController.text
                    ? l10n.passwords_do_not_match
                    : null,
              ),
              onChanged: (_) => setState(() {}),
            ),
          ],
        ],
      ),
      actions: [
        ShioriButton.quiet(
          label: l10n.cancel,
          onPressed: _saving ? null : () => Navigator.pop(context, false),
        ),
        if (_saving)
          const Padding(
            padding: EdgeInsets.all(ShioriSpace.s8),
            child: ShioriLoading.inline(),
          )
        else
          ShioriButton(
            label: l10n.save,
            onPressed: _canSubmit ? _submit : null,
          ),
      ],
    );
  }
}
