import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/modules/browse/sources/widgets/source_list_tile.dart';
import 'package:mangayomi/modules/widgets/entry_badge_chip.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/repositories/source_repository.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/modules/widgets/tv_row_button.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/router/router.dart';
import 'package:mangayomi/modules/browse/extension/widgets/update_extension.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/services/extension_update.dart';
import 'package:mangayomi/services/get_source_baseurl.dart';
import 'package:mangayomi/utils/language.dart';
import 'package:mangayomi/utils/platform_utils.dart';

class ExtensionListTileWidget extends ConsumerStatefulWidget {
  final Source source;
  const ExtensionListTileWidget({super.key, required this.source});

  @override
  ConsumerState<ExtensionListTileWidget> createState() =>
      _ExtensionListTileWidgetState();
}

class _ExtensionListTileWidgetState
    extends ConsumerState<ExtensionListTileWidget> {
  bool _isLoading = false;

  bool get _updateAvailable => hasUpdate(widget.source);

  bool get _sourceNotEmpty =>
      widget.source.sourceCode != null && widget.source.sourceCode!.isNotEmpty;

  Future<void> _handleSourceFetch() async {
    if (!await confirmExtensionUpdate(context, widget.source)) return;
    if (!mounted) return;
    setState(() => _isLoading = true);
    final source = widget.source;
    final l10n = context.l10n;
    final installing = !_sourceNotEmpty;
    await fetchExtension(ref, source);
    // The row moves to the installed ones, and may be gone by now.
    if (installing) _offerToOpen(source, l10n);
    if (mounted) setState(() => _isLoading = false);
  }

  void _offerToOpen(Source listing, AppLocalizations l10n) {
    final installed = sourceRepository.getById(listing.id!);
    if (installed == null || !(installed.isAdded ?? false)) return;
    botToast(
      l10n.extension_installed(installed.name ?? ''),
      actions: [
        ShioriToastAction(l10n.open, () {
          final context = navigatorKey.currentContext;
          if (context == null || !context.mounted) return;
          openSource(context, installed, installed.itemType, latest: false);
        }),
      ],
    );
  }

  /// The row's primary tap: open the extension when it is installed, otherwise
  /// install it.
  void _onMainTap(BuildContext context) {
    if (_isLoading) return;
    if (_sourceNotEmpty) {
      context.push('/extension_detail', extra: widget.source);
    } else {
      _handleSourceFetch();
    }
  }

  /// The action button: settings when installed and up to date, otherwise
  /// install or update.
  void _onActionTap(BuildContext context) {
    if (_isLoading) return;
    if (!_updateAvailable && _sourceNotEmpty) {
      context.push('/extension_detail', extra: widget.source);
    } else {
      _handleSourceFetch();
    }
  }

  IconData get _actionIcon => !_sourceNotEmpty
      ? Symbols.download_rounded
      : _updateAvailable
      ? Symbols.system_update_alt_rounded
      : Symbols.settings_rounded;

  Widget _icon() => SourceIcon(iconUrl: widget.source.iconUrl);

  /// Language, version and the NSFW / repo / obsolete badges.
  Widget _meta(BuildContext context) {
    final tokens = context.shiori;
    final repo = widget.source.repo?.name;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        spacing: ShioriSpace.s4,
        children: [
          Text(
            [
              languageName(context, widget.source.lang!.toLowerCase()),
              widget.source.version!,
              ?repo,
            ].join(' · '),
            style: tokens.caption,
          ),
          if (widget.source.isNsfw ?? false)
            EntryBadgeChip(label: 'NSFW', tone: tokens.color.error),
          if (_updateAvailable && isForeignUpdate(widget.source))
            EntryBadgeChip(
              label: context.l10n.update_from_repo(
                repoLabel(widget.source.updateRepo, widget.source.repo),
              ),
              tone: tokens.color.newChapter,
            ),
          if (widget.source.isObsolete ?? false)
            EntryBadgeChip(
              label: shioriUpperCase(context, context.l10n.obsolete),
              tone: tokens.color.offline,
            ),
        ],
      ),
    );
  }

  Widget _buildTrailingButton(BuildContext context, String label) {
    return _isLoading
        ? const Padding(
            padding: EdgeInsets.all(ShioriSpace.s12),
            child: ShioriLoading.inline(),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: label,
                onPressed: () => _onActionTap(context),
                icon: Icon(_actionIcon),
              ),
              if (_sourceNotEmpty)
                IconButton(
                  tooltip: context.l10n.uninstall,
                  onPressed: () => confirmUninstall(context, widget.source),
                  icon: const Icon(Symbols.delete_rounded),
                ),
            ],
          );
  }

  /// Extension, settings or update, uninstall; before installing, the first two.
  Widget _buildTvRow(BuildContext context, String label) {
    return TvListRow(
      children: [
        Expanded(
          child: TvRowButton(
            onTap: () => _onMainTap(context),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: ShioriSpace.s12,
                vertical: ShioriSpace.s8,
              ),
              child: Row(
                children: [
                  _icon(),
                  const SizedBox(width: ShioriSpace.s12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          widget.source.name!,
                          style: context.shiori.text.body,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        _meta(context),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: ShioriSpace.s8),
        if (_isLoading)
          const Padding(
            padding: EdgeInsets.all(ShioriSpace.s12),
            child: ShioriLoading.inline(),
          )
        else ...[
          TvRowButton(
            onTap: () => _onActionTap(context),
            child: Padding(
              padding: const EdgeInsets.all(ShioriSpace.s12),
              child: Icon(_actionIcon, size: 24),
            ),
          ),
          if (_sourceNotEmpty) ...[
            const SizedBox(width: ShioriSpace.s8),
            TvRowButton(
              onTap: () => confirmUninstall(context, widget.source),
              child: const Padding(
                padding: EdgeInsets.all(ShioriSpace.s12),
                child: Icon(Symbols.delete_rounded, size: 24),
              ),
            ),
          ],
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = l10nLocalizations(context)!;
    final buttonLabel = !_sourceNotEmpty
        ? l10n.install
        : _updateAvailable
        ? l10n.update
        : l10n.settings;

    if (isTv) return _buildTvRow(context, buttonLabel);

    return ListTile(
      onTap: _isLoading ? null : () => _onMainTap(context),
      // As a source's row, so that the buttons of both stand in one line.
      contentPadding: const EdgeInsetsDirectional.only(
        start: ShioriSpace.s16,
        end: ShioriSpace.s4,
      ),
      leading: _icon(),
      title: Text(widget.source.name!),
      subtitle: _meta(context),
      trailing: _buildTrailingButton(context, buttonLabel),
    );
  }
}

/// Asks, then uninstalls [source]. Returns whether it did.
Future<bool> confirmUninstall(BuildContext context, Source source) async {
  final l10n = context.l10n;
  final confirmed = await showShioriConfirm(
    context,
    title: source.name!,
    message:
        '${l10n.uninstall_extension(source.name!)}\n\n'
        '${l10n.uninstall_extension_detail}',
    confirmLabel: l10n.uninstall,
    destructive: true,
  );
  if (confirmed && context.mounted) {
    final addresses = {
      source.baseUrl,
      ProviderScope.containerOf(
        context,
        listen: false,
      ).read(sourceBaseUrlProvider(source: source)),
    };
    final others = [
      for (final other in sourceRepository.getAdded())
        if (other.id != source.id) other.baseUrl,
    ];
    unawaited(sourceRepository.uninstall(source));
    unawaited(() async {
      for (final address in addresses) {
        await MClient.signOutUnlessShared(address, others);
      }
    }());
  }
  return confirmed;
}
