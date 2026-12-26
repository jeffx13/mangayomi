import 'package:mangayomi/services/source_failure.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/repositories/settings_repository.dart';

import 'dart:async';
import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:mangayomi/modules/more/about/providers/check_for_update.dart';
import 'package:mangayomi/modules/more/about/apk_download.dart';
import 'package:mangayomi/modules/more/about/release_notes_view.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:mangayomi/modules/more/about/apk_installer.dart';
import 'package:mangayomi/services/external_browser.dart';
import 'package:mangayomi/utils/device_description.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/extensions/others.dart';

/// Offers [update]. A tap beside the dialog does not close it: that would
/// stop a download running in it.
Future<void> showUpdateDialog(BuildContext context, UpdateInfo update) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => DownloadFileScreen(updateAvailable: update),
  );
}

class DownloadFileScreen extends ConsumerStatefulWidget {
  final UpdateInfo updateAvailable;

  /// The version running, and the ABIs of an Android device, read from the
  /// platform unless given.
  @visibleForTesting
  final String? currentVersion;
  @visibleForTesting
  final List<String>? androidAbis;

  const DownloadFileScreen({
    required this.updateAvailable,
    this.currentVersion,
    this.androidAbis,
    super.key,
  });

  @override
  ConsumerState<DownloadFileScreen> createState() => _DownloadFileScreenState();
}

class _DownloadFileScreenState extends ConsumerState<DownloadFileScreen> {
  int _total = 0;
  int _received = 0;
  bool _isDownloading = false;
  bool _isInstalling = false;
  String? _errorMessage;
  String _currentVersion = '';
  UpdateAsset? _apk;

  ApkDownload? _download;

  /// Installed from here; otherwise the release page opens in the browser.
  bool get _installsHere =>
      (isAndroid || widget.androidAbis != null) && _apk != null;

  @override
  void initState() {
    super.initState();
    _currentVersion = widget.currentVersion ?? '';
    if (widget.currentVersion == null) _loadCurrentVersion();
    _apk = pickApk(
      widget.updateAvailable.assets,
      widget.androidAbis ?? const [],
    );
    if (isAndroid && widget.androidAbis == null) _loadApk();
  }

  Future<void> _loadCurrentVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      if (mounted) {
        setState(() {
          _currentVersion = appVersion(info);
        });
      }
    } catch (error, stackTrace) {
      recordError(error, stack: stackTrace, source: 'update_dialog');
    }
  }

  /// The APK depends on the device, and so does the size on the button.
  Future<void> _loadApk() async {
    try {
      final apk = await _apkForDevice();
      if (mounted) setState(() => _apk = apk);
    } catch (error, stackTrace) {
      recordError(error, stack: stackTrace, source: 'update_dialog');
    }
  }

  Future<UpdateAsset?> _apkForDevice() async {
    final abis =
        widget.androidAbis ??
        (await DeviceInfoPlugin().androidInfo).supportedAbis;
    return pickApk(widget.updateAvailable.assets, abis);
  }

  @override
  void dispose() {
    _download?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = l10nLocalizations(context)!;
    final update = widget.updateAvailable;
    final notes = ReleaseNotesView(update.notes);
    Widget content(Widget notes) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: ShioriSpace.s12,
      children: [
        _versions(context, update),
        notes,
        if (_isDownloading)
          _progress(context)
        else if (_errorMessage != null)
          _error(context)
        else
          _whatHappensNext(context),
      ],
    );
    // A phone on its side leaves the notes no room: all of it scrolls.
    final short = MediaQuery.sizeOf(context).height < 480;
    return ShioriDialog(
      title: l10n.new_update_available,
      // As wide as a comfortable line of notes, narrower on a phone.
      content: SizedBox(
        width: 440,
        child: short
            ? SingleChildScrollView(child: content(notes))
            : content(Flexible(child: notes)),
      ),
      actions: [
        ShioriButton.quiet(
          label: _isDownloading ? l10n.cancel : l10n.later,
          onPressed: () {
            if (_isDownloading) {
              _download?.cancel();
            } else {
              // Launch asks again in a few days; About's check at once.
              settingsRepository.update(
                (s) => s
                  ..skippedAppVersion = widget.updateAvailable.version
                  ..skippedAppVersionAt = DateTime.now().millisecondsSinceEpoch,
              );
            }
            Navigator.pop(context);
          },
        ),
        if (!_isDownloading)
          ShioriButton(
            icon: _errorMessage != null
                ? Symbols.refresh_rounded
                : _installsHere
                ? Symbols.download_rounded
                : Symbols.open_in_browser_rounded,
            label: _actionLabel(context),
            onPressed: _handleDownloadOrOpen,
          ),
      ],
    );
  }

  String _actionLabel(BuildContext context) {
    final l10n = context.l10n;
    if (_errorMessage != null) return l10n.retry;
    return _installsHere ? l10n.download : l10n.open_in_browser;
  }

  Widget _versions(BuildContext context, UpdateInfo update) {
    final tokens = context.shiori;
    final l10n = context.l10n;
    final published = update.publishedAt;
    final size = _installsHere ? (_apk?.size ?? 0) : 0;
    final details = [
      if (published != null)
        l10n.update_published(
          DateFormat.yMMMd(currentLocale(context).toLanguageTag())
              .format(published),
        ),
      if (size > 0) size.formattedFileSize(),
    ].join(' · ');
    final arrow = Directionality.of(context) == TextDirection.rtl
        ? Symbols.arrow_back_rounded
        : Symbols.arrow_forward_rounded;
    return Container(
      padding: const EdgeInsets.all(ShioriSpace.s12),
      decoration: BoxDecoration(
        color: tokens.color.ink2,
        borderRadius: BorderRadius.circular(ShioriShape.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: ShioriSpace.s8,
        children: [
          Row(
            spacing: ShioriSpace.s12,
            children: [
              if (_currentVersion.isNotEmpty) ...[
                Expanded(
                  child: _version(
                    context,
                    label: l10n.update_installed_version,
                    version: _currentVersion,
                    color: tokens.color.fgMuted,
                  ),
                ),
                Icon(arrow, size: 20, color: tokens.color.fgMuted),
              ],
              Expanded(
                child: _version(
                  context,
                  label: l10n.update_new_version,
                  version: update.version,
                  color: tokens.color.fg,
                ),
              ),
            ],
          ),
          if (details.isNotEmpty || update.isPreRelease)
            Row(
              spacing: ShioriSpace.s8,
              children: [
                if (details.isNotEmpty)
                  Expanded(child: Text(details, style: tokens.caption))
                else
                  const Spacer(),
                if (update.isPreRelease)
                  ShioriStatusChip(
                    kind: ShioriStatusKind.newChapter,
                    label: l10n.update_pre_release,
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _version(
    BuildContext context, {
    required String label,
    required String version,
    required Color color,
  }) {
    final tokens = context.shiori;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: ShioriSpace.s4,
      children: [
        Text(
          label,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: tokens.caption,
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            'v$version',
            maxLines: 1,
            style: tokens.text.section.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }

  Widget _whatHappensNext(BuildContext context) {
    final tokens = context.shiori;
    final l10n = context.l10n;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: ShioriSpace.s8,
      children: [
        Icon(Symbols.info_rounded, size: 16, color: tokens.color.fgMuted),
        Expanded(
          child: Text(
            _installsHere
                ? l10n.update_hint_install
                : isIOS
                ? l10n.update_hint_ios
                : l10n.update_hint_browser,
            style: tokens.caption,
          ),
        ),
      ],
    );
  }

  Widget _progress(BuildContext context) {
    final tokens = context.shiori;
    final l10n = context.l10n;
    final progress = _total > 0 ? (_received / _total).clamp(0.0, 1.0) : 0.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: ShioriSpace.s8,
      children: [
        DefaultTextStyle.merge(
          style: const TextStyle(fontFeatures: [FontFeature.tabularFigures()]),
          child: Row(
            spacing: ShioriSpace.s8,
            children: [
              Expanded(
                child: Text(
                  _isInstalling
                      ? l10n.update_installing
                      : l10n.update_downloading,
                  style: tokens.text.meta.copyWith(
                    color: tokens.color.fg,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (_total > 0 && !_isInstalling)
                Text(
                  '${(progress * 100).toStringAsFixed(0)}%  ·  ${_received.formattedFileSize()} / ${_total.formattedFileSize()}',
                  style: tokens.caption,
                ),
            ],
          ),
        ),
        ShioriProgressBar(
          value: _isInstalling ? null : (_total > 0 ? progress : null),
        ),
      ],
    );
  }

  Widget _error(BuildContext context) {
    final tokens = context.shiori;
    final tone = tokens.color.error.foreground;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: ShioriSpace.s8,
      children: [
        Icon(Symbols.error_rounded, fill: 1, color: tone, size: 20),
        Expanded(
          child: Text(
            _errorMessage ?? '',
            style: tokens.text.meta.copyWith(color: tone),
          ),
        ),
      ],
    );
  }

  void _fail(String message) {
    if (!mounted) return;
    setState(() {
      _isDownloading = false;
      _isInstalling = false;
      _errorMessage = message;
    });
  }

  Future<void> _handleDownloadOrOpen() async {
    final l10n = context.l10n;
    if (!_installsHere) {
      try {
        await _launchInBrowser(Uri.parse(widget.updateAvailable.pageUrl));
        if (mounted) {
          Navigator.pop(context);
        }
      } catch (e, stackTrace) {
        recordError(e, stack: stackTrace, source: 'update_dialog');
        _fail(l10n.update_browser_failed);
      }
      return;
    }

    setState(() {
      _isDownloading = true;
      _errorMessage = null;
    });
    try {
      // There is one: the button says Download only where an APK was found.
      final apk = (await _apkForDevice())!;
      await _downloadApk(apk.url);
    } catch (e, stackTrace) {
      recordError(e, stack: stackTrace, source: 'update_dialog');
      _fail(l10n.update_download_failed(failureInWords(e)));
    }
  }

  Future<void> _downloadApk(String url) async {
    final l10n = context.l10n;
    final file = await apkFile(url);

    if (await file.exists() && await keepsWholeApk(file, url)) {
      if (!mounted) return;
      setState(() {
        _isInstalling = true;
      });
      await _install(file);
      return;
    }
    // Cancel closes the dialog, maybe before there is a download to stop.
    if (!mounted) return;

    _received = 0;
    final download = _download = ApkDownload();
    try {
      await download.save(
        url,
        file,
        onProgress: (received, total) {
          if (!mounted) return;
          setState(() {
            _received = received;
            _total = total;
          });
        },
      );
    } catch (e, stackTrace) {
      // Stopped by Cancel or by leaving.
      if (download.isCancelled) return;
      recordError(e, stack: stackTrace, source: 'update_dialog');
      _fail(
        e is FileSystemException
            ? l10n.update_write_failed
            : l10n.update_network_error,
      );
      return;
    }
    // Cancelled as the last of it arrived.
    if (download.isCancelled) return;
    setState(() => _isInstalling = true);
    await _install(file);
  }

  Future<void> _install(File file) async {
    final l10n = context.l10n;
    try {
      var status = await Permission.requestInstallPackages.status;
      if (!status.isGranted) {
        await Permission.requestInstallPackages.request();
      }
      await ApkInstaller.installApk(file.path);
      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e, stackTrace) {
      recordError(e, stack: stackTrace, source: 'update_dialog');
      _fail(l10n.update_install_failed);
    }
  }

  Future<void> _launchInBrowser(Uri url) async {
    if (!await ExternalBrowser.open(url.toString())) {
      throw 'Could not launch $url';
    }
  }
}
