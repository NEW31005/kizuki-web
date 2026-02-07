import 'package:flutter/material.dart';

/// ===============================================================
/// 子ども向けスクリーニング（路線A：やわらかパステル）
/// - セクション見出しの文字色をカテゴリ別のやさしい色へ
/// - タイトル：2行中央（M-CHAT から年齢表記は除去）
/// - チップ：👶対象・📝問数・⏱目安（Wrapで自動改行）
/// - カード：角丸24 / 薄い枠 / こもった影 / カテゴリ別の薄色ティント
/// - セクション：見出しチップ＆背景面もカテゴリ別の淡色で統一
/// - ポップアップ：中央表示、出典・免責つき
/// ===============================================================
class ScreeningChildrenScreen extends StatelessWidget {
  const ScreeningChildrenScreen({super.key});

  // ---------------- パレット（カテゴリ別の優しい色） ----------------
  // 見出しバッジ（背景）
  static const Color _lavenderTag = Color(0xFFF3ECFF);   // 発達 見出し色（背景）
  static const Color _lavenderSurface = Color(0xFFFBF9FF); // 発達 背景面
  static const Color _mintTag = Color(0xFFE9FBF3);       // 体の動き 見出し色（背景）
  static const Color _mintSurface = Color(0xFFF7FFFC);   // 体の動き 背景面
  static const Color _honeyTag = Color(0xFFFFF3DA);      // 病気・リスク 見出し色（背景）
  static const Color _honeySurface = Color(0xFFFFFCF4);  // 病気・リスク 背景面

  // 見出しバッジ（テキスト）— 淡色背景でも読みやすい“優しい濃さ”
  static const Color _lavenderText = Color(0xFF6E5AAE); // #6E5AAE
  static const Color _mintText     = Color(0xFF317D67); // #317D67
  static const Color _honeyText    = Color(0xFF8B6A2C); // #8B6A2C

  // ---------------- データ定義（この画面内で完結） ----------------

  /// 発達チェック（ラベンダー系）
  static final List<ScreeningTest> _devTests = [
    ScreeningTest(
      keyId: 'mchat',
      // 年齢表記はチップ側へ（タイトルは2行中央でスッキリ）
      titleLines: const ['幼児の', '自閉スペクトラム'],
      subtitle: 'M-CHAT-R/F',
      description:
          '保護者が回答する幼児向けASDの気づきチェックです。気になる行動があるかを「はい／いいえ」で答えます。',
      durationMin: 5,
      questions: 20,
      ageNote: '対象：16〜30か月',
      route: '/tests/mchat',
      source: 'Robins 2014',
      sourceDetail:
          'Robins, D. L., et al. (2014). The Modified Checklist for Autism in Toddlers, Revised with Follow-Up (M-CHAT-R/F).',
      stickerColor: const Color(0xFFA6D8FF),
      cardTint: const Color(0xFFF7F5FF),
    ),
    ScreeningTest(
      keyId: 'aq10kids',
      titleLines: const ['子どものASD傾向の', 'かんたんチェック'],
      subtitle: 'AQ-10 子ども版',
      description: '10項目の短い質問で、ASD傾向の有無をざっくりと確認します。',
      durationMin: 3,
      questions: 10,
      ageNote: '対象：おおむね6歳〜',
      route: '/tests/aq10_kids',
      source: 'Allison 2012 など',
      sourceDetail: 'Allison, C., et al. (2012). The AQ-10.',
      stickerColor: const Color(0xFFFFBECC),
      cardTint: const Color(0xFFF7F5FF),
    ),
  ];

  /// 体の動き（ミント系）
  static final List<ScreeningTest> _motorTests = [
    ScreeningTest(
      keyId: 'dcdq',
      titleLines: const ['不器用さ・運動の', 'ぎこちなさチェック'],
      subtitle: 'DCD-Q',
      description: '運動の不器用さやぎこちなさを、日常の様子から保護者が回答します。',
      durationMin: 7,
      questions: 15,
      ageNote: '対象：5〜15歳',
      route: '/tests/dcdq',
      source: 'Wilson 2009 など',
      sourceDetail: 'Wilson, B.N. et al. (2009). DCDQ.',
      stickerColor: const Color(0xFFA5E0D6),
      cardTint: const Color(0xFFF6FFFA),
    ),
  ];

  /// 病気・リスク（ハニー系）
  static final List<ScreeningTest> _healthTests = [
    ScreeningTest(
      keyId: 'hearing',
      titleLines: const ['聞こえの', '気づきチェック'],
      subtitle: '難聴リスク',
      description: '聞き返しが多い、テレビ音量が大きい等のサインを自己チェックします。',
      durationMin: 3,
      questions: 8,
      ageNote: '対象：幼児〜',
      route: '/tests/hearing',
      source: '一般的なガイドラインに基づく目安',
      sourceDetail: 'スクリーニング目的の自己チェック（医療診断ではありません）',
      stickerColor: const Color(0xFFFFE19D),
      cardTint: const Color(0xFFFFFBF0),
    ),
  ];

  // ------------------------- 画面本体 ----------------------------

  @override
  Widget build(BuildContext context) {
    final divider = const SizedBox(height: 12);
    return Scaffold(
      appBar: AppBar(
        title: const Text('子ども用スクリーニング'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Section(
                label: '発達チェック',
                headerColor: _lavenderTag,
                headerTextColor: _lavenderText,
                surfaceColor: _lavenderSurface,
                children: _devTests.map((t) => _CuteTestCard(test: t)).toList(),
              ),
              divider,
              _Section(
                label: '体の動き',
                headerColor: _mintTag,
                headerTextColor: _mintText,
                surfaceColor: _mintSurface,
                children: _motorTests.map((t) => _CuteTestCard(test: t)).toList(),
              ),
              divider,
              _Section(
                label: '病気・リスク',
                headerColor: _honeyTag,
                headerTextColor: _honeyText,
                surfaceColor: _honeySurface,
                children: _healthTests.map((t) => _CuteTestCard(test: t)).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ===================================================================
// パステルセクション：見出し＋淡い背景面＋2列グリッド
// ===================================================================
class _Section extends StatelessWidget {
  const _Section({
    required this.label,
    required this.children,
    required this.headerColor,
    required this.headerTextColor,
    required this.surfaceColor,
  });

  final String label;
  final List<Widget> children;
  final Color headerColor;
  final Color headerTextColor;
  final Color surfaceColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(text: label, color: headerColor, textColor: headerTextColor),
        const SizedBox(height: 8),
        // セクション全体の“面”を淡く敷く（温かみ＋まとまり）
        Container(
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0x0F000000)), // 6% くらいのごく薄い縁
          ),
          padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final double spacing = 12;
              final double w = (constraints.maxWidth - spacing) / 2;
              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children:
                    children.map((e) => SizedBox(width: w, child: e)).toList(),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.text,
    required this.color,
    required this.textColor,
  });
  final String text;
  final Color color;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: const Color(0x22000000)),
          ),
          child: Text(
            text,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: textColor, // ← 優しい色に
            ),
          ),
        ),
      ],
    );
  }
}

// ===================================================================
// カード本体
// ===================================================================
class _CuteTestCard extends StatefulWidget {
  const _CuteTestCard({required this.test});
  final ScreeningTest test;

  @override
  State<_CuteTestCard> createState() => _CuteTestCardState();
}

class _CuteTestCardState extends State<_CuteTestCard>
    with SingleTickerProviderStateMixin {
  double _scale = 1.0;

  void _onTapDown(_) => setState(() => _scale = 0.98);
  void _onTapCancel() => setState(() => _scale = 1.0);
  void _onTapUp(_) => setState(() => _scale = 1.0);

  @override
  Widget build(BuildContext context) {
    final t = widget.test;

    return AnimatedScale(
      scale: _scale,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOutCubic,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () => _showCuteTestDialog(context, t),
        onTapDown: _onTapDown,
        onTapCancel: _onTapCancel,
        onTapUp: _onTapUp,
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
          decoration: BoxDecoration(
            color: t.cardTint ?? Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0x14000000)), // 8% 枠
            boxShadow: const [
              BoxShadow(
                color: Color(0x1A000000), // 10% くらいに少し弱めて“ふわっ”
                blurRadius: 14,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Hero(
                tag: 'icon_${t.keyId}',
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: t.stickerColor,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: const Icon(Icons.assignment, color: Colors.white, size: 30),
                ),
              ),
              const SizedBox(height: 10),
              // 2行中央タイトル
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  t.titleLines?.join('\n') ?? t.title,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    height: 1.25,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                t.subtitle ?? '',
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),

              // Wrapで自動改行（幅に合わせて1〜2段）
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 6,
                children: [
                  _QuickChip(icon: Icons.child_care, label: t.ageNote ?? ''),
                  _QuickChip(icon: Icons.fact_check, label: '${t.questions}問'),
                  _QuickChip(icon: Icons.timer, label: '約${t.durationMin}分'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickChip extends StatelessWidget {
  const _QuickChip({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final fg = Colors.grey[700];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0x11000000)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: fg),
          const SizedBox(width: 4),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

// ===================================================================
// かわいい中央ポップアップ
// ===================================================================
Future<void> _showCuteTestDialog(BuildContext context, ScreeningTest t) {
  return showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'test_detail',
    barrierColor: Colors.black.withOpacity(0.25),
    transitionDuration: const Duration(milliseconds: 200),
    pageBuilder: (context, _, __) => const SizedBox.shrink(),
    transitionBuilder: (context, anim, _, __) {
      final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
      return ScaleTransition(
        scale: Tween(begin: 0.95, end: 1.0).animate(curved),
        child: Opacity(
          opacity: anim.value,
          child: Center(
            child: Material(
              color: Colors.white,
              elevation: 0,
              borderRadius: BorderRadius.circular(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 48,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Hero(
                        tag: 'icon_${t.keyId}',
                        child: Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: t.stickerColor,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: const Icon(Icons.assignment,
                              color: Colors.white, size: 30),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        (t.titleLines?.join('\n') ?? t.title),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 20,
                          height: 1.25,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      if ((t.subtitle ?? '').isNotEmpty)
                        Text(
                          t.subtitle!,
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      const SizedBox(height: 12),
                      Text(
                        t.description,
                        style: const TextStyle(fontSize: 14, height: 1.5),
                      ),
                      const SizedBox(height: 12),
                      _Bullet(icon: Icons.child_care, text: t.ageNote ?? '対象：ー'),
                      _Bullet(icon: Icons.fact_check, text: '問題数：${t.questions}問'),
                      _Bullet(
                          icon: Icons.timer,
                          text: '所要時間の目安：約${t.durationMin}分'),
                      const SizedBox(height: 8),
                      _Bullet(
                        icon: Icons.menu_book_rounded,
                        text: '出典：${t.source}',
                        subtle: true,
                      ),
                      if ((t.sourceDetail ?? '').isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(
                            t.sourceDetail!,
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 12,
                              height: 1.4,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      const SizedBox(height: 12),
                      Text(
                        '※本機能は医療診断ではなく、スクリーニング（気づき）のための自己チェックです。結果に不安がある場合は、専門機関にご相談ください。',
                        style: TextStyle(
                          color: Colors.grey[700],
                          fontSize: 12,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                shape: const StadiumBorder(),
                                side: BorderSide(color: Colors.grey[300]!),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                              ),
                              onPressed: () => Navigator.of(context).maybePop(),
                              child: const Text('閉じる'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                shape: const StadiumBorder(),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                              ),
                              onPressed: () {
                                Navigator.of(context).maybePop();
                                Navigator.of(context).pushNamed(t.route);
                              },
                              child: const Text('テストを受ける'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

class _Bullet extends StatelessWidget {
  const _Bullet({required this.icon, required this.text, this.subtle = false});
  final IconData icon;
  final String text;
  final bool subtle;

  @override
  Widget build(BuildContext context) {
    final c = subtle ? Colors.grey[700] : Colors.black87;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: Colors.grey[600]),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: c, fontSize: 14, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}

// ===================================================================
// データモデル
// ===================================================================
class ScreeningTest {
  final String keyId;
  final List<String>? titleLines;
  final String title;
  final String? subtitle;
  final String description;
  final String route;
  final int durationMin;
  final int questions;
  final String? ageNote;
  final String source;
  final String? sourceDetail;
  final Color stickerColor;
  final Color? cardTint; // カードの薄色ティント

  ScreeningTest({
    required this.keyId,
    this.titleLines,
    this.title = '',
    this.subtitle,
    required this.description,
    required this.route,
    required this.durationMin,
    required this.questions,
    this.ageNote,
    required this.source,
    this.sourceDetail,
    required this.stickerColor,
    this.cardTint,
  });
}
