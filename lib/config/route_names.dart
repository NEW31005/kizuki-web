// lib/config/route_names.dart
// ルート名の単一集約。IDE補完と一括置換を効かせるための拠点。
class RouteNames {
  static const home = '/';
  static const screeningChildren = '/screening_children';
  static const screeningList = '/screening_list';
  static const glossary = '/glossary';
  static const premiumLifestyle = '/premium/lifestyle';
  static const medicalSearch = '/medical_search';
  static const chatSupport = '/chat_support';

  // 互換維持ルート
  static const plan = '/plan';

  // 新規追加（同一画面へ到達する別名）
  static const paywall = '/paywall';
}
