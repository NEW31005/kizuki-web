// lib/utils/history_store.dart
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:kizuki_checker/models/history_entry.dart';

/// 履歴保存ユーティリティ（SharedPreferences 版）
/// 保存形式：キー `_history_entries` に JSON 配列（List<Map>）を文字列で保存。
class HistoryStore {
  static const String _key = '_history_entries';

  /// 履歴の全件取得（なければ空配列）
  Future<List<HistoryEntry>> loadAll() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return <HistoryEntry>[];

    try {
      final list = jsonDecode(raw);
      if (list is List) {
        return list
            .whereType<Map>()
            .map<HistoryEntry>((m) => HistoryEntry.fromJson(Map<String, dynamic>.from(m)))
            .toList();
      }
      return <HistoryEntry>[];
    } catch (_) {
      return <HistoryEntry>[];
    }
  }

  /// 全件を丸ごと保存（上書き）
  Future<void> saveAll(List<HistoryEntry> entries) async {
    final prefs = await SharedPreferences.getInstance();
    final list = entries.map((e) => e.toJson()).toList();
    await prefs.setString(_key, jsonEncode(list));
  }

  /// 1件追加（先頭に挿入）
  Future<void> add(HistoryEntry entry) async {
    final current = await loadAll();
    final updated = <HistoryEntry>[entry, ...current];
    await saveAll(updated);
  }

  /// すべて削除（リセット）
  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
