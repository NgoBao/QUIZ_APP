class Question {
  final String id;
  final String question;
  final List<String> options;
  final String correctAnswer;
  final String? category;
  final String? difficulty;
  final String? explanation;

  Question({
    required this.id,
    required this.question,
    required this.options,
    required this.correctAnswer,
    this.category,
    this.difficulty,
    this.explanation,
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    final String questionText = (json['text'] ?? '').toString().trim();

    final rawAnswers = json['answers'];
    final List<String> options = [];
    String correctAnswer = '';

    if (rawAnswers is List) {
      for (final item in rawAnswers) {
        if (item is Map<String, dynamic>) {
          final answerText = (item['text'] ?? '').toString().trim();
          final isCorrect = item['isCorrect'] == true;

          if (answerText.isNotEmpty) {
            options.add(answerText);
            if (isCorrect) {
              correctAnswer = answerText;
            }
          }
        }
      }
    }

    return Question(
      id: (json['id'] ?? '').toString(),
      question: questionText,
      options: options,
      correctAnswer: correctAnswer,
      category: json['category']?.toString(),
      difficulty: json['difficulty']?.toString(),
      explanation: json['explanation']?.toString(),
    );
  }
}