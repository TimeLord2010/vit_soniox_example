import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:soniox_sandbox/data/soniox_transcription.dart';

class TranscriptionViewer extends StatefulWidget {
  const TranscriptionViewer({super.key, required this.transcriptionStream});

  final Stream<SonioxTranscription> transcriptionStream;

  @override
  State<TranscriptionViewer> createState() => _TranscriptionViewerState();
}

class _TranscriptionViewerState extends State<TranscriptionViewer> {
  final List<TranscriptionToken> _finalTokens = [];
  List<TranscriptionToken> _nonFinalTokens = [];
  late StreamSubscription<SonioxTranscription> _sub;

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
      });
      _subscribe();
    }
  }

  void _subscribe() {
    _sub = widget.transcriptionStream.listen((transcription) {
      setState(() {
        // Append only final tokens
        _finalTokens.addAll(transcription.finalTokens);
        // Replace non‑final tokens with the latest ones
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
    // Final tokens with line breaks
    for (final token in _finalTokens) {
      if (token.isEndpoint) {
        // Insert a visual line break for endpoint tokens without displaying the token text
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
      spans.add(
        TextSpan(
          text: token.text,
          style: const TextStyle(color: Color(0xFF000000)),
        ),
      );
    }
    // Non‑final tokens (grey, semi‑transparent)
    if (_nonFinalTokens.isNotEmpty) {
      final nonFinalText = _nonFinalTokens.map((t) => t.text).join('');
      spans.add(
        TextSpan(
          text: nonFinalText,
          style: const TextStyle(color: Color(0x44000000)),
        ),
      );
    }
    return spans;
  }
}
