import 'dart:async';

import 'package:mangayomi/src/rust/api/rhttp/http.dart' as rust;
import 'package:mangayomi/src/rust/lib.dart' as rust_lib;

/// A token that can be used to cancel an HTTP request.
/// This token must be passed to the request method.
class CancelToken {
  final _ref = Completer<rust_lib.CancellationToken>();

  CancelToken();

  void setRef(rust_lib.CancellationToken ref) {
    _ref.complete(ref);
  }

  /// Never completes where the token was not passed to a request.
  Future<void> cancel() async {
    // We need to wait for the ref to be set.
    await rust.cancelRequest(token: await _ref.future);
  }
}
