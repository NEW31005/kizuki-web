// 変更点：ThemeDataをやわらかい雰囲気に変更、GoogleFontsを追加
// 検証：Material3テーマ、やわらかいフォント、淡い背景色
// ロールバック：元のThemeDataに戻す

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kizuki_checker/core/routing/app_router.dart';
import 'package:kizuki_checker/core/routing/route_names.dart';

void main() {
  runApp(const KizukiApp());
}

class KizukiApp extends StatelessWidget {
  const KizukiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      initialRoute: RouteNames.home,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF7C4DFF),
        textTheme: GoogleFonts.mPlusRounded1cTextTheme(),
        scaffoldBackgroundColor: const Color(0xFFF9F7FB), // ごく薄いペール

      ),
      routes: AppRouter.getRoutes(),
      onUnknownRoute: (_) => MaterialPageRoute(
        builder: (_) => const _KzComingSoon(title: '準備中'),
      ),
    );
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
