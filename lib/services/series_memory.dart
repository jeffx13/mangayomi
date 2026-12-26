/// What the danmaku and subtitle searches keep for each series. The player's
/// series picks answer it, for every screen and for downloads.
abstract final class SeriesMemory {
  static Map<String, dynamic>? Function(int series, String kind) read = (
    _,
    _,
  ) => null;
  static void Function(int series, String kind, Map<String, dynamic>? value)
  write = (_, _, _) {};
}
