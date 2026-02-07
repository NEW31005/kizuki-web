import 'package:flutter/material.dart';
import 'package:kizuki_checker/widgets/kizuki_bottom_bar.dart';

/// アプリ共通のScaffoldラッパ（情報バーだけ担当）
/// FABは各画面側（ホームなど）で自由に設定してください。
class KizukiScaffold extends StatelessWidget {
  const KizukiScaffold({
    super.key,
    required this.body,
    required this.currentRoute,
    this.bottomBarMode = KizukiBottomBarMode.common,
    this.fab,
    this.fabLocation = FloatingActionButtonLocation.centerDocked,
  });

  final Widget body;
  final String currentRoute;
  final KizukiBottomBarMode bottomBarMode;

  /// 各画面で使う場合だけ指定（ホームなど）
  final Widget? fab;
  final FloatingActionButtonLocation fabLocation;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: body,
      floatingActionButton: fab,
      floatingActionButtonLocation: fab != null ? fabLocation : null,
      bottomNavigationBar: KizukiBottomBar(
        currentRoute: currentRoute,
        mode: bottomBarMode,
      ),
    );
  }
}
