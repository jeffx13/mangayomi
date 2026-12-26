/// `flutter_qjs` does not throw: a failure is a `JsEvalResult` with `isError` set,
/// and one ignored looks like a source that returned nothing.
library;

/// `MProvider` throws "<name> not implemented" for what a source chooses not to
/// define; only that falls back to a default.
bool isNotImplementedError(String message) =>
    message.contains('not implemented');

/// What to tell the reader: which source failed, and what it said.
String jsExtensionErrorMessage({
  required String sourceName,
  required String whileDoing,
  required String reported,
}) {
  final detail = reported.trim();
  return 'Extension "$sourceName" failed while $whileDoing'
      '${detail.isEmpty ? '' : ': $detail'}';
}
