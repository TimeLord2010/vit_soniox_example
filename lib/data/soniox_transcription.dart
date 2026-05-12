class SonioxTranscription {
  final List<TranscriptionToken> tokens;

  SonioxTranscription({required this.tokens});

  factory SonioxTranscription.fromMap(Map<String, dynamic> map) {
    List rawTokens = map['tokens'];
    var tokens = rawTokens.map((x) => TranscriptionToken.fromMap(x));
    return SonioxTranscription(tokens: tokens.toList());
  }

  Iterable<TranscriptionToken> get finalTokens {
    return tokens.where((x) => x.isFinal);
  }

  Iterable<TranscriptionToken> get nonFinalTokens {
    return tokens.where((x) => !x.isFinal);
  }

  String get finalText {
    return finalTokens.map((x) => x.text).reduce((p, x) => p + x);
  }

  String get nonFinalText {
    return nonFinalTokens.map((x) => x.text).reduce((p, x) => p + x);
  }
}

class TranscriptionToken {
  final String text;
  final bool isFinal;
  final double confidence;
  final String? speaker;

  TranscriptionToken({
    required this.text,
    required this.isFinal,
    required this.confidence,
    this.speaker,
  });

  factory TranscriptionToken.fromMap(Map<String, dynamic> map) {
    return TranscriptionToken(
      text: map['text'],
      isFinal: map['is_final'],
      confidence: (map['confidence'] as num).toDouble(),
      speaker: map['speaker'],
    );
  }
}
