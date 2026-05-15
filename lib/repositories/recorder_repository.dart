import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:record/record.dart';

class RecorderRepository {
  final _record = AudioRecorder();

  StreamController<Uint8List> recordStreamController =
      StreamController.broadcast();

  Stream<Uint8List> get recordStream => recordStreamController.stream;

  List<InputDevice> devices = [];
  InputDevice? selectedDevice;

  Future<void> listInputDevices() async {
    devices = await _record.listInputDevices();
    debugPrint('Found devices: ${devices.map((x) => x.label).join(',')}');
  }

  Future<void> start() async {
    var isAllowedToRecord = await _record.hasPermission();
    if (!isAllowedToRecord) {
      return;
    }
    final stream = await _record.startStream(
      RecordConfig(
        encoder: AudioEncoder.pcm16bits,
        numChannels: 1,
        sampleRate: 16000,
        device: selectedDevice,
      ),
    );
    stream.pipe(recordStreamController);
  }

  Future<void> stop() async => await _record.stop();
}
