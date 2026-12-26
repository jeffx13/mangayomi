import 'dart:io';

import 'package:mangayomi/utils/platform_utils.dart';
import 'package:archive/archive.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/providers/player_decoder_state_provider.dart';
import 'package:mangayomi/providers/player_state_provider.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/storage_provider.dart';
import 'package:path/path.dart' as path;
import 'package:mangayomi/utils/error_toast.dart';

/// Every decoder mpv offers, with the platforms it runs on.
List<ShioriChoice<String>> _hwdecChoices(AppLocalizations l10n) => [
  ShioriChoice('no', l10n.decoder_software),
  ShioriChoice('auto', l10n.decoder_auto_hardware),
  const ShioriChoice('d3d11va', 'd3d11va', subtitle: 'Windows 8+'),
  const ShioriChoice('d3d11va-copy', 'd3d11va-copy', subtitle: 'Windows 8+'),
  const ShioriChoice('videotoolbox', 'videotoolbox', subtitle: 'iOS, macOS'),
  const ShioriChoice(
    'videotoolbox-copy',
    'videotoolbox-copy',
    subtitle: 'iOS, macOS',
  ),
  const ShioriChoice('vaapi', 'vaapi', subtitle: 'Linux (AMD, Intel)'),
  const ShioriChoice(
    'vaapi-copy',
    'vaapi-copy',
    subtitle: 'Linux (AMD, Intel)',
  ),
  const ShioriChoice('vdpau', 'vdpau', subtitle: 'Linux (NVIDIA)'),
  const ShioriChoice('vdpau-copy', 'vdpau-copy', subtitle: 'Linux (NVIDIA)'),
  const ShioriChoice('nvdec', 'nvdec', subtitle: 'CUDA'),
  const ShioriChoice('nvdec-copy', 'nvdec-copy', subtitle: 'CUDA'),
  const ShioriChoice('mediacodec', 'mediacodec', subtitle: 'HW (Android)'),
  const ShioriChoice(
    'mediacodec-copy',
    'mediacodec-copy',
    subtitle: 'HW+ (Android)',
  ),
  const ShioriChoice('crystalhd', 'crystalhd'),
];

class PlayerAdvancedSettings extends ConsumerStatefulWidget {
  const PlayerAdvancedSettings({super.key});

  @override
  ConsumerState<PlayerAdvancedSettings> createState() =>
      _PlayerAdvancedSettingsState();
}

class _PlayerAdvancedSettingsState
    extends ConsumerState<PlayerAdvancedSettings> {
  @override
  Widget build(BuildContext context) {
    final useMpvConfig = ref.watch(useMpvConfigStateProvider);
    final hwdecMode = ref.watch(hwdecModeStateProvider(rawValue: true));
    final l10n = context.l10n;
    return Column(
      children: [
        ShioriSettingsGroup(
          children: [
            ShioriSwitchRow(
              title: l10n.stream_stats,
              subtitle: l10n.stream_stats_info,
              value: ref.watch(streamStatsStateProvider),
              onChanged: (v) =>
                  ref.read(streamStatsStateProvider.notifier).set(v),
            ),
          ],
        ),
        ShioriSettingsGroup(
          title: l10n.video_decoding,
          children: [
            ShioriSwitchRow(
              title: l10n.enable_hardware_accel,
              subtitle: l10n.enable_hardware_accel_info,
              value: ref.watch(enableHardwareAccelStateProvider),
              onChanged: (v) =>
                  ref.read(enableHardwareAccelStateProvider.notifier).set(v),
            ),
            ShioriValueRow<String>(
              title: l10n.hwdec,
              value: hwdecMode,
              options: [
                for (final choice in _hwdecChoices(l10n))
                  // Keep a value set elsewhere visible, so it can be changed.
                  if (choice.value == hwdecMode || hwdecRunsHere(choice.value))
                    choice,
              ],
              onChanged: (v) => ref
                  .read(hwdecModeStateProvider(rawValue: true).notifier)
                  .set(v),
            ),
            if (isAndroid)
              ShioriSwitchRow(
                title: l10n.enable_gpu_next,
                subtitle: l10n.enable_gpu_next_info,
                value: ref.watch(useGpuNextStateProvider),
                onChanged: (v) =>
                    ref.read(useGpuNextStateProvider.notifier).set(v),
              ),
            ShioriValueRow<DebandingType>(
              title: l10n.debanding,
              value: ref.watch(debandingStateProvider),
              options: [
                ShioriChoice(DebandingType.none, l10n.debanding_none),
                ShioriChoice(DebandingType.cpu, 'CPU'),
                ShioriChoice(DebandingType.gpu, 'GPU'),
              ],
              onChanged: (v) =>
                  ref.read(debandingStateProvider.notifier).set(v),
            ),
            ShioriSwitchRow(
              title: l10n.use_yuv420p,
              subtitle: l10n.use_yuv420p_info,
              value: ref.watch(useYUV420PStateProvider),
              onChanged: (v) =>
                  ref.read(useYUV420PStateProvider.notifier).set(v),
            ),
          ],
        ),
        ShioriSettingsGroup(
          title: l10n.group_scripts,
          children: [
            ShioriSettingRow(
              title: l10n.custom_buttons,
              subtitle: l10n.custom_buttons_info,
              arrow: true,
              onTap: () => context.push('/customButtonScreen'),
            ),
            ShioriSwitchRow(
              title: l10n.enable_mpv,
              subtitle: l10n.mpv_info,
              value: useMpvConfig,
              onChanged: (value) async {
                if (value && !(await _checkMpvConfig(context))) {
                  return;
                }
                ref.read(useMpvConfigStateProvider.notifier).set(value);
              },
            ),
            ShioriSettingRow(
              title: l10n.mpv_redownload,
              subtitle: l10n.mpv_redownload_info,
              onTap: () => _checkMpvConfig(context, redownload: true),
            ),
          ],
        ),
      ],
    );
  }

  Future<bool> _checkMpvConfig(
    BuildContext context, {
    bool redownload = false,
  }) async {
    final l10n = context.l10n;
    final provider = StorageProvider();
    final dir = await provider.requestPermission()
        ? await provider.getMpvDirectory()
        : null;
    if (dir == null) {
      botToast(l10n.mpv_config_folder_failed, tone: ShioriToastTone.error);
      return false;
    }
    final mpvFile = File('${dir.path}/mpv.conf');
    final inputFile = File('${dir.path}/input.conf');
    final filesMissing =
        !(await mpvFile.exists()) && !(await inputFile.exists());
    if ((redownload || filesMissing) && context.mounted) {
      final confirmed = await showShioriConfirm(
        context,
        title: l10n.enable_mpv,
        message: redownload ? l10n.mpv_reset_message : l10n.mpv_download,
        confirmLabel: redownload ? l10n.reset : l10n.add,
      );
      if (!confirmed) return false;
      try {
        // The configuration ships with the app; nothing is fetched.
        final bytes = await rootBundle.load("assets/mangayomi_mpv.zip");
        final archive = ZipDecoder().decodeBytes(bytes.buffer.asUint8List());
        String shadersDir = path.join(dir.path, 'shaders');
        await Directory(shadersDir).create(recursive: true);
        String scriptsDir = path.join(dir.path, 'scripts');
        await Directory(scriptsDir).create(recursive: true);
        for (final file in archive.files) {
          if (file.name == "mpv.conf") {
            await mpvFile.writeAsBytes(file.content);
          } else if (file.name == "input.conf") {
            await inputFile.writeAsBytes(file.content);
          } else if (file.name.startsWith("shaders/") &&
              file.name.endsWith(".glsl")) {
            final shaderFile = File('$shadersDir/${file.name.split("/").last}');
            await shaderFile.writeAsBytes(file.content);
          } else if (file.name.startsWith("scripts/") &&
              (file.name.endsWith(".js") || file.name.endsWith(".lua"))) {
            final scriptFile = File('$scriptsDir/${file.name.split("/").last}');
            await scriptFile.writeAsBytes(file.content);
          }
        }
      } catch (e, st) {
        toastError(e, stack: st, source: 'mpv config');
        return false;
      }
      botToast(l10n.mpv_config_ready);
      return true;
    }
    return context.mounted;
  }
}
