// lib/screens/history_screen.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/history_entry.dart'; // QuizResult の別名がここにある
import '../utils/shared_preferences_helper.dart';
import '../utils/pdf_helper.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({Key? key}) : super(key: key);

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final bool _isPremiumUser = true; // ← テスト中は true

  /* ------------ PDF ------------ */
  Future<void> _exportSingle(QuizResult r) async {
    if (!_isPremiumUser) {
      _nag();
      return;
    }
    await PdfHelper.generateSingleHistoryPdf(r);
  }

  Future<void> _exportBulk(List<QuizResult> list) async {
    if (!_isPremiumUser) {
      _nag();
      return;
    }
    if (list.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('出力できる履歴がありません。')),
      );
      return;
    }
    await PdfHelper.generateBulkHistoryPdf(list);
  }

  void _nag() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('プレミアム機能'),
        content: const Text('PDF出力はプレミアム限定の機能です。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('閉じる'),
          ),
        ],
      ),
    );
  }

  /* ------------ UI ------------ */
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('スクリーニング履歴'),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf_outlined),
            tooltip: '全履歴を PDF 出力',
            onPressed: () async {
              final list = await SharedPreferencesHelper.getResults();
              _exportBulk(list);
            },
          ),
        ],
      ),
      body: FutureBuilder<List<QuizResult>>(
        future: SharedPreferencesHelper.getResults(),
        builder: (_, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final history = snap.data ?? [];
          if (history.isEmpty) {
            return const Center(child: Text('履歴はまだありません'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: history.length,
            itemBuilder: (_, i) {
              final r = history[i];
              final dt = DateFormat('yyyy/MM/dd HH:mm').format(r.date);

              return Card(
                margin:
                    const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                child: ListTile(
                  leading: const Icon(Icons.event_note, color: Colors.teal),
                  title: Text(
                    '判定：${r.level}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle:
                      Text('スコア: ${r.score} / ${r.total} （${r.testType}）・$dt'),
                  trailing: IconButton(
                    icon: const Icon(Icons.print_outlined),
                    tooltip: 'この結果を PDF 保存',
                    onPressed: () => _exportSingle(r),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}


