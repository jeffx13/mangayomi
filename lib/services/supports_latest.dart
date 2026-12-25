import 'dart:async';

import 'package:mangayomi/eval/lib.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/repositories/source_repository.dart';
import 'package:mangayomi/services/source_code_errors.dart';
import 'package:mangayomi/providers/browse_state_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
part 'supports_latest.g.dart';

@riverpod
bool supportsLatest(Ref ref, {required Source source}) {
  final androidProxy = ref.read(androidProxyServerStateProvider);
  // Code that will not run has no Latest to offer; the source's home still
  // opens, rather than showing an error where its tabs go.
  try {
    final supported = getCachedExtensionService(
      source,
      androidProxy,
    ).supportsLatest;
    // A script tells only when run, so Browse's list learns it here, and
    // again after its code was edited or updated.
    final script = const {
      SourceCodeLanguage.dart,
      SourceCodeLanguage.javascript,
    }.contains(source.sourceCodeLanguage);
    if (script && supported == (source.supportLatest == false)) {
      // On the object too, which a later save would write back.
      source.supportLatest = supported ? null : false;
      if (source.id case final id?) {
        unawaited(sourceRepository.saveSupportLatest(id, source.supportLatest));
      }
    }
    return supported;
  } catch (e, stack) {
    SourceCodeErrors.report(source, 'Latest', e, stack);
    return false;
  }
}
