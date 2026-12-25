// The device's model is Apple's, on the iPhone (DeviceModel.swift).
import 'dart:async';

import 'package:flutter/services.dart';
import 'package:mangayomi/modules/book_reader/book_reader_options.dart';
import 'package:mangayomi/modules/lookup/ask_services.dart';
import 'package:mangayomi/modules/lookup/lookup_keys.dart';
import 'package:mangayomi/modules/lookup/lookup_sources.dart';

/// The one chosen, else the AI translator's typed address; empty for none.
String askServiceId(BookReaderOptions o) => o.askService.isNotEmpty
    ? o.askService
    : o.aiUrl.trim().isNotEmpty && o.aiModel.trim().isNotEmpty
    ? 'custom'
    : '';

/// Null for none and for the device's model; only the keys read so far.
AiConfig? askConfig(BookReaderOptions o, [String? id]) {
  final service = aiService(id ?? askServiceId(o));
  if (service == null) return null;
  return AiConfig(
    service,
    url: service.id == 'computer' ? o.askComputerUrl : o.aiUrl,
    model: service.id == 'custom' ? o.aiModel : o.askModels[service.id] ?? '',
    key: service.takesKey ? LookupKeys.get(LookupKeys.ask(service.id)) : '',
  );
}

/// In the order offered; [device] is [deviceModelState]'s answer.
/// A service without a key counts only once added.
List<String> askServicesReady(BookReaderOptions o, String device) => [
  if (device == 'available') deviceService,
  for (final s in aiServices)
    if (askConfig(o, s.id)!.ready &&
        (s.group != AiGroup.keyless ||
            o.askAdded.contains(s.id) ||
            o.askService == s.id))
      s.id,
];

/// OVHcloud needs no key, so it counts as set up only once added.
void useAskService(BookReaderOptions o, String id) => o
  ..askAdded = {
    ...o.askAdded,
    if (id == 'ovh' || o.askService == 'ovh') 'ovh',
  }.toList()
  ..askService = id;

const _askEvents = EventChannel('com.kodjodevf.mangayomi.lookup.ask');

void Function()? _endDeviceAnswer;

/// The channel carries one answer at a time: one still being written stops.
Stream<String> askDeviceModel({
  required String id,
  required int turns,
  required String instructions,
  required String prompt,
  required String full,
}) {
  late final StreamController<String> out;
  StreamSubscription<Object?>? events;
  void end() {
    unawaited(events?.cancel());
    out
      ..addError(const AiFailure('stopped'))
      ..close();
  }

  void done() {
    if (_endDeviceAnswer == end) _endDeviceAnswer = null;
  }

  out = StreamController<String>(
    onListen: () {
      _endDeviceAnswer?.call();
      _endDeviceAnswer = end;
      events = _askEvents
          .receiveBroadcastStream({
            'id': id,
            'turns': turns,
            'instructions': instructions,
            'prompt': prompt,
            'full': full,
          })
          .listen(
            (answer) => out.add('$answer'),
            onError: (Object e) => out.addError(
              e is PlatformException
                  ? AiFailure(e.code, detail: e.message ?? '')
                  : e,
            ),
            onDone: () {
              done();
              out.close();
            },
          );
    },
    onCancel: () {
      done();
      return events?.cancel();
    },
  );
  return out.stream;
}

/// available, off, downloading, device (it can't run it) or unsupported
/// (before iOS 26, or no iPhone).
Future<String> deviceModelState() async {
  try {
    return await lookupChannel<String>('askAvailability') ?? 'unsupported';
  } on PlatformException {
    return 'unsupported';
  }
}
