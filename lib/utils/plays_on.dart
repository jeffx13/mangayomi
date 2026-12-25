import 'package:flutter/foundation.dart';
import 'package:mangayomi/models/chapter.dart';

/// A book whose player goes on with its page closed, as the small bar over the
/// tabs shows it and stops it.
abstract interface class PlaysOn implements Listenable {
  /// The file that plays.
  Chapter get episode;

  /// The chapter it is in, where the file has any with a name.
  String? get part;

  /// How far it is, of 1, in what is named; null until the length is known.
  double? get progress;

  bool get playing;

  /// Whether it waits for its file, or for the next.
  bool get loading;

  /// Why it does not go on, in words.
  String? get notice;

  void toggle();
  void skipBack();

  /// Writes its place down and closes it. Without [save] nothing is written: the
  /// file or its title is gone, or about to be replaced.
  void end({bool save = true});
}

/// The book that plays on, null while none does.
final playsOn = ValueNotifier<PlaysOn?>(null);

/// Whether a player's page is open, when what was heard last is in no bar.
final playerOpen = ValueNotifier(false);
