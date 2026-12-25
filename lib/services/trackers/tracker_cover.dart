/// Cover URL for a Trakt list entry: fanart before poster, looked up on the
/// entry itself and then on its [nested] movie or show.
String traktCoverUrl(Map<dynamic, dynamic> entry, String? nested) {
  for (final kind in const ['fanart', 'poster']) {
    for (final holder in [entry, entry[nested]]) {
      final images = holder is Map ? holder['images'] : null;
      final list = images is Map ? images[kind] : null;
      if (list is List && list.isNotEmpty) {
        final url = '${list.first}';
        return url.startsWith('http') ? url : 'https://$url';
      }
    }
  }
  return '';
}

/// Simkl serves artwork from simkl.in under the id its API returns.
String simklFanartUrl(Object id) => 'https://simkl.in/fanart/${id}_medium.jpg';

String simklPosterUrl(Object id, {String ext = 'webp'}) =>
    'https://simkl.in/posters/${id}_m.$ext';
