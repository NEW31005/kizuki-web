// 変更点：ScreeningCardWidgetを小ぶりに刷新、オーバーフロー解消、表示用フィールド対応
// 検証：バッジ表示、Semanticsラベル、タップ処理、新しいUIデザイン
// ロールバック：元のデザインに戻す

import 'package:flutter/material.dart';
import 'package:kizuki_checker/models/screening_card.dart';
import 'package:kizuki_checker/screens/select/widgets/screening_popup_dialog.dart';
import 'package:kizuki_checker/screens/select/widgets/stat_chip.dart';
import 'package:kizuki_checker/screens/select/ui_constants.dart';
import 'package:kizuki_checker/theme/kz_tokens.dart';

// ファイル上部の定数
const int kTitleMaxLines = 3;
const int kDescMaxLines = 3;

class ScreeningCardWidget extends StatelessWidget {
  final ScreeningCard card;
  final Color tint;
  final VoidCallback? onTap;

  const ScreeningCardWidget({
    super.key,
    required this.card,
    required this.tint,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final title = _displayTitle(card.displayTitle ?? card.title);
    final subtitle = card.displaySubtitle ?? card.description;
    final scheme = Theme.of(context).colorScheme;
    final pastel = kzPastel(tint, scheme.surface);
    final titleCol = kzAccentText(tint);
    
    return Semantics(
      label: '${_displayTitle(card.title)}、${_variantLabel(card.variant)}、${card.tier == Tier.pro ? "プロ版" : "無料"}',
      button: true,
      child: GestureDetector(
        onTap: () => _handleCardTap(context),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Stack(
            clipBehavior: Clip.none, // はみ出し許可（Proロゼット用）
            children: [
              // 本文
              _CardBody(
                context: context,
                title: title,
                subtitle: subtitle,
                pastel: pastel,
                titleCol: titleCol,
                scheme: scheme,
                card: card,
                tint: tint,
              ),

              // 左上：角掛けフラッグ（カード内に収める）
              if (card.variant == Variant.simple || card.variant == Variant.full)
                _buildCornerRibbon(context, card.variant),

              // 右上：Proロゼット（TierがProの場合のみ）
              if (card.tier == Tier.pro)
                Positioned(
                  top: -6,      // 少し外に出す
                  right: -2,    // 少し外に出す
                  child: Image.asset(
                    'assets/images/pro_rosette.png',
                    width: 44,   // 大きすぎたら 40〜46 の範囲で微調整
                    filterQuality: FilterQuality.high,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // 末尾の（子ども）（成人）（簡易）（標準）（詳細）や〔子ども〕を除去して表示用に整形
  String _displayTitle(String raw) {
    final pattern = RegExp(r'（(子ども|成人|簡易|標準|詳細)）|〔子ども〕');
    return raw.replaceAll(pattern, '').trim();
  }

  // バリアントラベル
  String _variantLabel(Variant v) {
    switch (v) {
      case Variant.simple:   return '簡易版';
      case Variant.full:     return '精密版';
    }
  }

  // バリアント色
  Color _variantColor(Variant v) {
    switch (v) {
      case Variant.simple:   return const Color(0xFF2DBE70); // 明るめグリーン
      case Variant.full:     return const Color(0xFF8A66FF); // 明るめパープル
    }
  }

  // 左上に表示する角掛けフラッグ
  Widget _buildCornerRibbon(BuildContext context, Variant variant) {
    return Positioned(
      top: 8,      // カード内に収まるように
      left: 6,     // 左寄せ（はみ出さない）
      child: Transform.rotate(
        angle: -0.79, // およそ -45°
        child: Container(
          width: 122,   // 長さ（必要なら 118〜126 で調整）
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: () {
              switch (variant) {
                case Variant.simple: return const Color(0xFF46B36B); // 簡易=明グリーン
                case Variant.full:   return const Color(0xFF7E63D9); // 精密=明パープル
                default:             return const Color(0xFF4791E8); // 標準=明ブルー
              }
            }(),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: Colors.white, width: 2),     // 白縁
            boxShadow: const [
              BoxShadow(color: Color(0x33000000), blurRadius: 4, offset: Offset(0, 2)),
            ],
          ),
          child: Text(
            () {
              switch (variant) {
                case Variant.simple: return '簡易版';
                case Variant.full:   return '精密版';
                default:             return '標準版';
              }
            }(),
            style: const TextStyle(
              fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white,
              height: 1.0,
            ),
          ),
        ),
      ),
    );
  }

  void _handleCardTap(BuildContext context) {
    if (onTap != null) {
      onTap!();
    } else {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.white,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        builder: (context) => ScreeningPopupDialog(card: card),
      );
    }
  }
}

// カード本文（3行固定表示、3チップのみ表示）
class _CardBody extends StatelessWidget {
  final BuildContext context;
  final String title;
  final String subtitle;
  final Color pastel;
  final Color titleCol;
  final ColorScheme scheme;
  final ScreeningCard card;
  final Color tint;

  const _CardBody({
    required this.context,
    required this.title,
    required this.subtitle,
    required this.pastel,
    required this.titleCol,
    required this.scheme,
    required this.card,
    required this.tint,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: pastel,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(.06), blurRadius: 10, offset: const Offset(0,4)),
          BoxShadow(color: Colors.white.withOpacity(.45), blurRadius: 6, spreadRadius: -1, offset: const Offset(0,-1)),
        ],
        border: Border.all(color: scheme.outlineVariant.withOpacity(.30)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // 1) 丸アイコン
            _buildHeroGraphic(),
            const SizedBox(height: kIconTitleGap),

            // 2) タイトル（3行固定）
            SizedBox(
              height: (Theme.of(context).textTheme.titleMedium!.fontSize ?? 16) * 1.15 * kTitleMaxLines,
              child: Text(
                title,
                maxLines: kTitleMaxLines,
                softWrap: true,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium!.copyWith(
                  height: 1.15, 
                  fontWeight: FontWeight.w700,
                  color: titleCol,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 2),

            // 3) サブ（3行固定）
            SizedBox(
              height: (Theme.of(context).textTheme.bodyMedium!.fontSize ?? 14) * 1.2 * kDescMaxLines,
              child: Text(
                subtitle,
                maxLines: kDescMaxLines,
                softWrap: true,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                  height: 1.2, 
                  color: Colors.black87,
                ),
                strutStyle: const StrutStyle(fontSize: 14, height: 1.2),
                textAlign: TextAlign.center,
              ),
            ),

            const Spacer(), // 残りのスペースを埋める

            // 4) 3チップ：Wrapで詰める
            Wrap(
              spacing: 6,
              runSpacing: 4,
              alignment: WrapAlignment.center,
              children: [
                // 対象
                if (card.ageHint != null && card.ageHint!.isNotEmpty)
                  StatChip(
                    role: KzChipRole.target,
                    icon: Icons.child_care,
                    text: '対象：${_shortTarget(card.ageHint)}',
                    compact: true,
                  ),
                // 設問数
                StatChip(
                  role: KzChipRole.questions,
                  icon: Icons.format_list_numbered,
                  text: '${card.questionCount}問',
                  compact: true,
                ),
                // 所要時間
                StatChip(
                  role: KzChipRole.time,
                  icon: Icons.schedule,
                  text: '${card.estimatedTime}分',
                  compact: true,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroGraphic() {
    final size = kHeroIconSize;
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(
        color: tint.withOpacity(.18),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(.06), blurRadius: 8, offset: const Offset(0, 2)),
          BoxShadow(color: Colors.white.withOpacity(.45), blurRadius: 6, spreadRadius: -1, offset: const Offset(0, -1)),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: card.imagePath != null && card.imagePath!.isNotEmpty
          ? Image.asset(card.imagePath!, fit: BoxFit.contain)
          : Icon(Icons.assignment, size: size * 0.52, color: Colors.black54),
    );
  }

  String _shortTarget(String? s) {
    if (s == null) return '';
    return s.replaceAll('か月', 'ヶ月').replaceAll('おおむね', '').replaceAll('以上', '〜').trim();
  }
}
