import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/modules/browse/sourceless/missing_sources.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/modules/more/data_and_storage/widgets/missing_sources.dart';
import 'package:mangayomi/models/sync_preference.dart';
import 'package:mangayomi/modules/settings/sync/device_sync/pairing_scanner_screen.dart';
import 'package:mangayomi/modules/settings/sync/sync_state.dart';
import 'package:mangayomi/modules/more/widgets/dialog_actions.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/providers/sync_providers.dart';
import 'package:mangayomi/services/sync_host/peer_pairing.dart';
import 'package:mangayomi/services/sync_host/sync_host_controller.dart';
import 'package:mangayomi/services/sync_server.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/riverpod.dart';
import 'package:mangayomi_sync/mangayomi_sync.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// Whether this device has a camera to scan an invite with (a TV has none).
bool get canScanInvites => !kIsWeb && !isTv && (isMobile || isMacOS);

/// What this device syncs with now, for the user: the server, a host or a
/// storage.
String syncTargetLabel(BuildContext context, SyncPreference prefs) {
  final server = prefs.server ?? '';
  if (prefs.storage != null) return storageLabel(prefs);
  if (server == SyncPreference.thisDeviceHost) {
    return context.l10n.device_sync_with_this_device;
  }
  if (prefs.hostFingerprint != null) {
    return context.l10n.device_sync_with_host(
      Uri.tryParse(server)?.authority ?? server,
    );
  }
  return server;
}

/// Asks before this device stops syncing with what it syncs with now.
/// True when it syncs with nothing, or the user agreed.
Future<bool> confirmSyncTargetChange(
  BuildContext context,
  SyncPreference prefs,
) async {
  if (!prefs.isConnected) return true;
  final l10n = context.l10n;
  return showShioriConfirm(
    context,
    title: l10n.device_sync_switch_title,
    message: l10n.device_sync_switch_message(syncTargetLabel(context, prefs)),
    confirmLabel: l10n.stop_syncing,
    destructive: true,
  );
}

/// An invite that came as a link during the first run, for the welcome screens
/// to pair with.
final linkedInviteProvider = StateProvider<PairingInvite?>(() => null);

Future<bool> scanInvite(BuildContext context, WidgetRef ref) async {
  final invite = await Navigator.of(context).push<PairingInvite>(
    MaterialPageRoute(
      builder: (_) => const PairingScannerScreen(paste: _askForInvite),
    ),
  );
  if (invite == null || !context.mounted) return false;
  return joinHost(context, ref, invite);
}

Future<PairingInvite?> _askForInvite(BuildContext context) =>
    showDialog<PairingInvite>(
      context: context,
      builder: (_) => const _PasteInviteDialog(),
    );

Future<bool> pasteInvite(BuildContext context, WidgetRef ref) async {
  final invite = await _askForInvite(context);
  if (invite == null || !context.mounted) return false;
  return joinHost(context, ref, invite);
}

/// Owns its text controller, so the controller outlives the dialog's
/// closing animation, which still reads it.
class _PasteInviteDialog extends StatefulWidget {
  const _PasteInviteDialog();

  @override
  State<_PasteInviteDialog> createState() => _PasteInviteDialogState();
}

class _PasteInviteDialogState extends State<_PasteInviteDialog> {
  final _link = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _link.dispose();
    super.dispose();
  }

  void _submit() {
    final invite = PairingInvite.parse(_link.text);
    if (invite == null) {
      setState(() => _error = context.l10n.device_sync_link_invalid);
    } else {
      Navigator.pop(context, invite);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ShioriDialog(
      title: l10n.device_sync_paste,
      content: TextField(
        controller: _link,
        autofocus: true,
        keyboardType: TextInputType.url,
        onSubmitted: (text) {
          if (text.trim().isNotEmpty) _submit();
        },
        decoration: pasteDecoration(
          InputDecoration(
            labelText: l10n.device_sync_link,
            errorText: _error,
            errorMaxLines: 2,
          ),
          _link,
        ),
      ),
      actions: [
        ShioriButton.quiet(
          label: l10n.cancel,
          onPressed: () => Navigator.pop(context),
        ),
        ValueListenableBuilder(
          valueListenable: _link,
          builder: (context, link, _) => ShioriButton(
            label: l10n.device_sync_pair,
            onPressed: link.text.trim().isEmpty ? null : _submit,
          ),
        ),
      ],
    );
  }
}

/// Asks what has to be asked before this device joins the host of [invite],
/// which [fromOutside] the app must never do unasked.
Future<bool> _agreesToJoin(
  BuildContext context,
  WidgetRef ref,
  PairingInvite invite, {
  required bool fromOutside,
}) async {
  final l10n = context.l10n;
  // First, and naming the host: the questions below don't say who asks.
  if (fromOutside) {
    final agreed = await showShioriConfirm(
      context,
      title: l10n.device_sync_link_title,
      message: l10n.device_sync_link_message(
        Uri.parse(invite.addresses.first).authority,
      ),
      confirmLabel: l10n.device_sync_pair,
    );
    if (!agreed || !context.mounted) return false;
  }
  final prefs = ref.read(synchingProvider(syncId: 1));
  if (prefs.hostEnabled) {
    final stop = await showShioriConfirm(
      context,
      title: l10n.device_sync_stop_host_title,
      message: l10n.device_sync_stop_host_message,
      confirmLabel: l10n.stop_hosting,
      destructive: true,
    );
    // Hosting goes on until the pairing has worked.
    return stop;
  }
  if (prefs.isConnected && prefs.hostFingerprint != invite.fingerprint) {
    return confirmSyncTargetChange(context, prefs);
  }
  return true;
}

/// The first sync with a host or storage just joined, then says what sources
/// the titles it brought still lack. True once it went through.
Future<bool> firstSync(
  BuildContext context,
  WidgetRef ref,
  AppLocalizations l10n,
) async {
  final wasEmpty = mangaRepository.countFavorites() == 0;
  final synced = await ref
      .read(syncServerProvider(syncId: 1).notifier)
      .startSync(l10n, false);
  if (!synced || !context.mounted) return synced;
  // The sync may have brought another language.
  final now = context.l10n;
  final came = wasEmpty
      ? titlesInWords(now, mangaRepository.getFavorites())
      : null;
  final shown = await offerMissingSources(
    context,
    came: came == null
        ? null
        : CameBack(title: now.missing_sources_title, summary: came),
  );
  // None a repository offers: they are still named.
  if (!shown) {
    if (missingSourcesNote(now) case final missing?) {
      botToast(missing, second: 8);
    }
  }
  return true;
}

/// Pairs with the host [invite] names, then syncs with it from the start, and
/// says what that brought. True once that sync went through.
Future<bool> joinHost(
  BuildContext context,
  WidgetRef ref,
  PairingInvite invite, {
  bool fromOutside = false,
}) async {
  final l10n = context.l10n;
  if (!await _agreesToJoin(context, ref, invite, fromOutside: fromOutside) ||
      !context.mounted) {
    return false;
  }

  final cancelled = Completer<void>();
  final hideBusy = showBusyDialog(
    context,
    l10n.device_sync_pairing,
    onCancel: cancelled.complete,
  );
  final PeerPairing? result;
  try {
    final pairing = pairWithHost(invite)..ignore();
    result = await Future.any([pairing, cancelled.future.then((_) => null)]);
  } catch (error, stack) {
    // No identity to be had (no secure storage, say).
    toastError(error, stack: stack, source: 'sync_pairing');
    return false;
  } finally {
    hideBusy();
  }
  if (result == null || !context.mounted) return false;

  switch (result.outcome) {
    case PeerPairingOutcome.paired:
      if (ref.read(synchingProvider(syncId: 1)).hostEnabled) {
        await ref.read(syncHostControllerProvider.notifier).stop();
        await ref
            .read(synchingProvider(syncId: 1).notifier)
            .setHostEnabled(false);
      }
      final synching = ref.read(synchingProvider(syncId: 1).notifier);
      await synching.useHost(
        result.server!,
        invite.fingerprint,
        addresses: invite.addresses,
        name: result.name,
      );
      await synching.setSyncOn(true);
      botToast(l10n.device_sync_paired, second: 3);
      // ignore: use_build_context_synchronously
      return firstSync(context, ref, l10n);
    case PeerPairingOutcome.wrongCode:
      botToast(l10n.device_sync_wrong_code, second: 5);
    case PeerPairingOutcome.refused:
      botToast(l10n.device_sync_refused, second: 5);
    case PeerPairingOutcome.closed:
      botToast(l10n.device_sync_closed, second: 5);
    case PeerPairingOutcome.unreachable:
      botToast(l10n.device_sync_unreachable, second: 5);
  }
  return false;
}
