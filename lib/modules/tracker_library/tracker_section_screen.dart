import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/models/track_search.dart';
import 'package:mangayomi/modules/tracker_library/tracker_library_card.dart';
import 'package:mangayomi/modules/tracker_library/tracker_library_section.dart';
import 'package:mangayomi/modules/widgets/error_state.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/repositories/track_repository.dart';
import 'package:mangayomi/repositories/tracker_library_cache_repository.dart';
import 'package:super_sliver_list/super_sliver_list.dart';

class TrackerSectionScreen extends StatefulWidget {
  final TrackLibrarySection section;

  const TrackerSectionScreen({super.key, required this.section});

  @override
  State<TrackerSectionScreen> createState() => _TrackerSectionScreenState();
}

class _TrackerSectionScreenState extends State<TrackerSectionScreen> {
  String _errorMessage = "";
  bool _isLoading = true;
  List<TrackSearch> _tracks = [];
  late StreamSubscription<List<Track>> _trackStreamSub;
  Map<int, Track> _trackIndex = {};
  int _fetchGeneration = 0;

  @override
  void initState() {
    super.initState();
    _fetchData();
    _subscribeToTracks();
  }

  void _subscribeToTracks() {
    _trackStreamSub = trackRepository
        .watchByItemTypeWithMangaId(widget.section.itemType)
        .listen((tracks) {
          if (mounted) {
            setState(() {
              _trackIndex = {
                for (final t in tracks)
                  // Media ids are each tracker's own: the same number on
                  // another tracker is another series.
                  if (t.mediaId != null && t.syncId == widget.section.syncId)
                    t.mediaId!: t,
              };
            });
            // Read from the device: a change to an entry moves it between
            // shelves at once.
            if (!widget.section.cache) _fetchData();
          }
        });
  }

  @override
  void dispose() {
    _trackStreamSub.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = l10nLocalizations(context)!;
    return Scaffold(
      body: IntrinsicHeight(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              dense: true,
              title: Text(trackerShelfTitle(l10n, widget.section.name)),
            ),
            _isLoading
                ? const SizedBox(
                    height: 60,
                    child: Center(child: ShioriSkeleton.line(width: 160)),
                  )
                : Builder(
                    builder: (context) {
                      if (_errorMessage.isNotEmpty) {
                        return ErrorState(
                          compact: true,
                          detail: _errorMessage,
                          onRetry: () {
                            setState(() {
                              _isLoading = true;
                              _errorMessage = "";
                            });
                            _fetchData();
                          },
                        );
                      }
                      if (_tracks.isNotEmpty) {
                        return SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(
                            horizontal: ShioriSpace.s16,
                          ),
                          child: Row(
                            spacing: ShioriSpace.s12,
                            children: [
                              for (final track in _tracks)
                                TrackerLibraryImageCard(
                                  track: track,
                                  itemType: widget.section.itemType,
                                  libraryTrack: _trackIndex[track.mediaId],
                                ),
                            ],
                          ),
                        );
                      }
                      return SizedBox(
                        height: 60,
                        child: ShioriEmptyState(
                          icon: Symbols.search_off_rounded,
                          title: l10n.no_result,
                          compact: true,
                        ),
                      );
                    },
                  ),
          ],
        ),
      ),
    );
  }

  Future<void> _fetchData() async {
    final section = widget.section;
    final key = "${section.syncId}-${section.itemType.name}-${section.name}";
    final generation = ++_fetchGeneration;
    bool current() => mounted && generation == _fetchGeneration;
    try {
      if (!section.isSearch && section.cache) {
        final cached = await trackerLibraryCacheRepository.get(key);
        if (cached != null) {
          if (current()) {
            setState(() {
              _errorMessage = "";
              _tracks = cached;
              _isLoading = false;
            });
          }
          return;
        }
      }
      final tracks = await section.func() ?? [];
      if (section.cache && !section.isSearch) {
        await trackerLibraryCacheRepository.put(key, tracks);
      }
      if (current()) {
        setState(() {
          _errorMessage = "";
          _tracks = tracks;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (current()) {
        setState(() {
          _errorMessage = e.toString();
          _isLoading = false;
        });
      }
    }
  }
}

class SuperPrecalculationPolicy extends ExtentPrecalculationPolicy {
  @override
  bool shouldPrecalculateExtents(ExtentPrecalculationContext context) {
    return context.numberOfItems < 100;
  }
}
