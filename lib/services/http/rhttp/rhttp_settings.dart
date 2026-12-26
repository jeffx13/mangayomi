import 'package:mangayomi/src/rust/api/rhttp/client.dart' as rust;

class ClientSettings {
  const ClientSettings({
    this.timeout,
    this.connectTimeout,
    this.noProxy = false,
    this.verifyCertificates = true,
    this.dns,
  });

  /// For the whole request, connecting included.
  final Duration? timeout;
  final Duration? connectTimeout;

  /// Goes past the system's proxy too.
  final bool noProxy;

  /// False takes any certificate.
  final bool verifyCertificates;
  final DnsSettings? dns;

  ClientSettings withDns(DnsSettings dns) => ClientSettings(
    timeout: timeout,
    connectTimeout: connectTimeout,
    noProxy: noProxy,
    verifyCertificates: verifyCertificates,
    dns: dns,
  );

  /// As the native client takes them, which follows redirects itself.
  rust.ClientSettings native({required int maxRedirects}) =>
      rust.ClientSettings(
        timeout: timeout,
        connectTimeout: connectTimeout,
        noProxy: noProxy,
        maxRedirects: maxRedirects,
        verifyCertificates: verifyCertificates,
        dns: switch (dns) {
          null => null,
          StaticDnsSettings(:final addresses) => rust.dnsOfAddresses(
            addresses: addresses,
          ),
          DynamicDnsSettings(:final resolver) => rust.dnsOfResolver(
            resolver: resolver,
          ),
        },
      );
}

/// How names become addresses.
sealed class DnsSettings {
  const DnsSettings();
}

/// These hosts as given, the others by the system.
class StaticDnsSettings extends DnsSettings {
  const StaticDnsSettings(this.addresses);

  final Map<String, List<String>> addresses;
}

class DynamicDnsSettings extends DnsSettings {
  const DynamicDnsSettings(this.resolver);

  final Future<List<String>> Function(String host) resolver;
}
