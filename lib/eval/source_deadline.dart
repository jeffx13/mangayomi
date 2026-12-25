import 'dart:async';

const _answered = #sourceAnswered;

/// Told by the bridges as each of a source's requests ends: the sign that a
/// long call is still getting somewhere.
void sourceAnswered() => (Zone.current[_answered] as void Function()?)?.call();

/// Runs [work] with [onAnswer] hearing each request of a source that ends in it.
T hearingAnswers<T>(void Function() onAnswer, T Function() work) {
  final outer = Zone.current[_answered] as void Function()?;
  return runZoned(
    work,
    zoneValues: {
      _answered: () {
        outer?.call();
        onAnswer();
      },
    },
  );
}

/// [work], given up once [quiet] passes without a request of the source
/// ending. [silence] fails then, for what has to be told to stop waiting.
Future<T> untilQuiet<T>(
  Duration quiet,
  Future<T> Function(Future<Never> silence) work, {
  String? message,
}) {
  final silence = Completer<Never>();
  Timer start() => Timer(
    quiet,
    () => silence.completeError(TimeoutException(message, quiet)),
  );
  var timer = start();
  var over = false;
  return hearingAnswers(
    () {
      // A request still out when the call ended starts no new wait.
      if (over || silence.isCompleted) return;
      timer.cancel();
      timer = start();
    },
    () => Future.any([Future.sync(() => work(silence.future)), silence.future]),
  ).whenComplete(() {
    over = true;
    timer.cancel();
  });
}
