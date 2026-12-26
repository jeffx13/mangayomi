import 'package:flutter/foundation.dart';

/// The padlock on the player's controls. Kept outside the page, which each
/// episode has its own of, until the viewer leaves the player.
final playerLocked = ValueNotifier(false);
