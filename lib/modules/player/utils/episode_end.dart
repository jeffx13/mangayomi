/// What follows an episode whose video ran out.
enum EpisodeEnd {
  /// The stream broke off short of its end: nothing follows.
  brokeOff,

  /// The next episode, by itself.
  next,

  /// Nothing is left: the card that says the series is over.
  seriesOver,

  /// It stays where it ended.
  stays,
}

/// A remote has no way to the card, and a video sought back plays under none.
EpisodeEnd episodeEnd({
  required bool ended,
  required bool hasNext,
  required bool goesOn,
  required bool completed,
  required bool tv,
}) {
  if (!ended) return EpisodeEnd.brokeOff;
  if (hasNext) return goesOn ? EpisodeEnd.next : EpisodeEnd.stays;
  return completed && !tv ? EpisodeEnd.seriesOver : EpisodeEnd.stays;
}
