import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/app_links/deep_links.dart';

void main() {
  final link = Uri.parse('mangayomi://add-repo?repo_name=a');
  final start = DateTime(2000);

  test('drops the same link delivered twice at once', () {
    final debounce = LinkDebounce();
    expect(debounce.isRepeat(link, start), isFalse);
    expect(
      debounce.isRepeat(link, start.add(const Duration(seconds: 1))),
      isTrue,
    );
  });

  test('takes the same link again once the window has passed', () {
    final debounce = LinkDebounce();
    debounce.isRepeat(link, start);
    expect(
      debounce.isRepeat(link, start.add(const Duration(seconds: 5))),
      isFalse,
    );
  });

  test('takes a different link at once', () {
    final debounce = LinkDebounce();
    debounce.isRepeat(link, start);
    expect(
      debounce.isRepeat(Uri.parse('mangayomi://add-button'), start),
      isFalse,
    );
  });
}
