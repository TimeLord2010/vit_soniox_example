import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:web_socket_channel/status.dart' as status;
import 'package:web_socket_channel/web_socket_channel.dart';

class SonioxWebsocket extends ChangeNotifier {
  final String sonioxKey;

  SonioxWebsocket({required this.sonioxKey});

  // MARK: State

  bool _isConnected = false;
  bool get isConnected => _isConnected;
  set isConnected(bool value) {
    _isConnected = value;
    notifyListeners();
  }

  bool _isConnecting = false;
  bool get isConnecting => _isConnecting;
  set isConnecting(bool value) {
    _isConnecting = value;
    notifyListeners();
  }

  final _finalTranscriptionController = StreamController<String>.broadcast();
  final _nonFinaltranscriptionController = StreamController<String>.broadcast();
  final _rawMessageController = StreamController<String>.broadcast();

  /// Stream broadcasting raw JSON messages received from the WebSocket.
  Stream<String> get rawMessages => _rawMessageController.stream;

  Stream<String> get finalTranscription => _finalTranscriptionController.stream;
  Stream<String> get nonFinaltranscription {
    return _nonFinaltranscriptionController.stream;
  }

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
  String audioFormat = 'pcm_s16le';

  void connect() async {
    if (isConnected || isConnecting) return;
    isConnecting = true;

    String url = 'wss://stt-rt.soniox.com/transcribe-websocket';
    final uri = Uri.parse(url);

    WebSocketChannel channel = _channel = WebSocketChannel.connect(uri);

    try {
      await channel.ready.timeout(Duration(seconds: 5));
      isConnected = true;
      isConnecting = false;

      _send({
        'api_key': sonioxKey,
        'model': model,
        'audio_format': audioFormat,
        'sample_rate': 16000,
        'num_channels': 1,
      });

      channel.stream.listen((message) {
        _rawMessageController.add(message);

        // Decode JSON string into a map
        final decoded = jsonDecode(message);

        if (decoded case {
          'error_code': String errorCode,
          'error_message': String errorMessage,
        }) {
          debugPrint('Error $errorCode: $errorMessage');
        } else if (decoded case {'finished': bool finished} when finished) {
          debugPrint('Finished!');
        } else if (decoded case {
          'tokens': List tokens,
        } when tokens.isNotEmpty) {
          String finalChunk = '';
          String nonFinalChunk = '';

          for (var token in tokens) {
            if (token case {
              'text': String text,
              'is_final': bool isFinal,
              'confidence': num confidence,
            }) {
              debugPrint('Text [$confidence] ($isFinal): $text');
              if (isFinal) {
                finalChunk += text;
              } else {
                nonFinalChunk += text;
              }
            }
          }

          if (finalChunk.isNotEmpty) {
            _finalTranscriptionController.add(finalChunk);
          }
          if (nonFinalChunk.isNotEmpty) {
            _nonFinaltranscriptionController.add(nonFinalChunk);
          }
        } else {
          debugPrint('---- Unhandled event: $message');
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
    _finalTranscriptionController.close();
    _nonFinaltranscriptionController.close();
    _rawMessageController.close();
    _channel = null;
  }

  void addAudio(Uint8List data) {
    _channel!.sink.add(data);
  }

  void _send(Map<String, dynamic> data) {
    _channel?.sink.add(jsonEncode(data));
  }
}
