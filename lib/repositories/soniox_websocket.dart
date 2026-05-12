import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:soniox_sandbox/data/error_model.dart';
import 'package:soniox_sandbox/data/soniox_session_config.dart';
import 'package:soniox_sandbox/data/soniox_transcription.dart';
import 'package:web_socket_channel/status.dart' as status;
import 'package:web_socket_channel/web_socket_channel.dart';

class SonioxWebsocket extends ChangeNotifier {
  final SonioxSessionConfig config;

  SonioxWebsocket(this.config);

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
  final _errorController = StreamController<SonioxError>.broadcast();

  /// Stream broadcasting SonioxError objects emitted by the server.
  Stream<SonioxError> get errors => _errorController.stream;

  /// Stream broadcasting raw JSON messages received from the WebSocket.
  Stream<String> get rawMessages => _rawMessageController.stream;

  Stream<String> get finalTranscription => _finalTranscriptionController.stream;
  Stream<String> get nonFinaltranscription {
    return _nonFinaltranscriptionController.stream;
  }

  WebSocketChannel? _channel;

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

      _send(config.toMap);

      channel.stream.listen((message) {
        _rawMessageController.add(message);

        // Decode JSON string into a map
        final decoded = jsonDecode(message);

        if (decoded case {
          'error_code': String errorCode,
          'error_message': String errorMessage,
        }) {
          final error = SonioxError(
            code: int.tryParse(errorCode) ?? 0,
            message: errorMessage,
          );
          _errorController.add(error);
        } else if (decoded case {
          'tokens': List tokens,
        } when tokens.isNotEmpty) {
          var parsedTokens = tokens.map((x) => TranscriptionToken.fromMap(x));
          var transcription = SonioxTranscription(
            tokens: parsedTokens.toList(),
          );
          String finalText = transcription.finalText;
          String nonFinalText = transcription.nonFinalText;

          if (finalText.isNotEmpty) {
            _finalTranscriptionController.add(finalText);
          }
          if (nonFinalText.isNotEmpty) {
            _nonFinaltranscriptionController.add(nonFinalText);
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
    _errorController.close();
    _channel = null;
  }

  void addAudio(Uint8List data) {
    _channel!.sink.add(data);
  }

  void _send(Map<String, dynamic> data) {
    _channel?.sink.add(jsonEncode(data));
  }
}
