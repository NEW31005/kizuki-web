import 'package:flutter/material.dart';

// 淡いパステルを安全に作る：Surfaceに少しだけ色を溶かす
Color kzPastel(Color base, Color blendOn) =>
  Color.alphaBlend(base.withOpacity(.06), blendOn);  // ★もっと明るく（.06）

// ほんのり強い文字色（ジャンルに寄せたい時用：彩度↑ 明度↓）
Color kzAccentText(Color tint) {
  final h = HSLColor.fromColor(tint);
  return h.withSaturation((h.saturation*1.1).clamp(0.0,1.0))
          .withLightness((h.lightness*0.55).clamp(0.0,1.0))
          .toColor();
}

// 立体感：やわらかシャドウ
List<BoxShadow> kzSoftShadows(BuildContext c) {
  final isDark = Theme.of(c).brightness == Brightness.dark;
  return [
    // 底の影
    BoxShadow(
      color: Colors.black.withOpacity(isDark? .20 : .08),
      blurRadius: 14, spreadRadius: 0, offset: const Offset(0, 6)),
    // 天面のハイライト
    BoxShadow(
      color: Colors.white.withOpacity(isDark? .10 : .60),
      blurRadius: 10, spreadRadius: -2, offset: const Offset(0, -2)),
  ];
}

// 役割別チップ色（カードごとに共通）
// target=青 / questions=紫 / time=緑（Material3のContainer系でダーク/ライト両対応）
({Color bg, Color fg}) kzRoleTarget(ColorScheme s) =>
    (bg: s.primaryContainer,   fg: s.onPrimaryContainer);
({Color bg, Color fg}) kzRoleQuestions(ColorScheme s) =>
    (bg: s.secondaryContainer, fg: s.onSecondaryContainer);
({Color bg, Color fg}) kzRoleTime(ColorScheme s) =>
    (bg: s.tertiaryContainer,  fg: s.onTertiaryContainer);

// バッジ色：無料=ミント / Pro=金、かんたん=青 / フル=赤
({Color bg, Color fg}) kzBadgeFree(ColorScheme s)       =>
    (bg: s.tertiaryContainer,  fg: s.onTertiaryContainer);
({Color bg, Color fg}) kzBadgePro(ColorScheme s)        =>
    (bg: s.secondaryContainer, fg: s.onSecondaryContainer);
({Color bg, Color fg}) kzBadgeSimple(ColorScheme s)     =>
    (bg: s.primaryContainer,   fg: s.onPrimaryContainer);
({Color bg, Color fg}) kzBadgeFull(ColorScheme s)       =>
    (bg: s.errorContainer,     fg: s.onErrorContainer);
