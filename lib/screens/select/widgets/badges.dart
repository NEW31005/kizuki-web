import 'package:flutter/material.dart';

/// 角掛けフラッグ（カード内に収まる小ぶりリボン）
class CornerFlag extends StatelessWidget {
  final String label;   // '簡易版' / '標準版' / '精密版'
  final Color color;    // 指定色
  const CornerFlag({
    super.key,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 8, left: 8,
      child: IgnorePointer(
        child: LayoutBuilder(
          builder: (_, c) {
            final cardWidth = c.maxWidth;
            final flagWidth = cardWidth * 0.78;
            
            return Transform.rotate(
              angle: -24 * 3.14159 / 180, // -24度
              child: Container(
                width: flagWidth,
                height: 28,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: Colors.white, width: 2),
                  boxShadow: const [
                    BoxShadow(color: Color(0x33000000), blurRadius: 6, offset: Offset(0, 3)),
                  ],
                ),
                child: Center(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// 🎖️タイプの Pro バッジ（リボン＋メダル風）
class ProPremiumBadge extends StatelessWidget {
  const ProPremiumBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 8, right: 12,
      child: IgnorePointer(
        child: SizedBox(
          width: 44, height: 62,
          child: Stack(
            alignment: Alignment.topCenter,
            children: [
              // 上部の短いリボン（2色グラデ）
              Container(
                width: 44, height: 18,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF7F66FF), Color(0xFF5A49D8)],
                    begin: Alignment.topCenter, end: Alignment.bottomCenter,
                  ),
                  borderRadius: BorderRadius.circular(4),
                  boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 4, offset: Offset(0, 2))],
                ),
              ),
              // 金色メダル（下部）
              Positioned(
                top: 16,
                child: _GoldMedal(
                  diameter: 44,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GoldMedal extends StatelessWidget {
  final double diameter;
  const _GoldMedal({required this.diameter});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(diameter, diameter),
      painter: _GoldMedalPainter(),
      child: SizedBox(
        width: diameter, height: diameter,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // 王冠アイコン
            const Icon(
              Icons.workspace_premium_rounded,
              size: 16,
              color: Colors.white,
            ),
            // Pro文字
            Positioned(
              bottom: 4,
              child: const Text(
                'Pro',
                style: TextStyle(
                  fontSize: 8,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  letterSpacing: 0.2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GoldMedalPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final r = s.width/2;
    final center = Offset(r, r);

    // 金色グラデーション
    final base = Paint()
      ..shader = const RadialGradient(
        center: Alignment(-.25, -.2),
        colors: [Color(0xFFFFF6D8), Color(0xFFF7CF68), Color(0xFFE0A82E)],
        stops: [0.0, 0.6, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: r));

    // 影
    final shadowPath = Path()..addOval(Rect.fromCircle(center: center, radius: r-1));
    canvas.drawShadow(shadowPath, const Color(0x55000000), 6, true);
    canvas.drawPath(shadowPath, base);

    // 白い縁取り
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = const Color(0xFFFFFAEC);
    canvas.drawCircle(center, r-1, stroke);

    // 軽いハイライト
    final glint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft, end: Alignment.bottomRight,
        colors: [Colors.white54, Colors.transparent],
      ).createShader(Rect.fromLTWH(0,0,s.width,s.height));
    final path = Path()
      ..moveTo(s.width*0.05, s.height*0.45)
      ..lineTo(s.width*0.55, s.height*0.05)
      ..lineTo(s.width*0.98, s.height*0.05)
      ..lineTo(s.width*0.20, s.height*0.55)
      ..close();
    canvas.drawPath(path, glint);
  }
  @override
  bool shouldRepaint(_) => false;
}

// バリアント → 色 / ラベル
Color variantColor(String v) {
  switch (v) {
    case 'simple':   return const Color(0xFF49C774); // 簡易版=明るいグリーン
    case 'standard': return const Color(0xFF56AEFF); // 標準版=明るいブルー
    case 'full':     return const Color(0xFF8E66F7); // 精密版=パープル
    default:         return const Color(0xFF56AEFF);
  }
}

String variantLabel(String v) {
  switch (v) {
    case 'simple':   return '簡易版';
    case 'standard': return '標準版';
    case 'full':     return '精密版';
    default:         return '標準版';
  }
}
