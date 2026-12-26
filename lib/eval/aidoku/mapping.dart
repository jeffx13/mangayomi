import 'package:mangayomi/eval/aidoku/aidoku_ext_dart.dart' as aidoku;
import 'package:mangayomi/eval/model/m_chapter.dart';
import 'package:mangayomi/eval/model/m_manga.dart';
import 'package:mangayomi/eval/model/m_pages.dart';
import 'package:mangayomi/models/manga.dart';

// A title's link holds its url and key, a chapter's also its title's.

/// The title a stored [link] stands for, as the source is asked about it.
aidoku.Manga aidokuTitleOfLink(String link) =>
    aidoku.Manga(key: _mangaKey(link), title: '', url: _mangaUrl(link));

/// The chapter a stored [link] stands for.
aidoku.Chapter aidokuChapterOfLink(String link, {String? title}) =>
    aidoku.Chapter(
      key: _chapterKey(link),
      title: title,
      url: _chapterUrl(link),
    );

MPages aidokuPagesOf(aidoku.MangaPageResult res) {
  final list = res.entries.map((m) {
    return MManga(
      name: m.title,
      link: '${_esc(m.url ?? '')}|${_esc(m.key)}',
      imageUrl: m.cover,
      author: m.authors?.join(', '),
      artist: m.artists?.join(', '),
      description: m.description,
      genre: m.tags,
      status: _statusOf(m.status),
    );
  }).toList();

  return MPages(list: list, hasNextPage: res.hasNextPage);
}

MManga aidokuMangaOf(aidoku.Manga m, String fallbackUrl) {
  final mangaKey = m.key.isNotEmpty ? m.key : _mangaKey(fallbackUrl);
  final mangaUrl = m.url ?? _mangaUrl(fallbackUrl);

  final chapters = m.chapters?.map((c) {
    return MChapter(
      name:
          c.title ??
          (c.chapterNumber != null ? 'Chapter ${c.chapterNumber}' : 'Chapter'),
      url:
          '${_esc(c.url ?? '')}|${_esc(c.key)}|${_esc(mangaKey)}|${_esc(mangaUrl ?? '')}',
      dateUpload: c.dateUploaded != null
          ? '${c.dateUploaded!.millisecondsSinceEpoch}'
          : null,
      scanlator: c.scanlators?.join(', '),
      thumbnailUrl: c.thumbnail,
    );
  }).toList();

  return MManga(
    name: m.title,
    link: '${_esc(mangaUrl ?? '')}|${_esc(mangaKey)}',
    imageUrl: m.cover,
    author: m.authors?.join(', '),
    artist: m.artists?.join(', '),
    description: m.description,
    genre: m.tags,
    status: _statusOf(m.status),
    chapters: chapters,
    // Aidoku counts in seconds.
    nextUpdate: switch (m.nextUpdateTime) {
      final seconds? => seconds * 1000,
      _ => null,
    },
  );
}

Status _statusOf(aidoku.PublishingStatus status) {
  return switch (status) {
    aidoku.PublishingStatus.ongoing => Status.ongoing,
    aidoku.PublishingStatus.completed => Status.completed,
    aidoku.PublishingStatus.hiatus => Status.onHiatus,
    aidoku.PublishingStatus.cancelled => Status.canceled,
    _ => Status.unknown,
  };
}

String _esc(String s) => s.replaceAll('%', '%25').replaceAll('|', '%7C');
String _unesc(String s) => s.replaceAll('%7C', '|').replaceAll('%25', '%');

List<String>? _linkParts(String url) =>
    url.contains('|') ? url.split('|').map(_unesc).toList() : null;

String _mangaKey(String url) {
  final parts = _linkParts(url);
  if (parts != null) {
    if (parts.length >= 3 && parts[2].isNotEmpty) return parts[2];
    if (parts.length >= 2 && parts[1].isNotEmpty) return parts[1];
  }
  final uri = Uri.tryParse(url);
  if (uri != null && uri.pathSegments.isNotEmpty) {
    final titleIdx = uri.pathSegments.indexOf('title');
    if (titleIdx != -1 && titleIdx + 1 < uri.pathSegments.length) {
      return uri.pathSegments[titleIdx + 1];
    }
    final mangaIdx = uri.pathSegments.indexOf('manga');
    if (mangaIdx != -1 && mangaIdx + 1 < uri.pathSegments.length) {
      return uri.pathSegments[mangaIdx + 1];
    }
    return uri.pathSegments.first;
  }
  return url;
}

String? _mangaUrl(String url) {
  final parts = _linkParts(url);
  if (parts != null) {
    final u = parts.length >= 4 ? parts[3] : parts[0];
    return u.isEmpty ? null : u;
  }
  final uri = Uri.tryParse(url);
  if (uri != null && uri.pathSegments.isNotEmpty) {
    return '${uri.scheme}://${uri.host}/${uri.pathSegments.first}';
  }
  return url;
}

String _chapterKey(String url) {
  final parts = _linkParts(url);
  if (parts != null && parts.length >= 2 && parts[1].isNotEmpty) {
    return parts[1];
  }
  final uri = Uri.tryParse(url);
  if (uri != null && uri.pathSegments.isNotEmpty) {
    final chapterIdx = uri.pathSegments.indexOf('chapter');
    if (chapterIdx != -1 && chapterIdx + 1 < uri.pathSegments.length) {
      return uri.pathSegments[chapterIdx + 1];
    }
    final segments = uri.pathSegments
        .where((s) => s.isNotEmpty && s != 'index.html')
        .toList();
    if (segments.isNotEmpty) {
      if (segments.length > 1 && int.tryParse(segments.last) != null) {
        return segments[segments.length - 2];
      }
      return segments.last;
    }
  }
  return url;
}

String? _chapterUrl(String url) {
  final parts = _linkParts(url);
  if (parts == null) return url;
  return parts[0].isEmpty ? null : parts[0];
}
