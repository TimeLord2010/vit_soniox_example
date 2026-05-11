import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:record/record.dart';

class RecorderRepository {
  final _record = AudioRecorder();

  StreamController<Uint8List> recordStreamController =
      StreamController.broadcast();

  Stream<Uint8List> get recordStream => recordStreamController.stream;

  Future<void> start() async {
    var isAllowedToRecord = await _record.hasPermission();
    if (!isAllowedToRecord) {
      return;
    }
    var devices = await _record.listInputDevices();
    debugPrint('Devices: ${devices.map((x) => x.label)}');
    var device = devices.last;
    debugPrint('Selected device: ${device.label}');
    final stream = await _record.startStream(
      RecordConfig(
        encoder: AudioEncoder.pcm16bits,
        numChannels: 1,
        sampleRate: 16000,
        device: device,
      ),
    );
    stream.pipe(recordStreamController);
  }

  Future<void> stop() async {
    await _record.stop();
  }
}
