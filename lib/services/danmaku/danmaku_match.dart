import 'package:mangayomi/services/danmaku/danmaku_names.dart';
import 'package:mangayomi/services/danmaku/danmaku_platform.dart';
import 'package:mangayomi/services/episode_query.dart';
import 'package:mangayomi/services/show_issue.dart';
import 'package:mangayomi/services/show_kind.dart';

/// The episode of a site's list that is asked for, what speaks against taking
/// it, and the seconds of its opening that the video does without.
typedef DanmakuPlace = ({
  DanmakuEpisode episode,
  DanmakuDoubt? doubt,
  int lacks,
});

/// How a site's video compares with one of the same name by their lengths:
/// the very same, one cut, nearly one, another, a piece of it, or nobody
/// knows.
enum _Length { very, alike, near, other, piece, unknown }

/// Lengths up to this far apart, in seconds, are one cut of a video, those of
/// [_very] the very same one, below [_telling] every trailer is alike.
const _slack = 90, _very = 5, _telling = 600;

/// Up to this far apart, and a twentieth of the whole, a video differs in what
/// frames it: a sponsor's words, a notice, an advertisement.
const _nearly = 300;

/// How well a copy without its opening and ending has to fit what is left.
const _frameSlack = 20;

/// A film without its closing credits lacks at most this.
const _credits = 480;

(_Length, int) _compare(DanmakuEpisode site, int seconds) {
  if (site.seconds == 0 || seconds == 0) return (_Length.unknown, 0);
  final apart = (site.seconds - seconds).abs();
  if (apart <= _very && seconds > _telling) return (_Length.very, 0);
  if (apart <= _slack) return (_Length.alike, 0);
  final begins = site.begins, ends = site.ends;
  for (final (from, to) in [
    if (begins > 0 && ends > 0) (begins, ends),
    if (ends > 0) (0, ends),
    if (begins > 0) (begins, site.seconds),
  ]) {
    if ((to - from - seconds).abs() <= _frameSlack) {
      return (_Length.alike, from);
    }
  }
  if (site.seconds * 3 < seconds) return (_Length.piece, 0);
  return apart <= _nearly && apart * 20 <= seconds
      ? (_Length.near, 0)
      : (_Length.other, 0);
}

/// Whether a video of [seconds] could be the site's [episode] without its
/// opening or its ending, which the site has not said yet.
bool mayBeCut(DanmakuEpisode episode, int seconds) =>
    seconds > 0 &&
    episode.seconds - seconds > _slack &&
    episode.begins + episode.ends == 0;

/// Whether a video of [seconds] is the site's [episode] in one cut, with or
/// without its opening and ending.
bool sameCut(DanmakuEpisode episode, int seconds) =>
    switch (_compare(episode, seconds).$1) {
      _Length.very || _Length.alike => true,
      _ => false,
    };

/// The seconds of [episode] that a video of [seconds] does without at the
/// start.
int lacksOf(DanmakuEpisode episode, int seconds) =>
    _compare(episode, seconds).$2;

/// Whether a show of kind [site] can hold what is asked: null for no, false
/// where only the length can tell.
bool? holdsAsked(EpisodeQuery q, ShowKind? site) {
  if (site == null) return true;
  if (q.film) {
    return switch (site) {
      ShowKind.film => true,
      ShowKind.anime => q.kind == ShowKind.anime,
      ShowKind.documentary => false,
      _ => q.kind == site ? true : null,
    };
  }
  if (q.issue != null) {
    return switch (site) {
      ShowKind.variety => true,
      ShowKind.documentary => false,
      ShowKind.film => q.alone ? false : null,
      _ => null,
    };
  }
  if (site == ShowKind.film) return q.alone ? false : null;
  final two = {q.kind, site};
  return !(two.contains(ShowKind.anime) && two.contains(ShowKind.series));
}

/// Where in [list] of a site's [show] the episode [q] is, the video being
/// [seconds] long, 0 while nobody knows. [doubt] is what speaks against the
/// show's name, [unlike] that its kind is another; [offset] how far its
/// numbers were set off by hand.
DanmakuPlace? placeOf(
  List<DanmakuEpisode> list,
  EpisodeQuery q, {
  required DanmakuShow show,
  DanmakuDoubt? doubt,
  bool unlike = false,
  int seconds = 0,
  int offset = 0,
}) {
  if (list.isEmpty) return null;
  final issue = q.issue;
  if (q.film || q.alone && (issue?.plain ?? show.isA == ShowKind.film)) {
    return _film(list, doubt, unlike, seconds);
  }
  if (issue != null) return _issue(list, issue, show, doubt, seconds);
  final asked = q.episode;
  if (asked == null) return null;
  final byNumber = <int, DanmakuEpisode>{};
  for (final e in list) {
    // An extra can bear its episode's number, behind it.
    if (e.number case final number?) byNumber.putIfAbsent(number, () => e);
  }
  // Some sources count a variety show's issues as episodes.
  if (byNumber.isEmpty) {
    final counted = ShowIssue(number: asked + offset);
    return _issue(list, counted, show, doubt, seconds);
  }
  final found = offset != 0
      ? byNumber[asked + offset]
      : episodeOf(byNumber, asked);
  if (found == null) return null;
  final (length, lacks) = _compare(found, seconds);
  // All the site has of it is a preview.
  if (length == _Length.piece) return null;
  if (doubt != null) {
    // Neither its name nor its length: another show.
    if (length == _Length.other || length == _Length.near) return null;
    // Episodes of anime are all of one length, which tells nothing.
    final same =
        doubt == DanmakuDoubt.name &&
        length == _Length.very &&
        show.isA != ShowKind.anime;
    return (episode: found, doubt: same ? null : doubt, lacks: lacks);
  }
  final fits = switch (length) {
    _Length.other => false,
    _Length.unknown => !unlike,
    _ => true,
  };
  return (
    episode: found,
    doubt: fits ? null : DanmakuDoubt.length,
    lacks: lacks,
  );
}

/// The nearest to [seconds], or the longest: beside a film stand its trailers,
/// and other copies of it.
DanmakuPlace? _film(
  List<DanmakuEpisode> list,
  DanmakuDoubt? doubt,
  bool unlike,
  int seconds,
) {
  // 流浪地球 is not 流浪地球2, however long it is.
  if (doubt == DanmakuDoubt.season) return null;
  final found = list.reduce((a, b) {
    if (seconds == 0) return b.seconds > a.seconds ? b : a;
    return (b.seconds - seconds).abs() < (a.seconds - seconds).abs() ? b : a;
  });
  final (length, lacks) = _compare(found, seconds);
  if (length == _Length.piece) return null;
  if (doubt != null) {
    return switch (length) {
      _Length.very => (episode: found, doubt: null, lacks: lacks),
      _Length.alike => (episode: found, doubt: doubt, lacks: lacks),
      // Nothing says that it is this film.
      _ => null,
    };
  }
  final less = found.seconds - seconds;
  final fits = switch (length) {
    _Length.other => !unlike && less > 0 && less <= _credits,
    _Length.unknown => !unlike,
    _ => true,
  };
  return (
    episode: found,
    doubt: fits ? null : DanmakuDoubt.length,
    lacks: lacks,
  );
}

const _halves = '上中下';

DanmakuPlace? _issue(
  List<DanmakuEpisode> list,
  ShowIssue wanted,
  DanmakuShow show,
  DanmakuDoubt? doubt,
  int seconds,
) {
  // Whether the show is made of nothing but what is asked for beside it.
  final all = besideIn(show.title, wanted.kind);
  final rows = [
    for (final e in list)
      (e, ShowIssue.read(e.title, show: show.title, day: e.day)),
  ];
  // An extra that names no issue belongs to the one before it.
  rows.sort((a, b) {
    final x = a.$2.day, y = b.$2.day;
    return x == null || y == null ? 0 : x.compareTo(y);
  });
  DanmakuPlace? best;
  // Below one it is not worth offering.
  var most = 0, several = false, best0 = _Length.unknown;
  // Taken for its kind and its length alone, which another may share.
  var byKind = false;
  int? before;
  for (final (episode, issue) in rows) {
    if (!issue.extra && issue.number != null) before = issue.number;
    final days = wanted.daysFrom(issue);
    final (length, lacks) = _compare(episode, seconds);
    if (length == _Length.piece) continue;
    final very = length == _Length.very;
    final kind = all.isEmpty ? issue.kind : all;
    final extra = kind.isNotEmpty;
    // An issue can bear nothing but its title and its day.
    final untold =
        !wanted.extra && extra && !issue.usual && issue.number == null;
    final alike = wanted.extra
        ? extra && (kind.contains(wanted.kind) || wanted.kind.contains(kind)) ||
              !wanted.usual && bareName(episode.title).contains(wanted.kind)
        : !extra || untold && days == 0;
    if (!alike && !very) continue;
    var score = alike ? 0 : -2;
    if (days != null) {
      score += switch (days) {
        0 => 4,
        1 => 3,
        <= 3 => 1,
        _ => -4,
      };
    }
    // An extra can bear a count of its own kind instead, so its number alone
    // never rules it out.
    var counted = false;
    if (wanted.number case final number?) {
      if (issue.number != null) {
        counted = issue.number == number;
      } else if (extra) {
        counted = before == number;
      }
      if (issue.number != null || extra) {
        score += counted ? 4 : (extra ? -2 : -6);
      }
    }
    if (wanted.extra && kind == wanted.kind) score++;
    if (wanted.part.isNotEmpty &&
        issue.part.isNotEmpty &&
        _halves.contains(wanted.part[0]) == _halves.contains(issue.part[0])) {
      // The other half is not this one, though much about it is alike.
      if (wanted.part != issue.part && !very) continue;
      score += wanted.part == issue.part ? 2 : -6;
    }
    score += switch (length) {
      _Length.very => 5,
      _Length.alike => 2,
      _Length.near => 1,
      _Length.other => -3,
      _ => 0,
    };
    // Of a show that may be another one, an issue of another day is.
    if (doubt != null && days != null && days > 3 && !very) continue;
    if (score < most) continue;
    if (score == most) {
      if (best == null) continue;
      several = true;
      // Of one day's rows the issue is the longest.
      if (episode.seconds <= best.episode.seconds) continue;
    } else {
      several = false;
    }
    most = score;
    best0 = length;
    final near = days != null && days <= 1;
    final told = switch (doubt) {
      null => counted || near,
      // One show's issue of that day, whatever season the site calls it.
      DanmakuDoubt.season => near,
      _ => near && (very || length == _Length.alike),
    };
    // 新年特辑 is what both call it, and it is as long.
    byKind =
        !told &&
        doubt == null &&
        wanted.extra &&
        kind == wanted.kind &&
        length == _Length.alike &&
        (wanted.number == null || (issue.number ?? before) == null);
    // The very same length says it where the site calls it something else.
    final surely =
        alike && (told || byKind) ||
        very && doubt != DanmakuDoubt.name && (days == null || days <= 3);
    best = (
      episode: episode,
      doubt: surely ? null : doubt ?? DanmakuDoubt.issue,
      lacks: lacks,
    );
  }
  if (best == null) return null;
  if (byKind && several) {
    return (
      episode: best.episode,
      doubt: DanmakuDoubt.issue,
      lacks: best.lacks,
    );
  }
  if (best.doubt != null) {
    // Neither what it is called nor its length: nothing to offer.
    return best0 == _Length.other ? null : best;
  }
  final fits = switch (best0) {
    _Length.other => false,
    // Which of two halves it is, only the length can tell.
    _Length.unknown => !several,
    _ => true,
  };
  return fits
      ? best
      : (episode: best.episode, doubt: DanmakuDoubt.length, lacks: best.lacks);
}
