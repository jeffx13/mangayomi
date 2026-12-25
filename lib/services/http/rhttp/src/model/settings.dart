import 'package:mangayomi/src/rust/api/rhttp/client.dart' as rust_client;

const _keepDuration = Duration(microseconds: -9999);
const _keepProxySettings = ProxySettings.noProxy();
const _keepDnsSettings = DnsSettings.static();
const _keepTlsSettings = TlsSettings();
const _keepTimeoutSettings = TimeoutSettings();

class ClientSettings {
  /// The timeout for the request including time to establish a connection.
  final Duration? timeout;

  /// Timeout and keep alive settings.
  final TimeoutSettings? timeoutSettings;

  /// Proxy settings.
  final ProxySettings? proxySettings;

  /// TLS settings.
  final TlsSettings? tlsSettings;

  /// DNS settings and resolver overrides.
  final DnsSettings? dnsSettings;

  const ClientSettings({
    this.timeout,
    this.timeoutSettings,
    this.proxySettings,
    this.tlsSettings,
    this.dnsSettings,
  });

  ClientSettings copyWith({
    Duration? timeout = _keepDuration,
    TimeoutSettings? timeoutSettings = _keepTimeoutSettings,
    ProxySettings? proxySettings = _keepProxySettings,
    TlsSettings? tlsSettings = _keepTlsSettings,
    DnsSettings? dnsSettings = _keepDnsSettings,
  }) {
    return ClientSettings(
      timeout: identical(timeout, _keepDuration) ? this.timeout : timeout,
      timeoutSettings: identical(timeoutSettings, _keepTimeoutSettings)
          ? this.timeoutSettings
          : timeoutSettings,
      proxySettings: identical(proxySettings, _keepProxySettings)
          ? this.proxySettings
          : proxySettings,
      tlsSettings: identical(tlsSettings, _keepTlsSettings)
          ? this.tlsSettings
          : tlsSettings,
      dnsSettings: identical(dnsSettings, _keepDnsSettings)
          ? this.dnsSettings
          : dnsSettings,
    );
  }
}

sealed class ProxySettings {
  const ProxySettings();

  /// Disables any proxy settings including system settings.
  const factory ProxySettings.noProxy() = NoProxy._;
}

class NoProxy extends ProxySettings {
  const NoProxy._();
}

/// TLS settings for the client.
/// Used to configure HTTPS connections.
class TlsSettings {
  /// False accepts any certificate, which is only for testing.
  final bool verifyCertificates;

  const TlsSettings({this.verifyCertificates = true});
}

/// General timeout settings for the client.
class TimeoutSettings {
  /// The timeout for the request including time to establish a connection.
  final Duration? timeout;

  /// The timeout for establishing a connection.
  /// See [timeout] for the total timeout.
  final Duration? connectTimeout;

  /// Keep alive idle timeout. If not set, keep alive is disabled.
  final Duration? keepAliveTimeout;

  /// Keep alive ping interval.
  /// Only valid if keepAliveTimeout is set and HTTP/2 is used.
  final Duration keepAlivePing;

  const TimeoutSettings({
    this.timeout,
    this.connectTimeout,
    this.keepAliveTimeout,
    this.keepAlivePing = const Duration(seconds: 30),
  });

  TimeoutSettings copyWith({
    Duration? timeout,
    Duration? connectTimeout,
    Duration? keepAliveTimeout,
    Duration? keepAlivePing,
  }) {
    return TimeoutSettings(
      timeout: timeout ?? this.timeout,
      connectTimeout: connectTimeout ?? this.connectTimeout,
      keepAliveTimeout: keepAliveTimeout ?? this.keepAliveTimeout,
      keepAlivePing: keepAlivePing ?? this.keepAlivePing,
    );
  }
}

sealed class DnsSettings {
  const DnsSettings();

  /// Static DNS settings and resolver overrides
  /// for simple use cases.
  const factory DnsSettings.static({
    Map<String, List<String>> overrides,
    String? fallback,
  }) = StaticDnsSettings._;

  /// Dynamic DNS settings and resolver for more complex use cases.
  const factory DnsSettings.dynamic({
    required Future<List<String>> Function(String host) resolver,
  }) = DynamicDnsSettings._;
}

/// Static DNS settings and resolver overrides.
class StaticDnsSettings extends DnsSettings {
  /// Overrides the DNS resolver for specific hosts.
  /// The key is the host and the value is a list of IP addresses.
  final Map<String, List<String>> overrides;

  /// If set, the client will use this IP address for
  /// all requests that don't match any override.
  final String? fallback;

  const StaticDnsSettings._({this.overrides = const {}, this.fallback});
}

/// Dynamic DNS settings and resolver.
class DynamicDnsSettings extends DnsSettings {
  /// The function to resolve the IP address for a host.
  final Future<List<String>> Function(String host) resolver;

  const DynamicDnsSettings._({required this.resolver});
}

extension ClientSettingsExt on ClientSettings {
  // Rust only knows the total timeout inside its timeout settings.
  TimeoutSettings? get _effectiveTimeoutSettings {
    final total = timeout;
    if (total == null || timeoutSettings?.timeout != null) {
      return timeoutSettings;
    }
    return (timeoutSettings ?? const TimeoutSettings()).copyWith(
      timeout: total,
    );
  }

  rust_client.ClientSettings toRustType() {
    return rust_client.ClientSettings(
      timeoutSettings: _effectiveTimeoutSettings?._toRustType(),
      // A status is the caller's to read, as `package:http` has it.
      throwOnStatusCode: false,
      proxySettings: proxySettings?._toRustType(),
      tlsSettings: tlsSettings?._toRustType(),
      dnsSettings: dnsSettings?._toRustType(),
    );
  }
}

extension on ProxySettings {
  rust_client.ProxySettings _toRustType() {
    return switch (this) {
      NoProxy() => const rust_client.ProxySettings.noProxy(),
    };
  }
}

extension on TimeoutSettings {
  rust_client.TimeoutSettings _toRustType() {
    return rust_client.TimeoutSettings(
      timeout: timeout,
      connectTimeout: connectTimeout,
      keepAliveTimeout: keepAliveTimeout,
      keepAlivePing: keepAlivePing,
    );
  }
}

extension on TlsSettings {
  rust_client.TlsSettings _toRustType() {
    return rust_client.TlsSettings(
      trustRootCertificates: true,
      trustedRootCertificates: const [],
      verifyCertificates: verifyCertificates,
    );
  }
}

extension on DnsSettings {
  rust_client.DnsSettings _toRustType() {
    return switch (this) {
      StaticDnsSettings s => rust_client.createStaticResolverSync(
        settings: rust_client.StaticDnsSettings(
          overrides: s.overrides,
          fallback: s.fallback,
        ),
      ),
      DynamicDnsSettings d => rust_client.createDynamicResolverSync(
        resolver: d.resolver,
      ),
    };
  }
}
