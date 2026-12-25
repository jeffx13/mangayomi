final _languageCode = RegExp(r'^[A-Za-z]{2,3}$');

/// The entries of a comma-separated language list that are not 2 or 3 letters.
List<String> malformedLanguageCodes(String text) => [
  for (final code in text.split(','))
    if (code.trim().isNotEmpty && !_languageCode.hasMatch(code.trim()))
      code.trim(),
];
