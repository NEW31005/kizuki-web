// 変更点：大人/子ども専用のスクリーニング選択ルートを追加
// 検証：既存ルートとの整合性、命名規則の統一
// ロールバック：追加したルートを削除

class RouteNames {
  // ベース
  static const String home = '/';

  // 下タブ
  static const String results = '/results';
  static const String hospitals = '/hospitals';
  static const String screeningChildren = '/screening/children';
  static const String screeningAdults = '/screening/adults';
  static const String chatSupport = '/chat';
  static const String community = '/community';
  static const String plans = '/plans';

  // ホームカード用
  static const String glossary = '/glossary';
  static const String info = '/info';
  static const String lifestyle = '/lifestyle';
  static const String premiumLifestyle = lifestyle; // 互換エイリアス
  static const String medicalSearch = '/medical_search';

  // その他
  static const String settings = '/settings';
  static const String plan = '/plan';

  // スクリーニング選択関連
  static const String selectScreening = '/screening/select';
  static const String selectScreeningAdult = '/screening/select/adult';
  static const String selectScreeningChild = '/screening/select/child';
  static const String startScreeningPlaceholder = '/screening/start';
}
