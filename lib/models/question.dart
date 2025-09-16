class Question {
  final String id;
  final String courseId;
  final String text;
  final List<String> answers;
  final int correct;

  const Question({
    required this.id,
    required this.courseId,
    required this.text,
    required this.answers,
    required this.correct,
  });

  factory Question.fromMap(Map<String, dynamic> m) => Question(
        id: m['id'] as String,
        courseId: m['courseId'] as String,
        text: m['text'] as String,
        answers: (m['answers'] as List).cast<String>(),
        correct: (m['correct'] as num).toInt(),
      );

  Map<String, dynamic> toMap() => {
    'courseId': courseId,
    'text': text,
    'answers': answers,
    'correct': correct,
  };
}
