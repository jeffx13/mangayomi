import 'dart:ffi';

import 'package:ffi/ffi.dart';
import 'package:html/parser.dart' show parseFragment;

/// The longest file name stem, in UTF-8 bytes: leaves room under the 255 a
/// name may have for ' [id]', '.mp4.part' and '_subtitles'.
const maxFileNameStemBytes = 230;

extension StringExtensions on String {
  String substringAfter(String pattern) {
    final startIndex = indexOf(pattern);
    if (startIndex == -1) return substring(0);

    final start = startIndex + pattern.length;
    return substring(start);
  }

  String substringAfterLast(String pattern) {
    return split(pattern).last;
  }

  String substringBefore(String pattern) {
    final endIndex = indexOf(pattern);
    if (endIndex == -1) return substring(0);

    return substring(0, endIndex);
  }

  String substringBeforeLast(String pattern) {
    final endIndex = lastIndexOf(pattern);
    if (endIndex == -1) return substring(0);

    return substring(0, endIndex);
  }

  String substringBetween(String left, String right) {
    int startIndex = 0;
    int index = indexOf(left, startIndex);
    if (index == -1) return "";
    int leftIndex = index + left.length;
    int rightIndex = indexOf(right, leftIndex);
    if (rightIndex == -1) return "";
    startIndex = rightIndex + right.length;
    return substring(leftIndex, rightIndex);
  }

  /// A file name stem from this text: forbidden characters replaced by
  /// [source], cut to [maxFileNameStemBytes] so the id and extension a
  /// download adds still fit the 255 bytes a name may have.
  String replaceForbiddenCharacters(String source) {
    return replaceAll(
      RegExp(r'[\\/:*?"<>|\0]|(^CON$|^PRN$|^AUX$|^NUL$|^COM[1-9]$|^LPT[1-9]$)'),
      source,
    ).limitUtf8Bytes(maxFileNameStemBytes);
  }

  /// This text cut at a character boundary to at most [maxBytes] in UTF-8.
  String limitUtf8Bytes(int maxBytes) {
    var bytes = 0;
    var end = 0;
    for (final rune in runes) {
      bytes += rune < 0x80
          ? 1
          : rune < 0x800
          ? 2
          : rune < 0x10000
          ? 3
          : 4;
      if (bytes > maxBytes) return substring(0, end);
      end += rune > 0xFFFF ? 2 : 1;
    }
    return this;
  }

  String get getUrlWithoutDomain {
    try {
      final uri = Uri.parse(replaceAll(' ', '%20'));
      String out = uri.path;
      if (uri.query.isNotEmpty) {
        out += '?${uri.query}';
      }
      if (uri.fragment.isNotEmpty) {
        out += '#${uri.fragment}';
      }
      return out.isEmpty ? this : out;
    } catch (_) {
      return this;
    }
  }

  String htmlToPlainText() {
    if (trim().isEmpty) return '';
    final withBreaks = replaceAll(
      RegExp(r'<br\s*/?>', caseSensitive: false),
      ' ',
    );
    final text = parseFragment(withBreaks).text ?? '';
    return text.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  bool isMediaVideo() {
    // Match against the URL path only — query strings (e.g. AnimeGG's
    // `?for=...`) and fragments must not defeat the suffix check. Use a
    // leading `.` so e.g. `flashmp4` doesn't accidentally match.
    final lower = (Uri.tryParse(this)?.path ?? this).toLowerCase();
    return const [
      "3gp",
      "avi",
      "mpg",
      "mpeg",
      "webm",
      "ogg",
      "flv",
      "m4v",
      "mvp",
      "mp4",
      "wmv",
      "mkv",
      "mov",
    ].any((extension) => lower.endsWith(".$extension"));
  }
}

extension DefaultValueExtension on String? {
  String? trimmedOrDefault(String? defaultValue) {
    if (this?.trim().isNotEmpty ?? false) {
      return this!.trim();
    }
    return defaultValue;
  }
}

extension NativeStringExtensions on List<String> {
  Pointer<Pointer<Int8>> strListToPointer() {
    final strings = this;
    List<Pointer<Int8>> int8PointerList = strings
        .map((str) => str.toNativeUtf8().cast<Int8>())
        .toList();

    final Pointer<Pointer<Int8>> pointerPointer = malloc.allocate(
      int8PointerList.length,
    );

    strings.asMap().forEach((index, utf) {
      pointerPointer[index] = int8PointerList[index];
    });

    return pointerPointer;
  }
}
