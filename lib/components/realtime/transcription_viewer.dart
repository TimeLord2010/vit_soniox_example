import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:vit_soniox/vit_soniox.dart';

class TranscriptionViewer extends StatefulWidget {
  const TranscriptionViewer({super.key, required this.transcriptionStream});

  final Stream<SonioxTranscription> transcriptionStream;

  @override
  State<TranscriptionViewer> createState() => _TranscriptionViewerState();
}

class _TranscriptionViewerState extends State<TranscriptionViewer> {
  static const List<Color> _speakerColors = [
    Color(0xFF1565C0),
    Color(0xFFC62828),
    Color(0xFF2E7D32),
    Color(0xFFE65100),
    Color(0xFF6A1B9A),
    Color(0xFF4E342E),
  ];

  final List<TranscriptionToken> _finalTokens = [];
  List<TranscriptionToken> _nonFinalTokens = [];
  final Map<String, Color> _speakerColorMap = {};
  late StreamSubscription<SonioxTranscription> _sub;

  Color _colorForSpeaker(String speaker) {
    return _speakerColorMap.putIfAbsent(
      speaker,
      () => _speakerColors[_speakerColorMap.length % _speakerColors.length],
    );
  }

  @override
  void initState() {
    super.initState();
    _subscribe();
  }

  @override
  void didUpdateWidget(TranscriptionViewer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.transcriptionStream != widget.transcriptionStream) {
      _unsubscribe();
      setState(() {
        _finalTokens.clear();
        _nonFinalTokens.clear();
        _speakerColorMap.clear();
      });
      _subscribe();
    }
  }

  void _subscribe() {
    _sub = widget.transcriptionStream.listen((transcription) {
      setState(() {
        _finalTokens.addAll(transcription.finalTokens);
        _nonFinalTokens = transcription.nonFinalTokens.toList();
      });
    });
  }

  void _unsubscribe() {
    _sub.cancel();
  }

  @override
  void dispose() {
    _unsubscribe();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: RichText(text: TextSpan(children: _buildSpans())),
    );
  }

  List<InlineSpan> _buildSpans() {
    final List<InlineSpan> spans = [];

    for (final token in _finalTokens) {
      if (token.isEndpoint) {
        spans.add(
          WidgetSpan(
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 4.0),
              height: 1,
              color: const Color(0xFFCCCCCC),
            ),
          ),
        );
        continue;
      }
      final color = token.speaker != null
          ? _colorForSpeaker(token.speaker!)
          : const Color(0xFF000000);
      spans.add(
        TextSpan(
          text: token.text,
          style: TextStyle(color: color),
        ),
      );
    }

    for (final token in _nonFinalTokens) {
      if (token.isEndpoint) continue;
      final baseColor = token.speaker != null
          ? _colorForSpeaker(token.speaker!)
          : const Color(0xFF000000);
      spans.add(
        TextSpan(
          text: token.text,
          style: TextStyle(color: baseColor.withAlpha(0x44)),
        ),
      );
    }

    return spans;
  }
}
