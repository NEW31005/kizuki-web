import 'package:flutter/material.dart';
import 'package:kizuki_checker/route_names.dart';

/// 情報バーの表示モード
enum KizukiBottomBarMode { common, home }

class KizukiBottomBar extends StatelessWidget {
  const KizukiBottomBar({
    super.key,
    required this.currentRoute,
    this.mode = KizukiBottomBarMode.common,
  });

  final String currentRoute;
  final KizukiBottomBarMode mode;

  static const double _barHeight = 64; // 全画面で統一
  static const double _iconSize = 24;
  static const double _fontSize = 11;

  @override
  Widget build(BuildContext context) {
    // 8個固定（幅はExpandedで均等配分：横スクロールさせない）
    final items = <_NavItem>[
      _NavItem(RouteNames.home, Icons.home_outlined, Icons.home, 'ホーム'),
      _NavItem(RouteNames.results, Icons.bar_chart_outlined, Icons.bar_chart, '結果'),
      _NavItem(RouteNames.hospitals, Icons.local_hospital_outlined, Icons.local_hospital, '病院'),
      _NavItem(RouteNames.screeningChildren, Icons.child_care_outlined, Icons.child_care, '子ども'),
      _NavItem(RouteNames.screeningAdults, Icons.person_search_outlined, Icons.person_search, '大人'),
      _NavItem(RouteNames.chatSupport, Icons.headset_mic_outlined, Icons.headset_mic, 'AI相談'),
      _NavItem(RouteNames.community, Icons.forum_outlined, Icons.forum, '広場'),
      _NavItem(RouteNames.plans, Icons.event_note_outlined, Icons.event_note, 'プラン'),
    ];

    // ホーム用は「子ども」「大人」を不可視にする（間隔は保持）
    final bool hideTests = mode == KizukiBottomBarMode.home;

    Widget buildOne(_NavItem it) {
      final selected = currentRoute == it.route;
      final icon = selected ? it.filled : it.outlined;

      final label = Text(
        it.label,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: _fontSize,
          color: selected ? const Color(0xFF6C63FF) : Colors.grey[700],
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        ),
      );

      final content = Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: _iconSize, color: selected ? const Color(0xFF6C63FF) : Colors.grey[700]),
          const SizedBox(height: 2),
          label,
        ],
      );

      final bool isChildren = it.route == RouteNames.screeningChildren;
      final bool isAdults = it.route == RouteNames.screeningAdults;

      // ホームでは見えないダミーにする（レイアウトは維持）
      if (hideTests && (isChildren || isAdults)) {
        return Expanded(
          child: IgnorePointer(
            ignoring: true,
            child: Opacity(opacity: 0, child: content),
          ),
        );
      }

      return Expanded(
        child: InkWell(
          onTap: () {
            if (currentRoute == it.route) return;
            Navigator.of(context).pushNamed(it.route);
          },
          child: content,
        ),
      );
    }

    return SafeArea(
      top: false,
      child: Container(
        height: _barHeight,
        decoration: BoxDecoration(
          color: const Color(0xFFF6F4FF),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
          border: Border(top: BorderSide(color: Colors.black.withOpacity(0.04))),
        ),
        child: Row(children: items.map(buildOne).toList(growable: false)),
      ),
    );
  }
}

class _NavItem {
  const _NavItem(this.route, this.outlined, this.filled, this.label);
  final String route;
  final IconData outlined;
  final IconData filled;
  final String label;
}
