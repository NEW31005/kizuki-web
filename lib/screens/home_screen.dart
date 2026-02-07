import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kizuki_checker/core/routing/route_names.dart';
import 'package:kizuki_checker/widgets/kizuki_scaffold.dart';
import 'package:kizuki_checker/widgets/kizuki_bottom_bar.dart';

const _imgDir = 'assets/images/';
const double mainDia = 130; // メインFAB 直径
const double sideDia = 100; // 子メニュー 直径
const double spreadK = 0.85; // 子ボタン移動係数 (= sideDia * 0.85)

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  // 画面データ
  bool _isPro = false;

  final _cards = <_CardData>[
    _CardData('用語解説', '発達障害の基礎', '${_imgDir}icon_glossary.png', RouteNames.glossary),
    _CardData('情報ページ', '', '${_imgDir}icon_info.png', RouteNames.info),
    _CardData('付き合い方', '日常ヒント', '${_imgDir}icon_support.png', RouteNames.lifestyle, isPremium: true),
    _CardData('医療機関検索', '専門機関を探す', '${_imgDir}icon_hospital.png', RouteNames.medicalSearch),
    _CardData('AIチャット相談', '困りごとを対話', '${_imgDir}icon_ai_chat.png', RouteNames.chatSupport, isPremium: true),
    _CardData('みんなの広場', 'SNS・BBS', '${_imgDir}icon_community.png', RouteNames.community),
  ];

  final _pal = <Color>[
    const Color(0xFFE6E8FF),
    const Color(0xFFFFF0F0),
    const Color(0xFFE9FFEE),
    const Color(0xFFFFFFE9),
    const Color(0xFFEFF5FF),
    const Color(0xFFFFF8E6),
  ];

  // アニメ関連
  late final AnimationController _ctrl;
  late final Animation<double> _curve;
  OverlayEntry? _menu; // 子メニュー Overlay
  bool _open = false; // 開閉状態

  @override
  void initState() {
    super.initState();
    _loadPro();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 300));
    _curve = CurvedAnimation(parent: _ctrl, curve: Curves.easeOutBack);
  }

  Future<void> _loadPro() async {
    final p = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() => _isPro = p.getBool('is_pro') ?? false);
  }

  @override
  void dispose() {
    _menu?.remove();
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return KizukiScaffold(
      currentRoute: RouteNames.home,
      bottomBarMode: KizukiBottomBarMode.home, // ← ホーム用（子・大人は不可視のプレースホルダー）
      fab: _mainFab(),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _cards.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2, mainAxisSpacing: 16, crossAxisSpacing: 16,
          ),
          itemBuilder: (c, i) => _card(_cards[i], _pal[i % _pal.length], c),
        ),
      ),
    );
  }

  // ────────── FAB と子メニュー ──────────
  Widget _mainFab() => RawMaterialButton(
        onPressed: _toggleMenu,
        fillColor: Colors.orangeAccent,
        shape: const CircleBorder(),
        constraints: const BoxConstraints.tightFor(width: mainDia, height: mainDia),
        elevation: 12,
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.assignment_turned_in, color: Colors.white, size: 42),
            SizedBox(height: 6),
            Text('テストを受ける', style: TextStyle(fontSize: 13, color: Colors.white, fontWeight: FontWeight.bold)),
          ],
        ),
      );

  void _toggleMenu() {
    if (_open) {
      _ctrl.reverse();
      _menu?.remove();
      _menu = null;
      _open = false;
    } else {
      _ctrl.forward();
      _menu = OverlayEntry(builder: _buildMenu);
      Overlay.of(context, rootOverlay: true).insert(_menu!);
      _open = true;
    }
  }

  Widget _buildMenu(BuildContext _) {
    final size = MediaQuery.of(context).size;
    final fabCx = size.width / 2;
    final barH = 64.0; // 情報バー高さに合わせる（KizukiBottomBarと同じ）
    final fabCy = size.height - barH - mainDia / 2;

    const double spread = sideDia * spreadK;

    Offset pos(double dx, double dy) => Offset(
          fabCx + dx * spread * _curve.value - sideDia / 2,
          fabCy + dy * spread * _curve.value - sideDia / 2,
        );

    return Stack(children: [
      Positioned.fill(
        child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: _toggleMenu),
      ),
      AnimatedBuilder(
        animation: _curve,
        builder: (_, __) => Positioned(
          left: pos(-1, -1).dx,
          top: pos(-1, -1).dy,
          child: _circleBtn(
            Colors.lightBlueAccent,
            Icons.child_care,
            '子ども用\nテスト',
            () {
              _toggleMenu();
              // ← 重要：Stateのcontextで遷移（確実にNavigator配下）
              Navigator.pushNamed(context, RouteNames.selectScreeningChild);
            },
          ),
        ),
      ),
      AnimatedBuilder(
        animation: _curve,
        builder: (_, __) => Positioned(
          left: pos(1, -1).dx,
          top: pos(1, -1).dy,
          child: _circleBtn(
            Colors.deepPurpleAccent,
            Icons.person,
            'おとな用\nテスト',
            () {
              _toggleMenu();
              Navigator.pushNamed(context, RouteNames.selectScreeningAdult);
            },
          ),
        ),
      ),
    ]);
  }

  // ────────── UI 断片 ──────────
  Widget _circleBtn(Color col, IconData ic, String lbl, VoidCallback tap) => RawMaterialButton(
        onPressed: tap,
        fillColor: col,
        shape: const CircleBorder(),
        constraints: const BoxConstraints.tightFor(width: sideDia, height: sideDia),
        elevation: 8,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(ic, color: Colors.white, size: sideDia * 0.38),
            const SizedBox(height: 4),
            Text(
              lbl,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
            ),
          ],
        ),
      );

  PreferredSizeWidget _appBar() => AppBar(
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        leading: const SizedBox(width: kToolbarHeight),
        title: Text(
          '気づき・発達サポートチェッカー',
          style: GoogleFonts.notoSansJp(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.black87),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.pushNamed(context, RouteNames.settings),
          ),
          const SizedBox(width: 8),
        ],
      );

  Widget _card(_CardData d, Color bg, BuildContext ctx) => InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () {
          final route = (d.isPremium && !_isPro) ? RouteNames.plan : d.route;
          Navigator.pushNamed(ctx, route).then((_) => _loadPro());
        },
        child: Container(
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(d.asset, width: 56, height: 56, errorBuilder: (_, __, ___) {
                return Icon(Icons.image_not_supported, size: 56, color: Colors.black26);
              }),
              const SizedBox(height: 8),
              Text(
                d.title,
                textAlign: TextAlign.center,
                style: GoogleFonts.notoSansJp(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: bg.computeLuminance() > 0.6 ? Colors.black87 : Colors.white,
                ),
              ),
              if (d.subtitle.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(d.subtitle, textAlign: TextAlign.center, style: GoogleFonts.notoSansJp(fontSize: 11, color: Colors.black54)),
              ],
              if (d.isPremium && !_isPro)
                Container(
                  margin: const EdgeInsets.only(top: 4),
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(color: Colors.orangeAccent, borderRadius: BorderRadius.circular(6)),
                  child: const Text('Pro専用', style: TextStyle(fontSize: 9, color: Colors.white)),
                ),
            ],
          ),
        ),
      );
}

// ─────────────── データモデル ───────────────
class _CardData {
  final String title, subtitle, asset, route;
  final bool isPremium;
  const _CardData(this.title, this.subtitle, this.asset, this.route, {this.isPremium = false});
}
