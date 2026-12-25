import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:m_extension_server/m_extension_server.dart';
import 'package:mangayomi/providers/browse_state_provider.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/utils/android_proxy_address.dart';
import 'package:mangayomi/utils/platform_utils.dart';

class MExtensionServerPlatform {
  final dynamic ref;
  MExtensionServerPlatform([this.ref]);

  /// The local server's address while a typed one does not answer. It is used
  /// until the app closes and never saved over the typed one.
  static String? forThisRun;

  Future<bool> check() async {
    if (!mihonRuntimeAvailable) return false;
    try {
      final res = await http.get(Uri.parse("$_baseUrl/"));
      if (res.statusCode == 200) {
        return true;
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  Future<void> startServer() async {
    if (!mihonRuntimeAvailable) return;
    try {
      if (!await check()) {
        // Another process can take a free port while the JVM starts, and requests would
        // go to it: check the server is ours before trusting the port.
        String? localBaseUrl;
        for (var attempt = 0; attempt < 3 && localBaseUrl == null; attempt++) {
          final probe = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
          final port = probe.port;
          await probe.close();
          if (isDesktop) {
            final settings = settingsRepository.currentOrNull;
            final jrePath = settings?.jrePath;
            final serverJarPath = settings?.extensionServerPath;
            if ((jrePath?.isEmpty ?? true) ||
                (serverJarPath?.isEmpty ?? true)) {
              return;
            }
            if (!await File(jrePath!).exists() ||
                !await File(serverJarPath!).exists()) {
              return;
            }
            await MExtensionServer().startServer(
              port,
              jvmPath: jrePath,
              serverJarPath: serverJarPath,
            );
          } else {
            await MExtensionServer().startServer(port);
          }
          final candidateUrl = "http://127.0.0.1:$port";
          if (await _isOurServer(candidateUrl)) {
            localBaseUrl = candidateUrl;
          } else {
            try {
              await MExtensionServer().stopServer();
            } catch (_) {}
          }
        }
        if (localBaseUrl != null) await use(localBaseUrl);
      }
    } catch (e) {
      if (kDebugMode) {
        print(e);
      }
    }
  }

  /// Takes the local server at [address] into use.
  @visibleForTesting
  Future<void> use(String address) async {
    final saved = settingsRepository.currentOrNull?.androidProxyServer;
    if (!isLocalAndroidProxy(saved)) {
      forThisRun = address;
      ref?.invalidate(androidProxyServerStateProvider);
    } else if (ref != null) {
      ref.read(androidProxyServerStateProvider.notifier).set(address);
    } else {
      await settingsRepository.update((s) => s.androidProxyServer = address);
    }
  }

  /// Polls "/capabilities", which only our server answers, while the JVM starts.
  Future<bool> _isOurServer(String baseUrl) async {
    for (var i = 0; i < 20; i++) {
      try {
        final res = await http
            .get(Uri.parse("$baseUrl/capabilities"))
            .timeout(const Duration(milliseconds: 500));
        if (res.statusCode == 200 &&
            res.body.contains('"mangayomiMihonBridge"')) {
          return true;
        }
      } catch (_) {}
      await Future.delayed(const Duration(milliseconds: 250));
    }
    return false;
  }

  Future<void> stopServer() async {
    if (!mihonRuntimeAvailable) return;
    try {
      await MExtensionServer().stopServer();
    } catch (_) {}
  }

  String get _baseUrl => ref != null
      ? ref.read(androidProxyServerStateProvider) as String
      : (forThisRun ??
            settingsRepository.currentOrNull?.androidProxyServer ??
            "http://127.0.0.1:8080");
}
