// 変更点：新規ファイル - スクリーニングカタログのデータ管理
// 検証：JSON読み込み、フィルタリング、エラーハンドリング
// ロールバック：ファイル削除

import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:kizuki_checker/models/screening_card.dart';

class ScreeningsCatalog {
  static const String _jsonPath = 'assets/data/screening_cards.json';
  
  static ScreeningCardsData? _cachedData;
  static DateTime? _lastLoadTime;
  static const Duration _cacheDuration = Duration(minutes: 5);

  /// JSONファイルからスクリーニングカードデータを読み込み
  static Future<ScreeningCardsData> loadData() async {
    // キャッシュチェック
    if (_cachedData != null && _lastLoadTime != null) {
      final timeSinceLastLoad = DateTime.now().difference(_lastLoadTime!);
      if (timeSinceLastLoad < _cacheDuration) {
        return _cachedData!;
      }
    }

    try {
      final jsonString = await rootBundle.loadString(_jsonPath);
      final jsonData = json.decode(jsonString) as Map<String, dynamic>;
      _cachedData = ScreeningCardsData.fromJson(jsonData);
      _lastLoadTime = DateTime.now();
      return _cachedData!;
    } catch (e) {
      throw Exception('スクリーニングカードデータの読み込みに失敗しました: $e');
    }
  }

  /// ターゲット（大人/子ども）でフィルタリング
  static List<ScreeningCard> getCardsByTarget(
    ScreeningCardsData data,
    Target target,
  ) {
    return data.items
        .where((card) => card.target == target)
        .toList()
      ..sort((a, b) => a.order.compareTo(b.order));
  }

  /// ジャンル（A/B/C/D）でフィルタリング
  static List<ScreeningCard> getCardsByGenre(
    List<ScreeningCard> cards,
    Genre genre,
  ) {
    return cards
        .where((card) => card.genre == genre)
        .toList()
      ..sort((a, b) => a.order.compareTo(b.order));
  }

  /// 大人用カードを取得
  static Future<List<ScreeningCard>> getAdultCards() async {
    final data = await loadData();
    return getCardsByTarget(data, Target.adult);
  }

  /// 子ども用カードを取得
  static Future<List<ScreeningCard>> getChildCards() async {
    final data = await loadData();
    return getCardsByTarget(data, Target.child);
  }

  /// キャッシュをクリア
  static void clearCache() {
    _cachedData = null;
    _lastLoadTime = null;
  }

  /// データのバージョンを取得
  static Future<int> getVersion() async {
    final data = await loadData();
    return data.version;
  }
}
