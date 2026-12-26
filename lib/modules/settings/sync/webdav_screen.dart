import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/sync_preference.dart';
import 'package:mangayomi/modules/settings/sync/storage_connect.dart';
import 'package:mangayomi/modules/widgets/whole_text.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/services/sync/storage/storage_providers.dart';
import 'package:mangayomi/services/sync/storage/storage_sign_in.dart';
import 'package:mangayomi/services/sync/storage/storage_sync.dart';
import 'package:mangayomi/services/sync/storage/webdav_storage.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// Tries [signIn] and, when files can be kept there, syncs through it from
/// now on. Throws what is wrong with it otherwise.
Future<void> connectWebDav(
  WidgetRef ref,
  WebDavSignIn signIn, {
  Future<void> Function()? onWorks,
  WebDavStorage Function(WebDavSignIn) open = webDavStorage,
}) async {
  final storage = open(signIn);
  await storage.prepare(StorageSync.folder);
  await onWorks?.call();
  final address = '${storage.address}';
  await WebDavSignIn(
    address: address,
    user: signIn.user,
    password: signIn.password,
    basic: storage.basic,
  ).save();
  await useStorage(ref, SyncPreference.webDav, address);
}

/// Where a WebDAV server keeps files, and the sign-in to it.
class WebDavScreen extends ConsumerStatefulWidget {
  const WebDavScreen({super.key, this.connect = connectWebDav});

  final Future<void> Function(
    WidgetRef ref,
    WebDavSignIn signIn, {
    Future<void> Function()? onWorks,
  })
  connect;

  @override
  ConsumerState<WebDavScreen> createState() => _WebDavScreenState();
}

class _WebDavScreenState extends ConsumerState<WebDavScreen> {
  final _address = TextEditingController();
  final _user = TextEditingController();
  final _password = TextEditingController();
  var _hidden = true;
  var _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fill();
  }

  Future<void> _fill() async {
    try {
      final kept = await WebDavSignIn.load();
      // Not over what was typed while the keychain answered.
      if (kept == null || !mounted || _address.text.isNotEmpty) return;
      _address.text = kept.address;
      _user.text = kept.user;
      _password.text = kept.password;
    } catch (error, stack) {
      recordError(error, stack: stack, source: 'sync');
    }
  }

  @override
  void dispose() {
    _address.dispose();
    _user.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _connect() async {
    final l10n = context.l10n;
    final address = WebDavStorage.parseAddress(_address.text);
    if (address == null) {
      setState(() => _error = l10n.webdav_address_invalid);
      return;
    }
    await connectStorage(
      context,
      ref,
      connect: (onWorks) => widget.connect(
        ref,
        WebDavSignIn(
          address: '$address',
          user: _user.text.trim(),
          password: _password.text,
        ),
        onWorks: onWorks,
      ),
      onBusy: (busy) => setState(() => _busy = busy),
      onError: (error) => setState(() => _error = error),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final t = context.shiori;
    final ready = !_busy;
    return Scaffold(
      appBar: AppBar(title: const WholeText('WebDAV')),
      body: SingleChildScrollView(
        padding: pageInsets(context),
        child: Padding(
          padding: const EdgeInsets.all(ShioriSpace.s16),
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: ShioriSpace.s16,
              children: [
                TextField(
                  controller: _address,
                  enabled: ready,
                  keyboardType: TextInputType.url,
                  autocorrect: false,
                  textInputAction: TextInputAction.next,
                  textDirection: TextDirection.ltr,
                  decoration: pasteDecoration(
                    InputDecoration(
                      labelText: l10n.webdav_address,
                      hintText: 'https://cloud.example.org/dav',
                    ),
                    _address,
                    enabled: ready,
                  ),
                ),
                TextField(
                  controller: _user,
                  enabled: ready,
                  autocorrect: false,
                  autofillHints: const [AutofillHints.username],
                  textInputAction: TextInputAction.next,
                  textDirection: TextDirection.ltr,
                  decoration: InputDecoration(labelText: l10n.name),
                ),
                TextField(
                  controller: _password,
                  enabled: ready,
                  obscureText: _hidden,
                  autofillHints: const [AutofillHints.password],
                  textDirection: TextDirection.ltr,
                  onSubmitted: (_) => _connect(),
                  decoration: InputDecoration(
                    labelText: l10n.password,
                    suffixIcon: IconButton(
                      tooltip: _hidden
                          ? l10n.show_password
                          : l10n.hide_password,
                      icon: Icon(
                        _hidden
                            ? Symbols.visibility_rounded
                            : Symbols.visibility_off_rounded,
                      ),
                      onPressed: () => setState(() => _hidden = !_hidden),
                    ),
                  ),
                ),
                if (_error case final error?)
                  Text(
                    error,
                    style: t.text.body.copyWith(
                      color: t.color.error.foreground,
                    ),
                  ),
                ValueListenableBuilder(
                  valueListenable: _address,
                  builder: (context, address, _) => ShioriButton(
                    label: l10n.webdav_connect,
                    expand: true,
                    onPressed: ready && address.text.trim().isNotEmpty
                        ? _connect
                        : null,
                  ),
                ),
                if (_busy) const ShioriProgressBar(value: null),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
