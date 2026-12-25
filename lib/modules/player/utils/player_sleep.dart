import 'package:mangayomi/utils/sleep_timer.dart';

/// Kept from one episode's page to the next.
final playerSleep = SleepTimer()..clock = () => playerClock();

/// The time of day, which a test sets.
DateTime Function() playerClock = DateTime.now;
