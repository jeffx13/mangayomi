/// The proxy address as the Mihon calls need it: a scheme, no trailing slash,
/// and port 8080 on a bare localhost or IPv4 host. Empty stays empty.
String normalizeAndroidProxyAddress(String raw) {
  var address = raw.trim();
  while (address.endsWith('/')) {
    address = address.substring(0, address.length - 1);
  }
  if (address.isEmpty) return '';
  if (!address.startsWith('http')) address = 'http://$address';
  final uri = Uri.tryParse(address);
  if (uri != null &&
      !uri.hasPort &&
      (uri.host == 'localhost' || _ipv4.hasMatch(uri.host))) {
    return uri.replace(port: 8080).toString();
  }
  return address;
}

/// Whether [address] is none or this device's own, as the local server's is,
/// and not one a person typed for another.
bool isLocalAndroidProxy(String? address) {
  final normalized = normalizeAndroidProxyAddress(address ?? '');
  return normalized.isEmpty ||
      const {
        '127.0.0.1',
        'localhost',
        '::1',
      }.contains(Uri.tryParse(normalized)?.host);
}

/// Whether [raw] names a host once normalized; an empty address is unset.
bool isValidAndroidProxyAddress(String raw) {
  final address = normalizeAndroidProxyAddress(raw);
  return address.isEmpty || (Uri.tryParse(address)?.host.isNotEmpty ?? false);
}

final _ipv4 = RegExp(
  r'^((25[0-5]|(2[0-4]|1[0-9]|[1-9]|)[0-9])(\.(?!$)|$)){4}$',
);
