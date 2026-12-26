import 'package:flutter_qjs/flutter_qjs.dart';
import 'package:mangayomi/eval/source_deadline.dart';

/// A QuickJS engine with limits that end a loop holding the app's thread. A
/// [stackSize] past the thread's 1 MB (iPhone) crashes on endless recursion.
JavascriptRuntime newJsRuntime({int stackSize = 1024 * 1024}) =>
    QuickJsRuntime2(
      stackSize: stackSize,
      timeout: 20000,
      memoryLimit: 512 * 1024 * 1024,
    )..enableHandlePromises();

/// Evaluates [code], an async call, and waits for what it returns until the
/// source's site has been [quiet] for that long.
Future<JsEvalResult> callSource(
  JavascriptRuntime runtime,
  String code, {
  required Duration quiet,
  required void Function(JsEvalResult evaluated) check,
}) => untilQuiet(quiet, (silence) async {
  final evaluated = await runtime.evaluateAsync(code);
  check(evaluated);
  final promised = evaluated.rawResult;
  // handlePromise runs the engine's jobs until what it is given completes.
  return runtime.handlePromise(
    promised is Future
        ? JsEvalResult(evaluated.stringResult, Future.any([promised, silence]))
        : evaluated,
  );
});
