import 'dart:async';

import 'package:flutter/widgets.dart';

class TranscriptionViewer extends StatefulWidget {
  const TranscriptionViewer({
    super.key,
    required this.finalTranscriptionStream,
    required this.nonFinalTranscriptionStream,
  });

  final Stream<String> finalTranscriptionStream;
  final Stream<String> nonFinalTranscriptionStream;

  @override
  State<TranscriptionViewer> createState() => _TranscriptionViewerState();
}

class _TranscriptionViewerState extends State<TranscriptionViewer> {
  String _finalText = '';
  String _nonFinalText = '';
  late StreamSubscription<String> _finalSub;
  late StreamSubscription<String> _nonFinalSub;

  @override
  void initState() {
    super.initState();
    _subscribe();
  }

  @override
  void didUpdateWidget(TranscriptionViewer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.finalTranscriptionStream != widget.finalTranscriptionStream ||
        oldWidget.nonFinalTranscriptionStream !=
            widget.nonFinalTranscriptionStream) {
      _unsubscribe();
      setState(() {
        _finalText = '';
        _nonFinalText = '';
      });
      _subscribe();
    }
  }

  void _subscribe() {
    _finalSub = widget.finalTranscriptionStream.listen((text) {
      setState(() {
        _finalText += text;
        _nonFinalText = '';
      });
    });
    _nonFinalSub = widget.nonFinalTranscriptionStream.listen((text) {
      setState(() => _nonFinalText = text);
    });
  }

  void _unsubscribe() {
    _finalSub.cancel();
    _nonFinalSub.cancel();
  }

  @override
  void dispose() {
    _unsubscribe();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: _finalText,
            style: const TextStyle(color: Color(0xFF000000)),
          ),
          TextSpan(
            text: _nonFinalText,
            style: const TextStyle(color: Color(0x44000000)),
          ),
        ],
      ),
    );
  }
}
