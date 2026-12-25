import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:mangayomi/models/track_preference.dart';
import 'package:mangayomi/utils/cached_network.dart';

/// Falls back to the name's first letter, then to a person.
class TrackerAccountAvatar extends StatelessWidget {
  const TrackerAccountAvatar({
    super.key,
    required this.preference,
    this.radius = 16,
  });

  final TrackPreference preference;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final url = preference.avatarUrl;
    final name = preference.accountLabel;
    final background = context.shiori.color.ink3;

    if (url == null || url.isEmpty) {
      return CircleAvatar(
        radius: radius,
        backgroundColor: background,
        child: name == null
            ? Icon(Symbols.person_rounded, fill: 1, size: radius)
            : Text(
                name.characters.first.toUpperCase(),
                style: TextStyle(fontSize: radius, fontWeight: FontWeight.bold),
              ),
      );
    }

    return CircleAvatar(
      radius: radius,
      backgroundColor: background,
      backgroundImage: coverProvider(url, line: true),
    );
  }
}

extension TrackerAccountLabel on TrackPreference {
  /// Null when nothing readable is stored: [username] is a numeric id on
  /// AniList, Simkl and Kitsu.
  String? get accountLabel {
    final name = displayName;
    return name == null || name.isEmpty ? null : name;
  }
}
