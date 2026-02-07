// 変更点：新規ファイル - 統計情報を表示する小丸チップウィジェット
// 検証：アイコンとテキストの表示、レイアウトの整合性
// ロールバック：ファイル削除

import 'package:flutter/material.dart';
import 'package:kizuki_checker/theme/kz_tokens.dart';

enum KzChipRole { target, questions, time }

class StatChip extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color? color;
  final bool compact;
  final KzChipRole? role;

  const StatChip({
    super.key,
    required this.icon,
    required this.text,
    this.color,
    this.compact = false,
    this.role,
  });

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    Color bg, fg;
    switch (role) {
      case KzChipRole.target:    (bg: bg, fg: fg) = kzRoleTarget(s);    break;
      case KzChipRole.questions: (bg: bg, fg: fg) = kzRoleQuestions(s); break;
      case KzChipRole.time:      (bg: bg, fg: fg) = kzRoleTime(s);      break;
      default:
        bg = s.surfaceVariant; fg = s.onSurfaceVariant; // フォールバック
    }
    // サイズは読みやすい最小に
    final h = compact ? 20.0 : 24.0;       // 22 -> 20
    final iconSize = compact ? 12.0 : 14.0; // 13 -> 12

    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: h),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: compact? 7 : 9, vertical: compact? 2 : 3),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: iconSize, color: fg),
          const SizedBox(width: 4),
          Text(text, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: fg)),
        ]),
      ),
    );
  }
}
