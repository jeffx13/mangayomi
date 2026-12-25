import 'package:mangayomi/utils/language.dart';
import 'package:media_kit/media_kit.dart';

const _iso6393LanguageNames = {
  'ara': 'Arabic',
  'ces': 'Czech',
  'chi': 'Chinese',
  'chs': 'Chinese',
  'cht': 'Chinese',
  'dan': 'Danish',
  'deu': 'German',
  'ell': 'Greek',
  'eng': 'English',
  'fas': 'Persian',
  'fin': 'Finnish',
  'fra': 'French',
  'fre': 'French',
  'ger': 'German',
  'gre': 'Greek',
  'heb': 'Hebrew',
  'hin': 'Hindi',
  'hrv': 'Croatian',
  'hun': 'Hungarian',
  'ind': 'Indonesian',
  'ita': 'Italian',
  'jpn': 'Japanese',
  'kor': 'Korean',
  'nld': 'Dutch',
  'nor': 'Norwegian',
  'pol': 'Polish',
  'por': 'Portuguese',
  'ron': 'Romanian',
  'rum': 'Romanian',
  'rus': 'Russian',
  'slk': 'Slovak',
  'slo': 'Slovak',
  'slv': 'Slovenian',
  'spa': 'Spanish; Castilian',
  'srp': 'Serbian',
  'swe': 'Swedish',
  'tha': 'Thai',
  'tur': 'Turkish',
  'ukr': 'Ukrainian',
  'vie': 'Vietnamese',
  'zho': 'Chinese',
};

/// What a track is called. One without a title and a language goes by its
/// place among [tracks] where [numbered] words that ("Track 2"), with its
/// channels where there are several; else by its details.
String audioTrackLabel(
  AudioTrack? track, {
  List<AudioTrack> tracks = const [],
  String Function(int number)? numbered,
}) {
  if (track == null || track.id == 'no') return 'None';
  if (track.id == 'auto') return '';

  final language = _languageName(track.language);
  final title = track.title?.trim() ?? '';
  if (numbered != null && language.isEmpty && title.isEmpty) {
    final real = [
      for (final t in tracks)
        if (t.id != 'auto' && t.id != 'no') t.id,
    ];
    final at = real.indexOf(track.id);
    final name = numbered(at < 0 ? real.length + 1 : at + 1);
    final layout = real.length > 1 ? _channelLayout(track) : null;
    return layout == null ? name : '$name · $layout';
  }
  final details = <String>[];
  final codec = track.codec?.trim() ?? '';
  if (codec.isNotEmpty) details.add(codec);

  final channels = track.channelscount;
  if (channels != null && channels > 0) {
    details.add('${channels}ch');
  } else {
    final channelLayout = track.channels?.trim() ?? '';
    if (channelLayout.isNotEmpty) details.add('${channelLayout}ch');
  }

  final sampleRate = track.samplerate;
  if (sampleRate != null && sampleRate > 0) {
    final kilohertz = sampleRate / 1000;
    final rate = kilohertz == kilohertz.roundToDouble()
        ? kilohertz.toInt().toString()
        : kilohertz.toStringAsFixed(1);
    details.add('${rate}kHz');
  }

  final parts = <String>[];
  if (language.isNotEmpty) parts.add('[$language]');
  if (title.isNotEmpty && title.toLowerCase() != language.toLowerCase()) {
    parts.add(title);
  }

  final base = parts.join(' ');
  if (details.isEmpty) return base.isNotEmpty ? base : track.id;
  return base.isEmpty ? details.join(', ') : '$base ${details.join(', ')}';
}

/// "5.1", "2.0": how the channels are commonly written, where that is known.
String? _channelLayout(AudioTrack track) => switch (track.channelscount) {
  1 => '1.0',
  2 => '2.0',
  6 => '5.1',
  8 => '7.1',
  _ => RegExp(r'^\d\.\d').stringMatch(track.channels?.trim() ?? ''),
};

String subtitleTrackLabel(SubtitleTrack? track) {
  if (track == null || track.id == 'no') return 'None';
  if (track.id == 'auto') return '';

  final language = _languageName(track.language);
  final title = track.title?.trim() ?? '';
  final parts = <String>[];
  if (language.isNotEmpty) parts.add('[$language]');
  if (title.isNotEmpty && title.toLowerCase() != language.toLowerCase()) {
    parts.add(parts.isEmpty ? title : '- $title');
  }

  final base = parts.join(' ');
  if (base.isNotEmpty) return base;
  final channels = track.channels?.trim() ?? '';
  if (channels.isNotEmpty) return channels;
  return track.id;
}

bool audioTrackLanguagesMatch(String? first, String? second) {
  final firstFamily = _languageFamily(first);
  final secondFamily = _languageFamily(second);
  return firstFamily.isNotEmpty && firstFamily == secondFamily;
}

/// The languages as Chinese and Korean labels name them, which no list of
/// names covers: 简体中文, 繁中, 中日双语.
final _cjkLabels = {
  RegExp('[中汉漢简簡繁粤粵]|[国國][语語]|普通[话話]'): 'chinese',
  RegExp('日[本文语語]'): 'japanese',
  RegExp('[韩韓]|한국'): 'korean',
  RegExp('英[文语語]'): 'english',
};

final _word = RegExp(r'\p{L}+', unicode: true);

/// The codes of the languages under the names they give themselves.
final _codeOfOwnName = {
  for (final MapEntry(key: name, value: code) in languagesMap.entries)
    ?_word.stringMatch(name.toLowerCase()): code,
};

/// The language in English, without script or region: "zh-Hans" and "中文"
/// are "chinese".
String _languageFamily(String? value) {
  final label = value?.toLowerCase() ?? '';
  for (final MapEntry(key: pattern, value: family) in _cjkLabels.entries) {
    if (pattern.hasMatch(label)) return family;
  }
  final word = _word.stringMatch(label);
  final name = _languageName(_codeOfOwnName[word] ?? word).toLowerCase();
  return _word.stringMatch(name) ?? '';
}

String _languageName(String? value) {
  final language = value?.trim() ?? '';
  if (language.isEmpty) return '';

  final normalized = language.toLowerCase();
  final iso6393Name = _iso6393LanguageNames[normalized];
  if (iso6393Name != null) return iso6393Name;

  for (final entry in languagesMapEnglish.entries) {
    if (entry.key.toLowerCase() == normalized) return entry.key;
  }

  final completeName = completeLanguageNameEnglish(language);
  return completeName == language.toUpperCase() ? language : completeName;
}
