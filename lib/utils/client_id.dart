import 'dart:math';

import 'package:mangayomi/repositories/changed_part_repository.dart';

/// A row's id is made once, never again; within 2^52, rows made apart hardly
/// collide and the value survives JSON.
final _random = Random.secure();

const _maxClientId = 0xFFFFFFFFFFFFF; // 2^52 - 1

int generateClientId() {
  // Random.secure() only hands out 32 bits at a time, so two calls are
  // combined to fill the wider range instead of wasting the extra headroom.
  final high = _random.nextInt(1 << 32);
  final low = _random.nextInt(1 << 32);
  final combined = (high << 32) | low;
  // & keeps this positive and within _maxClientId regardless of how the
  // bits landed above.
  final value = combined & _maxClientId;
  // 0 is reserved as "not yet assigned" throughout the sync code, so never hand it out.
  return value == 0 ? 1 : value;
}

/// Cheap to call often: `clientId` is indexed.
Future<void> backfillMissingClientIds() =>
    changedPartRepository.backfillMissingClientIds(generateClientId);
