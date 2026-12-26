import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/utils/error_toast.dart';

/// Records every provider failure, which otherwise reaches no error handler.
base class ProviderErrorObserver extends ProviderObserver {
  @override
  void providerDidFail(
    ProviderObserverContext context,
    Object error,
    StackTrace stackTrace,
  ) {
    final provider = context.provider;
    recordError(
      error,
      stack: stackTrace,
      source: 'provider:${provider.name ?? provider.runtimeType}',
    );
  }
}
