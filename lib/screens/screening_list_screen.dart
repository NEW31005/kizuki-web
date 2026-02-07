// lib/screens/screening_list_screen.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kizuki_checker/data/mchat_questions.dart';
import 'package:kizuki_checker/data/aq10_questions.dart';
import 'package:kizuki_checker/data/asrs_questions.dart';
import 'package:kizuki_checker/screens/quiz_screen.dart';
import 'package:kizuki_checker/screens/history_screen.dart';
import 'package:kizuki_checker/screens/paywall_screen.dart';

class ScreeningListScreen extends StatefulWidget {
  const ScreeningListScreen({super.key});

  @override
  State<ScreeningListScreen> createState() => _ScreeningListScreenState();
}

class _ScreeningListScreenState extends State<ScreeningListScreen> {
  String? _resumeType;        // 途中再開があれば格納
  bool _isPro = false;

  @override
  void initState() {
    super.initState();
    _loadStatus();
  }

  Future<void> _loadStatus() async {
    final prefs = await SharedPreferences.getInstance();

    // Pro判定
    _isPro = prefs.getBool('is_pro') ?? false;

    // 途中再開チェック
    for (final t in ['M-CHAT', 'AQ', 'ASRS']) {
      if (prefs.containsKey('idx_$t')) {
        _resumeType = t;
        break;
      }
    }
    setState(() {});
  }

  /* ---- テスト開始共通処理 ---- */
  Future<void> _startTest(BuildContext ctx, String type,
      {bool freshStart = true}) async {
    final prefs = await SharedPreferences.getInstance();
    if (freshStart) {
      await prefs.remove('idx_$type');
      await prefs.remove('score_$type');
    }

    List<Map<String, dynamic>> questions;
    switch (type) {
      case 'M-CHAT':
        questions = mchatQuestions;
        break;
      case 'AQ':
        questions = aq10Questions;
        break;
      case 'ASRS':
        questions = asrsQuestions;
        break;
      default:
        questions = [];
    }

    if (!ctx.mounted) return;
    Navigator.push(ctx,
      MaterialPageRoute(
        builder: (_) => QuizScreen(questions: questions, testType: type),
      ),
    ).then((_) => _loadStatus()); // 戻ったら状態更新
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('スクリーニングテスト一覧')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildTestTile('M-CHAT（乳幼児 ASD）', 'M-CHAT'),
          _buildTestTile('AQ-10（ASD 傾向）', 'AQ'),
          _buildTestTile('ASRS（ADHD 傾向）', 'ASRS'),
          if (_resumeType != null) ...[
            const Divider(height: 32),
            ElevatedButton.icon(
              icon: const Icon(Icons.play_arrow),
              label: Text('前回の $_resumeType を再開する'),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
              onPressed: () =>
                  _startTest(context, _resumeType!, freshStart: false),
            ),
          ],
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              if (_isPro) {
                Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const HistoryScreen()));
              } else {
                Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const PaywallScreen()))
                    .then((_) => _loadStatus());
              }
            },
            child: Text(_isPro ? '履歴を見る' : '🔒 履歴を見る（Pro限定）'),
          ),
        ],
      ),
    );
  }

  Widget _buildTestTile(String title, String type) => ListTile(
        leading: const Icon(Icons.assignment_turned_in),
        title: Text(title),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: () => _startTest(context, type),
      );
}
