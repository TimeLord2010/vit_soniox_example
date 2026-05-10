import 'dart:async';
import 'dart:typed_data';

import 'package:record/record.dart';

class RecorderRepository {
  final record = AudioRecorder();

  StreamController<Uint8List> recordStreamController =
      StreamController.broadcast();

  Stream<Uint8List> get recordStream => recordStreamController.stream;

  Future<void> start() async {
    var isAllowedToRecord = await record.hasPermission();
    if (!isAllowedToRecord) {
      return;
    }
    final stream = await record.startStream(
      const RecordConfig(encoder: AudioEncoder.pcm16bits),
    );
    stream.pipe(recordStreamController);
  }

  Future<void> stop() async {
    await record.stop();
  }
}
