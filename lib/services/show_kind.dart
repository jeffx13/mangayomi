/// What a title is, as far as its source or a site says.
enum ShowKind { film, variety, documentary, anime, series }

final _said = {
  // 科幻片 and 剧情片 are films, 纪录片 and 动画片 are not.
  ShowKind.film: RegExp(
    '电影|電影|影片|剧场版|劇場版|映画|영화|극장판|'
    r'^(?!纪录|紀錄|动画|動畫|动漫|短)\p{L}{2}片$|\b(?:movies?|films?)\b',
    unicode: true,
    caseSensitive: false,
  ),
  ShowKind.variety: RegExp(
    '综艺|綜藝|真人秀|脱口秀|脫口秀|晚会|晚會|访谈|訪談|选秀|選秀|'
    r'バラエティ|예능|\b(?:variety|reality|talk[ -]?show|game show)\b',
    caseSensitive: false,
  ),
  ShowKind.documentary: RegExp(
    r'纪录|紀錄|ドキュメンタリー|다큐|\bdocumentar(?:y|ies)\b',
    caseSensitive: false,
  ),
  ShowKind.anime: RegExp(
    r'动漫|動漫|动画|動畫|番剧|番劇|国创|少儿|儿童|アニメ|애니|'
    r'\b(?:anime|animation|cartoon|donghua)\b',
    caseSensitive: false,
  ),
  ShowKind.series: RegExp(
    r'电视剧|電視劇|连续剧|連續劇|剧集|短剧|短劇|\btv series\b|'
    // 国产剧 and 陆剧, but no genre: 喜剧, 戏剧, 歌剧.
    r'^\p{L}{0,2}[^喜悲戏歌话乐台惨京闹]剧$',
    unicode: true,
    caseSensitive: false,
  ),
};

/// The first kind, in the order of [ShowKind], that one of [words] names: a
/// title's genres, or a site's category. "动画/电影" is a film.
ShowKind? showKindOf(Iterable<String> words) {
  for (final MapEntry(key: kind, value: said) in _said.entries) {
    if (words.any((word) => said.hasMatch(word.trim()))) return kind;
  }
  return null;
}
