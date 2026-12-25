import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/eval/model/m_bridge.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/eval/model/m_pages.dart';

void main() {
  group('parseStatus', () {
    final list = [
      {'Ongoing': 0, 'Completed': 1},
    ];

    test('matches a listed status', () {
      expect(MBridge.parseStatus(' completed ', list), Status.completed);
    });

    test('an empty status is unknown', () {
      expect(MBridge.parseStatus('', list), Status.unknown);
      expect(MBridge.parseStatus('  ', list), Status.unknown);
    });
  });

  group('crypto failures', () {
    test('a bad key or ciphertext throws instead of echoing the input', () {
      expect(
        () => MBridge.decryptAESGCM('AAAA', '00', '00', ''),
        throwsFormatException,
      );
      expect(
        () => MBridge.cryptoHandler('not base64!', 'iv', 'key', false),
        throwsFormatException,
      );
    });
  });

  test('a page without hasNextPage is the last one', () {
    expect(MPages.fromJson({'list': []}).hasNextPage, isFalse);
    expect(
      MPages.fromJson({'list': [], 'hasNextPage': true}).hasNextPage,
      isTrue,
    );
  });
}
