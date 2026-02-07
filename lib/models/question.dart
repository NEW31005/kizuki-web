// lib/models/question.dart
class Question {
  final String id;             // 質問の一意ID（なければ空文字でもOK）
  final String text;           // 質問文
  final List<String> choices;  // 選択肢（自由記述なら空配列でOK）
  final int? answerIndex;      // 任意：正答や既定選択の index

  const Question({
    required this.id,
    required this.text,
    required this.choices,
    this.answerIndex,
  });

  factory Question.fromJson(Map<String, dynamic> j) => Question(
        id: (j['id'] ?? '').toString(),
        text: (j['text'] ?? '').toString(),
        choices: (j['choices'] is List)
            ? (j['choices'] as List).map((e) => e.toString()).toList()
            : const <String>[],
        answerIndex: j['answerIndex'] is int
            ? j['answerIndex'] as int
            : int.tryParse('${j['answerIndex'] ?? ''}'),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'text': text,
        'choices': choices,
        'answerIndex': answerIndex,
      };
}
