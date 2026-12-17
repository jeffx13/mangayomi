import 'dart:async';
import 'dart:convert';
import 'dart:ffi';
import 'dart:io';
import 'dart:math';

import 'package:ffi/ffi.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:flutter/services.dart';
import 'package:flutter_qjs/quickjs/ffi.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' as riv;
import 'package:mangayomi/eval/model/m_bridge.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/custom_button.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/anime/providers/anime_player_controller_provider.dart';
import 'package:mangayomi/modules/anime/utils/mpv_subtitle_options.dart';
import 'package:mangayomi/modules/anime/widgets/mobile_player_controls_layout.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/storage_provider.dart';
import 'package:mangayomi/repositories/custom_button_repository.dart';
import 'package:media_kit/generated/libmpv/bindings.dart' as generated;
import 'package:media_kit/media_kit.dart';
import 'package:numberpicker/numberpicker.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:shiori/shiori.dart';
import 'package:mangayomi/modules/anime/utils/series_picks.dart';

/// Encapsulates libmpv property observation, Aniyomi/Mangayomi Lua script IPC,
/// custom button script generation, and subtitle property synchronization.
mixin AnimeMpvBridgeMixin<T extends riv.ConsumerStatefulWidget>
    on riv.ConsumerState<T> {
  Player get mpvBridgePlayer;
  bool get mpvUseLibass;
  bool get mpvUseMpvConfig;
  AnimeStreamController get mpvStreamController;
  ValueNotifier<ActiveCustomButton?> get mpvCustomButton;
  ValueNotifier<List<CustomButton>?> get mpvCustomButtons;
  ValueNotifier<List<(String, int)>> get mpvChapterMarks;
  ValueNotifier<int?> get mpvCurrentChapterMark;
  ValueNotifier<String> get mpvSelectedShader;
  TextEditingController get mpvSubDelayController;

  /// The series' saved choices, including subtitle delay and speed.
  SeriesPicks get seriesPicks;
  TextEditingController get mpvSubSpeedController;
  TextEditingController get mpvAudioDelayController;

  Future<void> mpvSeekTo(int absoluteSeconds);
  Future<void> mpvSeekBy(int deltaSeconds);
  Future<void> mpvPushToNewEpisode(BuildContext context, Chapter episode);

  /// Sends the subtitle style to mpv, which applies it to the subtitles on
  /// screen at once.
  Future<void> applySubtitleSettingsToMpv(
    PlayerSubtitleSettings settings,
  ) async {
    if (!mpvUseLibass) return;
    try {
      final nativePlayer = mpvBridgePlayer.platform as NativePlayer;
      for (final MapEntry(:key, :value) in mpvSubtitleStyle(settings).entries) {
        await nativePlayer.setProperty(key, value);
      }
    } catch (e, s) {
      recordError(e, stack: s, source: 'mpv_subtitle_style');
    }
  }

  /// Called when mpv can't play the file, with [mpvError] saying why; the
  /// track selection mixin tells the viewer.
  void reportPlaybackFailure(String mpvError);

  Future<void> handleMpvEvents(Pointer<generated.mpv_event> event) async {
    try {
      // A broken subtitle or audio file never ends playback, so this is the
      // video.
      if (event.ref.event_id == generated.mpv_event_id.MPV_EVENT_END_FILE) {
        final end = event.ref.data.cast<generated.mpv_event_end_file>().ref;
        if (end.reason ==
            generated.mpv_end_file_reason.MPV_END_FILE_REASON_ERROR) {
          final mpv = (mpvBridgePlayer.platform as NativePlayer).mpv;
          reportPlaybackFailure(
            mpv.mpv_error_string(end.error).cast<Utf8>().toDartString(),
          );
        }
        return;
      }
      if (event.ref.event_id ==
          generated.mpv_event_id.MPV_EVENT_PROPERTY_CHANGE) {
        final prop = event.ref.data.cast<generated.mpv_event_property>();
        final propName = prop.ref.name.cast<Utf8>().toDartString();
        if (kDebugMode) {
          if (propName.startsWith("user-data/")) {
            print("DEBUG 00: $propName - ${prop.ref.format}");
          }
        }
        if (propName.startsWith("user-data/") &&
            prop.ref.format == generated.mpv_format.MPV_FORMAT_NODE) {
          final value = prop.ref.data.cast<generated.mpv_node>();
          // Not awaited. media_kit reads the next mpv event only once this
          // handler returns, and several of these seek, pause or push an
          // episode: each waits for mpv's reply, which arrives as one of
          // those next events. Awaiting them froze the player for good, on
          // the skip button among others. Each reads its event before its
          // first await, while the event is still the current one.
          unawaited(
            _handleMpvNodeEvents(propName, value).catchError(_recordMpvError),
          );
        } else if (propName.startsWith("user-data/") &&
            prop.ref.format == generated.mpv_format.MPV_FORMAT_INT64) {
          final value = prop.ref.data.cast<Int64>().value;
          unawaited(
            _handleMpvNumberEvents(propName, value).catchError(_recordMpvError),
          );
        }
      }
    } catch (e, s) {
      _recordMpvError(e, s);
    }
  }

  void _recordMpvError(Object error, StackTrace stack) =>
      recordError(error, stack: stack, source: 'mpv_event');

  String? _readMpvString(Pointer<generated.mpv_node> value) {
    if (value.ref.format != generated.mpv_format.MPV_FORMAT_STRING) return null;
    final text = value.ref.u.string.cast<Utf8>().toDartString();
    return text.isEmpty ? null : text;
  }

  Future<void> _handleMpvNodeEvents(
    String propName,
    Pointer<generated.mpv_node> value,
  ) async {
    final nativePlayer = mpvBridgePlayer.platform as NativePlayer;
    switch (propName.substring(10)) {
      case "aniyomi/show_text":
        final text = _readMpvString(value);
        if (text == null) break;
        botToast(
          text,
          alignY: -0.99,
          second: 2,
          dismissDirections: const [
            DismissDirection.vertical,
            DismissDirection.horizontal,
          ],
          showIcon: false,
        );
        nativePlayer.setProperty("user-data/aniyomi/show_text", "");
        break;
      case "aniyomi/toggle_ui":
        final text = _readMpvString(value);
        if (text == null) break;
        nativePlayer.setProperty("user-data/aniyomi/toggle_ui", "");
        break;
      case "aniyomi/show_panel":
        final text = _readMpvString(value);
        if (text == null) break;
        nativePlayer.setProperty("user-data/aniyomi/show_panel", "");
        break;
      case "aniyomi/software_keyboard":
        final text = _readMpvString(value);
        if (text == null) break;
        nativePlayer.setProperty("user-data/aniyomi/software_keyboard", "");
        break;
      case "aniyomi/set_button_title":
        final text = _readMpvString(value);
        if (text == null) break;
        final temp = mpvCustomButton.value;
        if (temp == null) break;
        mpvCustomButton.value = temp.copyWith(currentTitle: text);
        nativePlayer.setProperty("user-data/aniyomi/set_button_title", "");
        break;
      case "aniyomi/reset_button_title":
        final text = _readMpvString(value);
        if (text == null) break;
        final temp = mpvCustomButton.value;
        if (temp == null) break;
        mpvCustomButton.value = temp.copyWith(
          currentTitle: temp.button.title ?? "",
        );
        nativePlayer.setProperty("user-data/aniyomi/reset_button_title", "");
        break;
      case "aniyomi/toggle_button":
        final text = _readMpvString(value);
        if (text == null) break;
        final temp = mpvCustomButton.value;
        if (temp == null) break;
        switch (text) {
          case "show":
            mpvCustomButton.value = temp.copyWith(visible: true);
            break;
          case "hide":
            mpvCustomButton.value = temp.copyWith(visible: false);
            break;
          case "toggle":
            mpvCustomButton.value = temp.copyWith(visible: !temp.visible);
            break;
        }
        nativePlayer.setProperty("user-data/aniyomi/toggle_button", "");
        break;
      case "aniyomi/switch_episode":
        final text = _readMpvString(value);
        if (text == null) break;
        switch (text) {
          case "n":
            await mpvPushToNewEpisode(
              context,
              mpvStreamController.getNextEpisode(),
            );
            break;
          case "p":
            await mpvPushToNewEpisode(
              context,
              mpvStreamController.getPrevEpisode(),
            );
            break;
        }
        nativePlayer.setProperty("user-data/aniyomi/switch_episode", "");
        break;
      case "aniyomi/pause":
        final text = _readMpvString(value);
        if (text == null) break;
        switch (text) {
          case "pause":
            await mpvBridgePlayer.pause();
            break;
          case "unpause":
            await mpvBridgePlayer.play();
            break;
          case "pauseunpause":
            await mpvBridgePlayer.playOrPause();
            break;
        }
        nativePlayer.setProperty("user-data/aniyomi/pause", "");
        break;
      case "aniyomi/seek_by":
        final text = _readMpvString(value);
        if (text == null) break;
        final data = int.parse(text.replaceAll("\"", ""));
        await mpvSeekBy(data);
        nativePlayer.setProperty("user-data/aniyomi/seek_by", "");
        break;
      case "aniyomi/seek_to":
        final text = _readMpvString(value);
        if (text == null) break;
        final data = int.parse(text.replaceAll("\"", ""));
        await mpvSeekTo(data);
        nativePlayer.setProperty("user-data/aniyomi/seek_to", "");
        break;
      case "aniyomi/seek_by_with_text":
        final text = _readMpvString(value);
        if (text == null) break;
        final data = text.split("|");
        await mpvSeekBy(int.parse(data[0].replaceAll("\"", "")));
        nativePlayer.command(["show-text", data[1]]);
        nativePlayer.setProperty("user-data/aniyomi/seek_by_with_text", "");
        break;
      case "aniyomi/seek_to_with_text":
        final text = _readMpvString(value);
        if (text == null) break;
        final data = text.split("|");
        await mpvSeekTo(int.parse(data[0].replaceAll("\"", "")));
        nativePlayer.command(["show-text", data[1]]);
        nativePlayer.setProperty("user-data/aniyomi/seek_to_with_text", "");
        break;
      case "aniyomi/launch_int_picker":
        final text = _readMpvString(value);
        if (text == null) break;
        final data = text.split("|");
        final start = int.parse(data[2]);
        final stop = int.parse(data[3]);
        final step = int.parse(data[4]);
        await pickNumber(
          title: data[0],
          format: data[1],
          start: start,
          stop: stop,
          step: step,
          property: data[5],
          // Where the skip length is asked for: the number on the button.
          current: data[5] == introLengthProperty
              ? titleSeconds(mpvCustomButton.value?.currentTitle ?? '')
              : null,
        );
        nativePlayer.setProperty("user-data/aniyomi/launch_int_picker", "");
        break;
      case "mangayomi/chapter_titles":
        if (value.ref.format == generated.mpv_format.MPV_FORMAT_STRING) {
          final text = value.ref.u.string.cast<Utf8>().toDartString();
          final data = jsonDecode(text) as List<dynamic>;
          mpvChapterMarks.value = data
              .map(
                (e) => (
                  e["title"] as String,
                  ((e["timestamp"] as num) * 1000).round(),
                ),
              )
              .toList();
        }
        break;
      case "mangayomi/selected_shader":
        final text = _readMpvString(value);
        mpvSelectedShader.value = text ?? '';
        break;
    }
  }

  /// Asks for a number on a wheel, opening at [current] or else the value of
  /// the mpv [property], and sets the property to the pick. The skip length
  /// is also kept for the series.
  Future<void> pickNumber({
    required String title,
    required String format,
    required int start,
    required int stop,
    required int step,
    required String property,
    int? current,
  }) async {
    final nativePlayer = mpvBridgePlayer.platform as NativePlayer;
    final now =
        current ?? readMpvNumber(await nativePlayer.getProperty(property));
    int value = now == null ? start : max(start, min(stop, now));
    if (!mounted) return;
    await showDialog(
      context: context,
      builder: (context) => ShioriDialog(
        title: title,
        content: StatefulBuilder(
          builder: (context, setState) => NumberPicker(
            value: value,
            minValue: start,
            maxValue: stop,
            step: step,
            haptics: true,
            textStyle: context.shiori.text.row.copyWith(
              color: context.shiori.color.fgMuted,
            ),
            selectedTextStyle: context.shiori.text.seriesTitle.copyWith(
              color: context.shiori.color.accentInk,
            ),
            textMapper: (numberText) => format.replaceAll("%d", numberText),
            onChanged: (picked) => setState(() => value = picked),
          ),
        ),
        actions: [
          ShioriButton.quiet(
            label: context.l10n.cancel,
            onPressed: () => Navigator.pop(context),
          ),
          ShioriButton(
            label: context.l10n.ok,
            onPressed: () {
              if (property == introLengthProperty) {
                seriesPicks.introLength = value;
              }
              unawaited(setMpvInt(nativePlayer, property, value));
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  Future<void> _handleMpvNumberEvents(String propName, int value) async {
    switch (propName.substring(10)) {
      case "mangayomi/current_chapter":
        mpvCurrentChapterMark.value = max(value, 0);
        break;
    }
  }

  Future<void> initCustomButton() async {
    if (!mpvUseMpvConfig) return;
    final customButtons = customButtonRepository.getAllSortedByPos();
    if (customButtons.isEmpty) return;
    final primaryButton =
        customButtons.firstWhereOrNull((e) => e.isFavourite ?? false) ??
        customButtons.first;
    final provider = StorageProvider();
    if (!(await provider.requestPermission())) {
      return;
    }
    final dir = await provider.getMpvDirectory();
    String scriptsDir = path.join(dir!.path, 'scripts');
    final mpvFile = File('$scriptsDir/init_custom_buttons.lua');
    final content = StringBuffer();
    content.writeln("""local lua_modules = mp.find_config_file('scripts')
if lua_modules then
  package.path = package.path .. ';' .. lua_modules .. '/?.lua;' .. lua_modules .. '/?/init.lua;' .. '\${scriptsDir()!!.filePath}' .. '/?.lua'
end
local aniyomi = require 'init_aniyomi_functions'""");
    for (final button in customButtons) {
      content.writeln(
        """
${button.getButtonStartup(primaryButton.id!).trim()}
function button${button.id}()
  ${button.getButtonPress(primaryButton.id!).trim()}
end
mp.register_script_message('call_button_${button.id}', button${button.id})
function button${button.id}long()
  ${button.getButtonLongPress(primaryButton.id!).trim()}
end
mp.register_script_message('call_button_${button.id}_long', button${button.id}long)""",
      );
    }
    await mpvFile.writeAsString(content.toString());
    final nativePlayer = mpvBridgePlayer.platform as NativePlayer;
    await nativePlayer.command(["load-script", mpvFile.path]);
    mpvCustomButton.value = ActiveCustomButton(
      currentTitle: primaryButton.title!,
      visible: true,
      button: primaryButton,
      onPress: () => nativePlayer.command([
        "script-message",
        "call_button_${primaryButton.id}",
      ]),
      onLongPress: () => nativePlayer.command([
        "script-message",
        "call_button_${primaryButton.id}_long",
      ]),
    );
    mpvCustomButtons.value = customButtons;
  }

  void onSubDelayChanged() {
    final nativePlayer = mpvBridgePlayer.platform as NativePlayer;
    final delayMs = int.tryParse(mpvSubDelayController.text);
    if (delayMs != null) {
      seriesPicks.subDelayMs = delayMs;
      final namePtr = "sub-delay".toNativeUtf8();
      final valuePtr = calloc<Double>(1)..value = delayMs / 1000;
      nativePlayer.mpv.mpv_set_property(
        nativePlayer.ctx,
        namePtr.cast(),
        generated.mpv_format.MPV_FORMAT_DOUBLE,
        valuePtr.cast(),
      );
      malloc.free(namePtr);
      malloc.free(valuePtr);
    }
  }

  /// Applies the audio delay typed or stepped in the player, in
  /// milliseconds, and keeps it for the next episodes.
  void onAudioDelayChanged() {
    final delayMs = int.tryParse(mpvAudioDelayController.text);
    if (delayMs == null) return;
    (mpvBridgePlayer.platform as NativePlayer).setProperty(
      'audio-delay',
      '${delayMs / 1000}',
    );
    if (settingsRepository.current.audioDelayMs != delayMs) {
      settingsRepository.update((s) => s.audioDelayMs = delayMs);
    }
  }

  void onSubSpeedChanged() {
    final nativePlayer = mpvBridgePlayer.platform as NativePlayer;
    final speed = double.tryParse(mpvSubSpeedController.text);
    if (speed != null) {
      seriesPicks.subSpeed = speed.clamp(0.1, 10);
      final namePtr = "sub-speed".toNativeUtf8();
      final valuePtr = calloc<Double>(1)
        ..value = speed < 0.1
            ? 0.1
            : speed > 10
            ? 10
            : speed;
      nativePlayer.mpv.mpv_set_property(
        nativePlayer.ctx,
        namePtr.cast(),
        generated.mpv_format.MPV_FORMAT_DOUBLE,
        valuePtr.cast(),
      );
      malloc.free(namePtr);
      malloc.free(valuePtr);
    }
  }

  Future<void> loadAndroidFont() async {
    if (Platform.isAndroid && mpvUseLibass) {
      try {
        final subDir = await getApplicationDocumentsDirectory();
        final fontPath = path.join(subDir.path, 'subfont.ttf');
        final data = await rootBundle.load('assets/fonts/subfont.ttf');
        final bytes = data.buffer.asInt8List(
          data.offsetInBytes,
          data.lengthInBytes,
        );
        final fontFile = await File(fontPath).create(recursive: true);
        await fontFile.writeAsBytes(bytes);
        final nativePlayer = mpvBridgePlayer.platform as NativePlayer;
        await nativePlayer.setProperty('sub-fonts-dir', subDir.path);
        await nativePlayer.setProperty('sub-font', 'Droid Sans Fallback');
      } catch (_) {}
    }
  }
}

/// Sets an mpv property as a number, which a Lua script's observer asking
/// for one gets and mpv reads back without quotes; set as text it is neither.
Future<void> setMpvInt(NativePlayer player, String name, int value) async {
  await player.waitForPlayerInitialization;
  if (player.disposed) return;
  final namePtr = name.toNativeUtf8();
  final valuePtr = calloc<Int64>(1)..value = value;
  player.mpv.mpv_set_property(
    player.ctx,
    namePtr.cast(),
    generated.mpv_format.MPV_FORMAT_INT64,
    valuePtr.cast(),
  );
  malloc.free(namePtr);
  malloc.free(valuePtr);
}
