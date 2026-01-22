class QuestionModel {
  final String id;
  final String text; // Changed from 'question' to 'text'
  final List<String> options;
  final int correctAnswerIndex;

  QuestionModel({
    required this.id, 
    required this.text, 
    required this.options,
    required this.correctAnswerIndex,
  });

  factory QuestionModel.fromJson(Map<String, dynamic> json) {
    return QuestionModel(
      id: json['id']?.toString() ?? '',
      // Map 'question' from Java/Firestore JSON to the 'text' field in Dart
      text: json['question'] ?? json['text'] ?? 'No Question Text', 
      options: List<String>.from(json['options'] ?? []),
      correctAnswerIndex: json['answer'] ?? 0,
    );
  }
}