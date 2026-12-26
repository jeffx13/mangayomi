import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/sync_preference.dart';
import 'package:mangayomi/modules/settings/sync/storage_connect.dart';
import 'package:mangayomi/modules/widgets/whole_text.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/services/external_browser.dart';
import 'package:mangayomi/services/sync/storage/drive_sign_in.dart';
import 'package:mangayomi/services/sync/storage/drive_storage.dart';
import 'package:mangayomi/services/sync/storage/storage_providers.dart';
import 'package:mangayomi/services/sync/storage/storage_sync.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// Signs in to Google and, when its Drive can be listed, syncs through it from
/// now on.
Future<void> connectDrive(
  WidgetRef ref,
  GoogleClient client, {
  required String donePage,
  required Future<void> cancel,
  Future<void> Function()? onWorks,
}) async {
  final http = storageHttpClient();
  final tokens = await signInToGoogle(
    client,
    httpClient: http,
    // The sheet, on iOS alone: it takes no port.
    bySheet: (url, scheme) =>
        ExternalBrowser.openOAuth('$url', port: 0, callbackUrlScheme: scheme),
    open: (url) => ExternalBrowser.open('$url'),
    donePage: donePage,
    cancel: cancel,
  );
  final drive = DriveStorage(tokens, http);
  final account = await drive.account();
  await drive.list(StorageSync.folder);
  await onWorks?.call();
  await DriveSignIn(tokens.refreshToken).save();
  await useStorage(
    ref,
    SyncPreference.googleDrive,
    'https://drive.google.com/$account',
  );
}

class DriveScreen extends ConsumerStatefulWidget {
  const DriveScreen({super.key});

  @override
  ConsumerState<DriveScreen> createState() => _DriveScreenState();
}

class _DriveScreenState extends ConsumerState<DriveScreen> {
  var _busy = false;
  String? _error;

  /// Ends a wait on the browser.
  var _callOff = Completer<void>();

  @override
  void dispose() {
    if (!_callOff.isCompleted) _callOff.complete();
    super.dispose();
  }

  Future<void> _signIn() async {
    final client = ref.read(googleClientProvider);
    if (client == null) return;
    final donePage = context.l10n.drive_done_page;
    _callOff = Completer<void>();
    await connectStorage(
      context,
      ref,
      connect: (onWorks) => connectDrive(
        ref,
        client,
        donePage: donePage,
        cancel: _callOff.future,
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
    final sheet = ref.watch(googleClientProvider)?.byScheme ?? false;
    return Scaffold(
      appBar: AppBar(title: const WholeText('Google Drive')),
      body: SingleChildScrollView(
        padding: pageInsets(context),
        child: Padding(
          padding: const EdgeInsets.all(ShioriSpace.s16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: ShioriSpace.s16,
            children: [
              if (_error case final error?)
                Text(
                  error,
                  style: t.text.body.copyWith(color: t.color.error.foreground),
                ),
              ShioriButton(
                label: l10n.drive_summary,
                expand: true,
                autofocus: isTv,
                onPressed: _busy ? null : _signIn,
              ),
              if (_busy) ...[
                const ShioriProgressBar(value: null),
                if (!sheet) ...[
                  Text(l10n.drive_waiting, style: t.caption),
                  ShioriButton.quiet(
                    label: l10n.cancel,
                    onPressed: () {
                      if (!_callOff.isCompleted) _callOff.complete();
                    },
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}
