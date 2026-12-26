import 'dart:io';

import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/providers/settings_invalidation.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'player_decoder_state_provider.g.dart';

final hwdecs = {
  "no": ["all"],
  "auto": ["all"],
  "d3d11va": ["windows"],
  "d3d11va-copy": ["windows"],
  "videotoolbox": ["ios", "macos"],
  "videotoolbox-copy": ["ios", "macos"],
  "vaapi": ["linux"],
  "vaapi-copy": ["linux"],
  "vdpau": ["linux"],
  "vdpau-copy": ["linux"],
  "nvdec": ["windows", "linux"],
  "nvdec-copy": ["windows", "linux"],
  "mediacodec": ["android"],
  "mediacodec-copy": ["android"],
  "crystalhd": ["linux"],
};

/// Whether the decoder [mode] can work on this platform.
bool hwdecRunsHere(String mode) {
  // Offered on a TV alone, and as good anywhere as auto.
  if (mode == "auto-copy") return true;
  final platforms = hwdecs[mode] ?? const <String>[];
  return platforms.contains("all") ||
      platforms.contains(Platform.operatingSystem);
}

@riverpod
class HwdecModeState extends _$HwdecModeState {
  @override
  String build({bool rawValue = false}) {
    ref.watch(settingsRowProvider);
    final hwdecMode = settingsRepository.current.hwdecMode ?? "auto";
    if (rawValue) {
      return hwdecMode;
    }
    if (!hwdecRunsHere(hwdecMode)) {
      return isAndroid ? "auto-safe" : "auto";
    }
    return hwdecMode;
  }

  void set(String value) {
    state = value;
    settingsRepository.update((s) => s.hwdecMode = value);
  }
}

@riverpod
class EnableHardwareAccelState extends _$EnableHardwareAccelState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    final userSetting = settingsRepository.current.enableHardwareAcceleration;
    if (userSetting != null) {
      return userSetting;
    }
    return !(isMacOS || isWindows);
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.enableHardwareAcceleration = value);
  }
}

@riverpod
class DebandingState extends _$DebandingState {
  @override
  DebandingType build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.debandingType;
  }

  void set(DebandingType value) {
    state = value;
    settingsRepository.update((s) => s.debandingType = value);
  }
}

@riverpod
class UseGpuNextState extends _$UseGpuNextState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.enableGpuNext ?? false;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.enableGpuNext = value);
  }
}

@riverpod
class UseYUV420PState extends _$UseYUV420PState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.useYUV420P ?? false;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.useYUV420P = value);
  }
}
