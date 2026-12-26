import 'dart:io';

/// Whether two hosts are one owner's: example.co.uk and www.example.co.uk, not
/// two names under co.uk or github.io.
bool sameSite(String a, String b) => a.isNotEmpty && _siteOf(a) == _siteOf(b);

/// Endings under which the names belong to different people.
const _shared = {'github.io', 'blogspot.com', 'pages.dev', 'workers.dev'};

/// What stands before a country's two letters and is nobody's own.
const _generic = {'ac', 'co', 'com', 'edu', 'gov', 'net', 'ne', 'or', 'org'};

String _siteOf(String host) {
  final labels = host.toLowerCase().split('.');
  if (labels.length <= 2 || InternetAddress.tryParse(host) != null) {
    return host.toLowerCase();
  }
  final ending = labels.sublist(labels.length - 2);
  final wide =
      _shared.contains(ending.join('.')) ||
      ending[1].length == 2 && _generic.contains(ending[0]);
  return labels.sublist(labels.length - (wide ? 3 : 2)).join('.');
}
