import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/source_accounts.dart';

Map<String, dynamic> _typed(String key, String value, {String title = ''}) => {
  'sourceId': 1,
  'key': key,
  'editTextPreference': {'title': title, 'value': value, 'text': value},
};

Map<String, dynamic> _kept(String key, String value) => {
  'sourceId': 1,
  'key': key,
  'value': value,
};

List<Object?> _names(Map<String, dynamic> backup, String part) => [
  for (final row in backup[part] as List) row['key'],
];

void main() {
  test('an account is told by its name or by its value', () {
    for (final setting in [
      _typed('password', '1234'),
      _typed('userName', 'reader'),
      _typed('account_uid', '99'),
      _typed('pref_1', 'geheim', title: '密码'),
      _typed('pref_2', 'geheim', title: 'Mot de passe'),
      _typed('field', 'me@example.com'),
      _typed('header', 'a=1; SESSDATA=2'),
      _typed('proxy', 'http://me:geheim@10.0.0.2:8080'),
      _typed('relay_url', 'https://relay.example/?api_key=geheim'),
      _typed('x', 'eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiIxMjM0NTY3ODkwIn0'),
      _typed(
        'address',
        'https://k.example/opds/aca1c50d-7e08-4f37-b356-aecd6bf69b72',
      ),
      _typed('one_cookie', 'PHPSESSID=abc'),
      _typed('jellyfin_user', 'me'),
      _typed('access_key', 'abc'),
      _typed('loginname', 'me'),
      _typed('a', 'b', title: 'Benutzer'),
      _typed('a', 'b', title: '密钥'),
    ]) {
      expect(isTypedAccount(setting), isTrue, reason: '$setting');
    }
  });

  test('what else people type stays', () {
    for (final setting in [
      _typed('password', ''),
      _typed('override_base_url', 'https://mirror.example/manga'),
      _typed('cdn_host', 'upos-sz-mirror08c.bilivideo.com'),
      _typed('custom_user_agent', 'Mozilla/5.0 (Linux; Android 14) Safari/537'),
      _typed('blocked_groups', '5fed0576-8b94-4f9a-b6a7-08eecd69800d, b1'),
      _typed('page_size', '40'),
      _typed('author_filter', 'Tsuchinoko, Hetare'),
      _typed('eigene_adresse', 'https://a.example', title: 'Benutzerdefiniert'),
      _typed('bypassCatalogIndex', 'design in use'),
      _typed('mirror', 'https://a.example/a-very-long-name-of-a-page-2024'),
      {
        'sourceId': 1,
        'key': 'stay_signed_in',
        'switchPreferenceCompat': {'value': true},
      },
    ]) {
      expect(isTypedAccount(setting), isFalse, reason: '$setting');
    }
    expect(isKeptSignIn(_kept('search_path', '/s')), isFalse);
    expect(isKeptSignIn(_kept('cdn', 'https://a.example/b@1.2.3/c')), isFalse);
    expect(isKeptSignIn(_kept('web', '{"token":"a"}')), isTrue);
    expect(isKeptSignIn(_kept('web', r'{"v":"{\"token\":\"a\"}"}')), isTrue);
  });

  test('a long text is told in a moment', () {
    final watch = Stopwatch()..start();
    for (final part in ['ab_', '[12],', 'a=1&', 'x.y-', '@a', '://a']) {
      isKeptSignIn(_kept('cache', part * (200000 ~/ part.length)));
    }
    expect(watch.elapsed, lessThan(const Duration(seconds: 10)));
  });

  test('a backup without a password goes without them, and says so', () {
    final backup = <String, dynamic>{
      'extensions_preferences': [
        _typed('email', 'me@example.com'),
        _typed('nick', 'reader', title: 'Password'),
        _typed('page_size', '40'),
      ],
      'extensions_string_preferences': [
        _kept('nick', 'reader'),
        _kept('session of me@example.com', 'x'),
        _kept('search_path', '/s'),
      ],
      'extensions': [
        {
          'id': 1,
          'sourceCodeLanguage': SourceCodeLanguage.javascript.index,
          'headers': '{"Cookie":"a=1; b=2"}',
          'preferenceList': jsonEncode([
            _typed('email', 'me@example.com'),
            _typed('page_size', '40'),
          ]),
        },
        {
          'id': 2,
          'sourceCodeLanguage': SourceCodeLanguage.mihon.index,
          'headers': '{"Referer":"https://a.example/"}',
          'preferenceList': null,
        },
        // Nothing the app writes, and no reason to fail.
        for (final odd in ['', 'null', '{}', '["a"]', 'not JSON'])
          {'id': 3, 'preferenceList': odd},
      ],
      'settings': [
        {
          'cfProxyUrl': 'https://me:geheim@relay.example',
          'customDohUrl': 'https://dns.example/dns-query',
        },
      ],
    };
    leaveOutAccounts(backup);
    expect(jsonEncode(backup), isNot(contains('me@example.com')));
    expect(jsonEncode(backup), isNot(contains('b=2')));
    expect(backup[accountsLeftOut], [
      [1, 'email'],
      [1, 'nick'],
      [null, 'cfProxyUrl'],
    ]);
    expect(backup['settings'].single, {
      'cfProxyUrl': '',
      'customDohUrl': 'https://dns.example/dns-query',
    });
    expect(_names(backup, 'extensions_preferences'), ['page_size']);
    expect(_names(backup, 'extensions_string_preferences'), [
      'search_path',
    ], reason: "a plugin's copy of what was typed goes with it");
    expect(backup['extensions'][0]['preferenceList'], contains('40'));
    expect(backup['extensions'][1]['headers'], contains('Referer'));
    expect(
      [
        for (final odd in (backup['extensions'] as List).skip(2))
          odd['preferenceList'],
      ],
      ['', 'null', '{}', '["a"]', 'not JSON'],
    );
  });

  group('restored in place of what is here, a backup without them', () {
    Map<String, dynamic> backup() => {
      'extensions_preferences': [
        _typed('page_size', '40'),
        _typed('password', ''),
        _typed('token', 'theirs'),
      ],
      'extensions_string_preferences': <dynamic>[],
      'extensions': [
        {
          'id': 1,
          'headers': '',
          'preferenceList': jsonEncode([
            _typed('server', ''),
            _typed('password', ''),
            _typed('page_size', '40'),
          ]),
        },
      ],
      'settings': [
        {'cfProxyUrl': '', 'customDohUrl': 'https://dns.example/theirs'},
      ],
      accountsLeftOut: [
        [1, 'server'],
        [null, 'cfProxyUrl'],
      ],
    };

    Map<String, String> after(
      List<Map<String, dynamic>> typed, {
      List<Map<String, dynamic>>? list,
    }) {
      // As a backup is read.
      final restored = jsonDecode(jsonEncode(backup())) as Map<String, dynamic>;
      keepOwnAccounts(restored, {
        'extensions_preferences': [
          for (final (i, setting) in typed.indexed) {...setting, 'id': i},
        ],
        'extensions_string_preferences': [_kept('session', 'mine')],
        'extensions': [
          {'id': 1, 'preferenceList': jsonEncode(list ?? typed)},
        ],
        'settings': [
          {
            'cfProxyUrl': 'https://me:geheim@relay.example',
            'customDohUrl': 'https://dns.example/mine',
          },
        ],
      });
      expect(restored['settings'].single, {
        'cfProxyUrl': 'https://me:geheim@relay.example',
        'customDohUrl': 'https://dns.example/theirs',
      });
      expect(_names(restored, 'extensions_string_preferences'), ['session']);
      final rows = restored['extensions_preferences'] as List;
      final carried = jsonDecode(restored['extensions'][0]['preferenceList']);
      String values(List rows) => [
        for (final row in rows)
          "${row['key']}=${row['editTextPreference']['value']}",
      ].join(' ');
      return {'rows': values(rows), 'list': values(carried)};
    }

    test('leaves the accounts here alone', () {
      expect(
        after([
          _typed('password', 'mine'),
          _typed('token', 'mine'),
          _typed('page_size', '10'),
          // An address with a sign-in when the backup was made.
          _typed('server', 'http://nas'),
        ]),
        {
          'rows': 'page_size=40 token=theirs password=mine server=http://nas',
          'list': 'server=http://nas password=mine page_size=40',
        },
      );
    });

    test('brings no account back that was cleared here', () {
      expect(
        after(
          [_typed('password', 'old'), _typed('password', '')],
          list: [_typed('password', '')],
        ),
        {
          'rows': 'page_size=40 password= token=theirs',
          'list': 'server= password= page_size=40',
        },
      );
    });
  });
}
