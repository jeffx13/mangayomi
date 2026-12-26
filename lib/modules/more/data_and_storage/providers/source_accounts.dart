// Accounts in the settings of sources, which a backup without a password goes
// without and a restore of it leaves alone. Works on the backup's JSON.
library;

import 'dart:convert';

import 'package:mangayomi/models/source.dart';

/// Set in a backup that goes without accounts: the source and the name of
/// each setting left out, with no source for one of the app's own.
const accountsLeftOut = 'accountsLeftOut';

/// What a setting for an account is called, once its name is split in words.
final _named = RegExp(
  r'account|\bo?auth\b|authen|authori[sz]|\bbearer\b|cookie|clearance|'
  r'credential|\be ?mail|\bjwt\b|\blog ?in|\bsign ?in\b|passwor[dt]|'
  r'passphrase|passcode|\bpass ?key\b|\b(?:pass|passwd|pwd?|psw|pin|sid)\b|'
  r'secret|\bsession|sess(?:data|id)|token|\buser ?(?:name|id)\b|\buser$|'
  r'\buid\b|\b(?:api|access|private|client|licen[cs]e|user) ?key|^key$|'
  r'\bbenutzer(?:name|kennung)?\b|\bkonto\b|'
  r'账[号户]|帐[号户]|帳[號戶]|密[码碼钥鑰]|口令|用[户戶]名|令牌|登[录錄入]|'
  r'[邮郵]箱|パスワード|ユーザー(?:名|ID)|アカウント|ログイン|トークン|'
  r'비밀번호|아이디|계정|로그인|토큰|парол|логин|аккаунт|токен|'
  r'имя пользователя|contraseña|senha|palavra-passe|usu[aá]rio|utilizador|'
  r'mot de passe|identifiant|nome utente|parola|şifre|kullanıcı ad|'
  r'kata sandi|nama pengguna|รหัสผ่าน|ชื่อผู้ใช้|पासवर्ड|كلمة (?:المرور|السر)|'
  r'اسم المستخدم|رمز عبور|نام کاربری',
  caseSensitive: false,
);

/// Each pattern begins at a sign of its own: a source may keep megabytes of
/// text, and trying every letter as a start would hold the app for minutes.
final _written = RegExp(
  r'[^\s@/]@[^\s@/]+\.[A-Za-z]|://[^/\s]*@|'
  r'://[^\s"]{1,400}?[\dA-Fa-f]{8}-(?:[\dA-Fa-f]{4}-){3}[\dA-Fa-f]{12}|'
  r'^[\w.-]+=\S+$|(?:^|["\s;])[\w.-]+=[^";\s]+;\s*[\w.-]+=|'
  r'(?<![A-Za-z\d])(?=[A-Za-z]*\d)(?=\d*[A-Za-z])[A-Za-z\d]{20,}',
);

/// The names in a web address's query, or in JSON.
final _names = RegExp(r'[?&]([^=&?\s]+)=|"([^"\\]+)"\s*:');

bool _isNamed(Object? name) =>
    name is String &&
    _named.hasMatch(
      name
          .replaceAll(RegExp(r'(?<=[a-z\d])(?=[A-Z])'), ' ')
          .replaceAll(RegExp(r'[_\-.\s]+'), ' ')
          .trim(),
    );

bool _looksSecret(String value) =>
    _written.hasMatch(value) ||
    // JSON kept as a text within JSON has its quotes escaped.
    _names
        .allMatches(value.replaceAll(r'\', ''))
        .any((m) => _isNamed(m[1] ?? m[2]));

String _typedIn(Map<String, dynamic> setting) => switch (setting) {
  {'editTextPreference': {'value': final String value}} => value.trim(),
  _ => '',
};

String _keptIn(Map<String, dynamic> stored) =>
    '${stored['value'] ?? ''}'.trim();

/// Whether [setting], a source's setting as JSON, holds text that may be an
/// account.
bool isTypedAccount(Map<String, dynamic> setting) {
  final value = _typedIn(setting);
  if (value.isEmpty) return false;
  final text = setting['editTextPreference'] as Map;
  return _isNamed(setting['key']) ||
      _isNamed(text['title']) ||
      _isNamed(text['dialogTitle']) ||
      _looksSecret(value);
}

/// Whether [stored], a text a source keeps under a name of its own, as JSON,
/// may be a sign-in.
bool isKeptSignIn(Map<String, dynamic> stored) {
  final value = _keptIn(stored);
  return value.isNotEmpty &&
      (_isNamed(stored['key']) ||
          _looksSecret('${stored['key']}') ||
          _looksSecret(value));
}

/// The parts of a backup with a row for each setting. LNReader's plugins read
/// what was typed from a copy in the second.
final _rows = [
  (name: 'extensions_preferences', textIn: _typedIn, isOne: isTypedAccount),
  (name: 'extensions_string_preferences', textIn: _keptIn, isOne: isKeptSignIn),
];

/// The app's own settings that hold an address.
const _addresses = ['cfProxyUrl', 'customDohUrl', 'androidProxyServer'];

(Object?, Object?) _at(Map<String, dynamic> row) =>
    (row['sourceId'], row['key']);

/// Takes every account out of [backup] and says so in it.
void leaveOutAccounts(Map<String, dynamic> backup) {
  final leftOut = <(Object?, Object?)>{};
  for (final part in _rows) {
    (backup[part.name] as List?)?.removeWhere((row) {
      if (!part.isOne(row) && !leftOut.contains(_at(row))) return false;
      leftOut.add(_at(row));
      return true;
    });
  }
  for (final source in backup['extensions'] as List? ?? const []) {
    // A source's code makes its headers anew from its settings. Mihon's are
    // stored alone, and made without them.
    if (source['sourceCodeLanguage'] != SourceCodeLanguage.mihon.index) {
      source['headers'] = '';
    }
    source['preferenceList'] = _retyped(source['preferenceList'], (setting) {
      if (!isTypedAccount(setting)) return null;
      leftOut.add((source['id'], setting['key']));
      return '';
    });
  }
  for (final settings in backup['settings'] as List? ?? const []) {
    for (final name in _addresses) {
      if (!_looksSecret('${settings[name] ?? ''}')) continue;
      settings[name] = '';
      leftOut.add((null, name));
    }
  }
  backup[accountsLeftOut] = [
    for (final (source, name) in leftOut)
      if (!_looksSecret('$name')) [source, name],
  ];
}

/// Has [backup], which goes without accounts, bring this device's along, out
/// of [own], the same parts as they are here. What it does say counts.
void keepOwnAccounts(
  Map<String, dynamic> backup,
  Map<String, List<Map<String, dynamic>>> own,
) {
  final leftOut = {
    for (final [source, name] in (backup[accountsLeftOut] as List).cast<List>())
      (source, name),
  };
  for (final part in _rows) {
    final rows = backup[part.name] as List?;
    if (rows == null) continue;
    // Of two rows for one setting the later counts.
    final here = {for (final row in own[part.name]!) _at(row): row}
      ..removeWhere((at, row) => !leftOut.contains(at) && !part.isOne(row));
    for (final row in rows) {
      if (part.textIn(row).isNotEmpty) here.remove(_at(row));
    }
    rows
      ..removeWhere((row) => here.containsKey(_at(row)))
      ..addAll([
        for (final row in here.values) {...row, 'id': null},
      ]);
  }
  for (final settings in backup['settings'] as List? ?? const []) {
    for (final name in _addresses) {
      if (!leftOut.contains((null, name))) continue;
      settings[name] = own['settings']!.first[name];
    }
  }
  final sources = {
    for (final source in own['extensions']!) source['id']: source,
  };
  for (final source in backup['extensions'] as List? ?? const []) {
    final here = sources[source['id']];
    if (here == null) continue;
    if ('${source['headers'] ?? ''}'.isEmpty) {
      source['headers'] = here['headers'];
    }
    final typed = <Object?, String>{};
    _retyped(here['preferenceList'], (setting) {
      final name = setting['key'];
      if (leftOut.contains((source['id'], name)) || isTypedAccount(setting)) {
        typed[name] = _typedIn(setting);
      }
      return null;
    });
    source['preferenceList'] = _retyped(
      source['preferenceList'],
      (setting) => _typedIn(setting).isEmpty ? typed[setting['key']] : null,
    );
  }
}

/// [preferenceList], the copy of their settings Mihon's and Aidoku's sources
/// carry, with the text [change] gives for a setting.
String? _retyped(
  String? preferenceList,
  String? Function(Map<String, dynamic> setting) change,
) {
  final Object? settings;
  try {
    settings = jsonDecode(preferenceList ?? '');
  } on FormatException {
    return preferenceList;
  }
  if (settings is! List) return preferenceList;
  var changed = false;
  for (final setting in settings) {
    if (setting case {'editTextPreference': final Map text}) {
      final value = change(setting as Map<String, dynamic>);
      if (value == null) continue;
      text['value'] = value;
      if (text['text'] != null) text['text'] = value;
      changed = true;
    }
  }
  return changed ? jsonEncode(settings) : preferenceList;
}
