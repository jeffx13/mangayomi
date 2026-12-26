/// What was chosen for a title while watching it, as JSON, and when.
typedef TitleChoice = ({String data, int at});

/// The way to the choices made for titles, which the player keeps and hands
/// over as it loads them; sync carries them from device to device.
class TitleChoices {
  const TitleChoices({required this.changedSince, required this.take});

  /// Those made or taken since a time, by the title's id.
  final Map<int, TitleChoice> Function(int since) changedSince;

  /// Takes a title's choices if they are newer than what is kept.
  final void Function(int mangaId, String data, int at) take;

  static TitleChoices? store;
}
