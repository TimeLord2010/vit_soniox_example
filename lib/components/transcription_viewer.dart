import 'package:flutter/widgets.dart';

class TranscriptionViewer extends StatelessWidget {
  const TranscriptionViewer({
    super.key,
    required this.finalTranscriptionStream,
    required this.nonFinalTranscriptionStream,
  });

  final Stream<String> finalTranscriptionStream;
  final Stream<String> nonFinalTranscriptionStream;

  @override
  Widget build(BuildContext context) {
    return Placeholder();
  }
}
