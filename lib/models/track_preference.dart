import 'package:isar_community/isar.dart';
part 'track_preference.g.dart';

@collection
@Name("Track Preference")
class TrackPreference {
  Id? syncId;

  String? username;

  /// The account's name to show: AniList's [username] is a numeric viewer id,
  /// which its queries parse as an int.
  String? displayName;

  /// The account's avatar, as a URL. Null when the service has none or the
  /// login predates this being stored.
  String? avatarUrl;

  String? oAuth;

  String? prefs;

  TrackPreference({
    this.syncId,
    this.username,
    this.displayName,
    this.avatarUrl,
    this.oAuth,
    this.prefs,
  });

  TrackPreference.fromJson(Map<String, dynamic> json) {
    syncId = json['syncId'];
    username = json['username'];
    displayName = json['displayName'];
    avatarUrl = json['avatarUrl'];
    oAuth = json['oAuth'];
    prefs = json['prefs'];
  }

  Map<String, dynamic> toJson() => {
    'syncId': syncId,
    'username': username,
    'displayName': displayName,
    'avatarUrl': avatarUrl,
    'oAuth': oAuth,
    'prefs': prefs,
  };
}
