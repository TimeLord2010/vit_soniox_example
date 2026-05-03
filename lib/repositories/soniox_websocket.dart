import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:web_socket_channel/status.dart' as status;
import 'package:web_socket_channel/web_socket_channel.dart';

class SonioxWebsocket {
  final String sonioxKey;

  SonioxWebsocket({required this.sonioxKey});

  // MARK: State

  bool isConnected = false;

  bool isConnecting = false;

  final finalTranscriptionController = StreamController<String>.broadcast();

  WebSocketChannel? _channel;

  // MARK: Configuration

  /// List of languages used to help transcription, in ISO language code format.
  ///
  /// Examples: en, es, ...
  List<String> languagesHints = [];

  String model = 'stt-rt-v4';

  /// Supported formats: auto, aac, aiff, amr, asf, flac, mp3, ogg, wav, webm.
  ///
  /// Learn more on:
  /// https://soniox.com/docs/stt/rt/real-time-transcription#audio-formats
  String audioFormat = 'auto';

  void connect() async {
    if (isConnected || isConnecting) return;
    isConnecting = true;

    String url = 'wss://stt-rt.soniox.com/transcribe-websocket';
    final uri = Uri.parse(url);

    WebSocketChannel channel = _channel = WebSocketChannel.connect(uri);

    try {
      await channel.ready.timeout(Duration(seconds: 5));
      isConnected = true;

      _channel?.sink.add({
        'api_key': sonioxKey,
        'model': model,
        'audio_format': audioFormat,
      });

      channel.stream.listen((message) {
        debugPrint('---- received: $message');
        if (message case {
          'error_code': String errorCode,
          'error_message': String errorMessage,
        }) {
          debugPrint('Error $errorCode: $errorMessage');
        } else if (message case {'finished': bool finished} when finished) {
          debugPrint('Finished!');
        } else if (message case {
          'tokens': List tokens,
        } when tokens.isNotEmpty) {
          for (var token in tokens) {
            if (token case {
              'text': String text,
              'is_final': bool isFinal,
              'confidence': num confidence,
            }) {
              debugPrint('Text [$confidence] ($isFinal): $text');
            }
          }
        } else {
          debugPrint('---- Unhandled event');
        }
      });
    } on TimeoutException {
      disconnect();
    }
  }

  void disconnect() {
    isConnected = false;
    isConnecting = false;
    _channel?.sink.close(status.goingAway);
    _channel = null;
  }

  void addAudio(Uint8List data) {
    _channel?.sink.add(data);
  }
}
