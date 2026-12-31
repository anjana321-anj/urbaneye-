/// US-38 / US-53: what the on-device AI suggests for a photo.
class AiSuggestion {
  final String? category; // US-53 category key
  final String? subCategory; // US-38 e.g. "Pothole"
  final String? severity; // US-38 Minor / Major / Dangerous
  final double confidence; // 0..1
  final bool fromTrainedModel; // false = basic on-device labels
  final List<String> labels; // what the model saw (for the user)
  final Duration took;

  const AiSuggestion({
    this.category,
    this.subCategory,
    this.severity,
    required this.confidence,
    required this.fromTrainedModel,
    this.labels = const [],
    required this.took,
  });

  bool get hasResult => category != null || subCategory != null;

  int get percent => (confidence * 100).round();
}
