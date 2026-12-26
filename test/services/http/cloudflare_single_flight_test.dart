import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/services/http/cloudflare_challenge.dart';

void main() {
  test('concurrent challenges for one host share one solve', () async {
    var solves = 0;
    final gate = Completer<bool>();
    Future<bool> solve() {
      solves++;
      return gate.future;
    }

    final a = ResolveCloudFlareChallenge.solveOncePerHost('a.example', solve);
    final b = ResolveCloudFlareChallenge.solveOncePerHost('a.example', solve);
    final other = ResolveCloudFlareChallenge.solveOncePerHost(
      'b.example',
      () async => false,
    );
    gate.complete(true);

    expect(await a, isTrue);
    expect(await b, isTrue);
    expect(await other, isFalse);
    expect(solves, 1);
  });

  test('a finished solve does not block the next challenge', () async {
    var solves = 0;
    Future<bool> solve() async => ++solves > 0;
    await ResolveCloudFlareChallenge.solveOncePerHost('c.example', solve);
    await ResolveCloudFlareChallenge.solveOncePerHost('c.example', solve);
    expect(solves, 2);
  });
}
