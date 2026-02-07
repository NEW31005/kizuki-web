import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/history_entry.dart';

class SharedPreferencesHelper {
  static const _resultsKey = 'quiz_results';

  /// 新しい結果を先頭に追加して保存
  static Future<void> addResult({
    required String testType,
    required int score,
    required int total,
    required String level,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final List<QuizResult> list = await getResults();
    list.insert(
      0,
      QuizResult(
        testType: testType,
        score: score,
        total: total,
        level: level,
        date: DateTime.now(),
      ),
    );
    final encoded = list.map((e) => jsonEncode(e.toMap())).toList(growable: false);
    await prefs.setStringList(_resultsKey, encoded);
  }

  /// 保存済みのすべての結果を取得
  static Future<List<QuizResult>> getResults() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_resultsKey);
    if (raw == null) return [];
    return raw
        .map((s) => QuizResult.fromMap(jsonDecode(s) as Map<String, dynamic>))
        .toList();
  }

  /// テスト用：全消去
  static Future<void> clearResults() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_resultsKey);
  }
}
