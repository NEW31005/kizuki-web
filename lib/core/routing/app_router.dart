// 変更点：大人/子ども専用のスクリーニング選択ルートをAppRouterに追加
// 検証：既存画面との整合性、新しい画面の登録
// ロールバック：追加したルートを削除

import 'package:flutter/material.dart';
import 'package:kizuki_checker/core/routing/route_names.dart';
import 'package:kizuki_checker/screens/select/screening_select_screen.dart';
import 'package:kizuki_checker/screens/home_screen.dart';
import 'package:kizuki_checker/screens/screening_children_screen.dart';
import 'package:kizuki_checker/models/screening_card.dart';

class AppRouter {
  static Map<String, WidgetBuilder> getRoutes() {
    return {
      // 既存ルート
      RouteNames.home: (_) => const HomeScreen(),
      RouteNames.screeningChildren: (_) => const ScreeningChildrenScreen(),
      
      // 新しいスクリーニング選択画面
      RouteNames.selectScreening: (_) => const ScreeningSelectScreen(target: Target.adult), // デフォルトは大人用
      RouteNames.selectScreeningAdult: (_) => const ScreeningSelectScreen(target: Target.adult),
      RouteNames.selectScreeningChild: (_) => const ScreeningSelectScreen(target: Target.child),
      RouteNames.startScreeningPlaceholder: (_) => const _KzComingSoon(title: 'スクリーニング開始（準備中）'),
      
      // まだ未実装のところは準備中に退避
      RouteNames.results: (_) => const _KzComingSoon(title: '結果（準備中）'),
      RouteNames.hospitals: (_) => const _KzComingSoon(title: '病院（準備中）'),
      RouteNames.screeningAdults: (_) => const _KzComingSoon(title: '大人用テスト（準備中）'),
      RouteNames.chatSupport: (_) => const _KzComingSoon(title: 'AI相談（準備中）'),
      RouteNames.community: (_) => const _KzComingSoon(title: '広場（準備中）'),
      RouteNames.plans: (_) => const _KzComingSoon(title: 'プラン（準備中）'),
      RouteNames.glossary: (_) => const _KzComingSoon(title: '用語解説（準備中）'),
      RouteNames.info: (_) => const _KzComingSoon(title: '情報ページ（準備中）'),
      RouteNames.lifestyle: (_) => const _KzComingSoon(title: '付き合い方（準備中）'),
      RouteNames.medicalSearch: (_) => const _KzComingSoon(title: '医療機関検索（準備中）'),
      RouteNames.settings: (_) => const _KzComingSoon(title: '設定（準備中）'),
      RouteNames.plan: (_) => const _KzComingSoon(title: 'プラン（準備中）'),
    };
  }
}

/// 未実装画面のあたりに使う簡易プレースホルダ
class _KzComingSoon extends StatelessWidget {
  const _KzComingSoon({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: const Center(child: Text('Coming Soon...')),
    );
  }
}

