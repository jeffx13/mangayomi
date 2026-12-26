import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/learning_options.dart';
import 'package:mangayomi/providers/settings_invalidation.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/services/picture_text/picture_reader.dart';

final learningProvider = NotifierProvider<LearningNotifier, LearningOptions>(
  LearningNotifier.new,
);

class LearningNotifier extends Notifier<LearningOptions> {
  @override
  LearningOptions build() {
    ref.watch(settingsRowProvider);
    final saved = settingsRepository.current.learningOptions;
    return LearningOptions.fromJson(saved == null ? {} : jsonDecode(saved));
  }

  void set(void Function(LearningOptions options) change) {
    final next = LearningOptions.fromJson(state.toJson());
    change(next);
    state = next;
    settingsRepository.update(
      (s) => s.learningOptions = jsonEncode(next.toJson()),
    );
  }
}

/// Whether this device reads the words of a picture without the internet.
final deviceReadsPicturesProvider = FutureProvider(
  (ref) => deviceReadsPictures(),
);

/// Who reads the words in a picture: the one chosen, else the device where it
/// can.
final pictureReaderProvider = Provider<PictureReader>((ref) {
  final chosen = ref.watch(learningProvider.select((o) => o.pictureReader));
  final own = ref.watch(deviceReadsPicturesProvider).value ?? false;
  return own ? chosen ?? PictureReader.device : PictureReader.google;
});
