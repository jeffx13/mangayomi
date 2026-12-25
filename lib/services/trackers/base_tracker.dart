import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/models/track_search.dart';

abstract class BaseTracker {
  Future<bool> checkRefresh();
  Future<Track?> findLibItem(Track track, bool isManga);

  /// Without [before] the entry's own rating and dates are not sent, as the site
  /// may have them finer. [rated]: the rating was just set by hand.
  Future<Track> update(
    Track track,
    bool isManga, {
    Track? before,
    bool rated = false,
  });

  /// Takes [track], as [findLibItem] found it, off the list on the site.
  Future<void> remove(Track track, bool isManga);
  List<TrackStatus> statusList(bool isManga);
  Future<List<TrackSearch>> search(String query, bool isManga);
  Future<List<TrackSearch>> fetchGeneralData({
    bool isManga,
    String rankingType,
  });
  Future<List<TrackSearch>> fetchUserData({bool isManga});

  /// Anilist
  (int, int) getScoreValue();

  /// Anilist
  String displayScore(int score);
}
