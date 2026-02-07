/// 1 件ぶんの診断結果（履歴）モデル
class HistoryEntry {
  final int score;
  final String level;
  final DateTime date; // ← date という名前で統一
  final String testType;
  final int total;

  const HistoryEntry({
    required this.score,
    required this.level,
    required this.date,
    required this.testType,
    required this.total,
  });

  // 既存：fromMap / toMap はそのまま活かす
  factory HistoryEntry.fromMap(Map<String, dynamic> map) => HistoryEntry(
        score: _asInt(map['score']),
        level: (map['level'] ?? '').toString(),
        date: _asDate(map['date']),
        testType: (map['testType'] ?? '').toString(),
        total: _asInt(map['total']),
      );

  Map<String, dynamic> toMap() => {
        'score': score,
        'level': level,
        'date': date.toIso8601String(),
        'testType': testType,
        'total': total,
      };

  // ★ 追加：history_store 側の期待に合わせた互換ラッパー
  factory HistoryEntry.fromJson(Map<String, dynamic> json) => HistoryEntry.fromMap(json);

  Map<String, dynamic> toJson() => toMap();
}

/// 別名で呼びたいときは QuizResult でも OK
typedef QuizResult = HistoryEntry;

/* ── ちょい堅牢なパーサ補助（数字/文字どちらでも受ける） ── */
int _asInt(Object? v) {
  if (v is int) return v;
  if (v is String) return int.tryParse(v) ?? 0;
  return 0;
}

DateTime _asDate(Object? v) {
  if (v is DateTime) return v;
  if (v is String) {
    final parsed = DateTime.tryParse(v);
    if (parsed != null) return parsed;
  }
  return DateTime.now();
}
