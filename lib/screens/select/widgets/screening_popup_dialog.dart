// 変更点：DialogからBottomSheetに変更、やさしいトーンのUIに刷新
// 検証：アットホームな見た目、アクセシビリティ対応、Pro案内
// ロールバック：元のDialogに戻す

import 'package:flutter/material.dart';
import 'package:kizuki_checker/models/screening_card.dart';
import 'package:kizuki_checker/core/routing/route_names.dart';

class ScreeningPopupDialog extends StatelessWidget {
  final ScreeningCard card;

  const ScreeningPopupDialog({
    super.key,
    required this.card,
  });

  @override
  Widget build(BuildContext context) {
    final title = card.displayTitle ?? card.title;
    final subtitle = card.displaySubtitle ?? card.description;
    final scheme = Theme.of(context).colorScheme;
    
    return Semantics(
      label: '$title、約${card.estimatedTime}分、${card.questionCount}問、${_getTierText()}、${_getVariantText()}。',
      header: true,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ドラッグインジケータ
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: scheme.outlineVariant.withOpacity(.6),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              const SizedBox(height: 12),
              
              // 丸アイコン(56)
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: scheme.primary.withOpacity(.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.assignment, size: 26),
              ),
              const SizedBox(height: 12),
              
              Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(height: 1.2),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(height: 1.1),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                alignment: WrapAlignment.center,
                children: [
                  _buildInfoChip(_getTierText(), _getTierColor()),
                  _buildInfoChip(_getVariantText(), _getVariantColor()),
                  _buildInfoChip('${card.questionCount}問', Colors.blue),
                  _buildInfoChip('約${card.estimatedTime}分', Colors.green),
                ],
              ),
              
              _InfoTile(icon: Icons.insights, title: '結果の見方', body: '合計点に応じて目安をお伝えします。'),
              _InfoTile(icon: Icons.book, title: 'エビデンス', body: 'M-CHAT-R/F を基に作成。'),
              _InfoTile(icon: Icons.info, title: '免　　責', body: 'これは診断ではありません。気になる場合は専門医へ。'),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      onPressed: () => _start(context, card),
                      child: const Text('今すぐはじめる'),
                    ),
                  ),
                ],
              ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('あとで見る'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoChip(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: color,
        ),
      ),
    );
  }

  void _start(BuildContext context, ScreeningCard card) {
    Navigator.of(context).pop();
    Navigator.of(context).pushNamed(
      '/quiz',
      arguments: {
        'card': card,
      },
    );
  }

  String _getTierText() {
    switch (card.tier) {
      case Tier.free:
        return '無料';
      case Tier.pro:
        return 'Pro';
    }
  }

  Color _getTierColor() {
    switch (card.tier) {
      case Tier.free:
        return Colors.green;
      case Tier.pro:
        return Colors.orange;
    }
  }

  String _getVariantText() {
    switch (card.variant) {
      case Variant.simple:
        return 'かんたん';
      case Variant.full:
        return '［フル］';
    }
  }

  Color _getVariantColor() {
    switch (card.variant) {
      case Variant.simple:
        return Colors.blue;
      case Variant.full:
        return Colors.purple;
    }
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;

  const _InfoTile({
    required this.icon,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Colors.grey[600]),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  body,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
