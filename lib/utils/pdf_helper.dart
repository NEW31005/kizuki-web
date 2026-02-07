// lib/utils/pdf_helper.dart

import 'dart:io';

import 'package:flutter/foundation.dart'; // ← debugPrint 用
import 'package:intl/intl.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import 'package:path_provider/path_provider.dart';

import '../models/history_entry.dart';
import 'pdf_font_loader.dart';

class PdfHelper {
  /* ------------ 単票出力 ------------ */
  static Future<void> generateSingleHistoryPdf(QuizResult entry) async {
    final font = await PdfFontLoader.loadJpFont();
    final doc = pw.Document();

    doc.addPage(_buildSingleResultPage(font, entry));

    final bytes = await doc.save();
    await _previewOrShare(bytes);
  }

  /* ------------ 一括出力 ------------ */
  static Future<void> generateBulkHistoryPdf(List<QuizResult> list) async {
    if (list.isEmpty) return;

    final font = await PdfFontLoader.loadJpFont();
    final doc = pw.Document();

    for (final e in list) {
      doc.addPage(_buildSingleResultPage(font, e));
    }

    final bytes = await doc.save();
    await _previewOrShare(bytes);
  }

  /* ------------ 単ページ生成 ------------ */
  static pw.Page _buildSingleResultPage(pw.Font font, QuizResult e) {
    final f = DateFormat('yyyy/MM/dd HH:mm');
    final dt = f.format(e.date);
    final pct = (e.score / e.total * 100).toStringAsFixed(1);

    return pw.Page(
      pageFormat: PdfPageFormat.a4,
      build: (ctx) => pw.Padding(
        padding: const pw.EdgeInsets.all(32),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text('発達チェック 結果レポート',
                style: pw.TextStyle(font: font, fontSize: 24)),
            pw.SizedBox(height: 16),
            pw.Text('● 日時: $dt', style: pw.TextStyle(font: font)),
            pw.Text('● テスト: ${e.testType}', style: pw.TextStyle(font: font)),
            pw.SizedBox(height: 12),
            pw.Text('判定: ${e.level}',
                style: pw.TextStyle(font: font, fontSize: 18)),
            pw.SizedBox(height: 4),
            pw.Text('スコア: ${e.score}/${e.total}  ($pct %)',
                style: pw.TextStyle(font: font)),
          ],
        ),
      ),
    );
  }

  /* ------------ 共通：一時保存してプレビュー or シェア ------------ */
  static Future<void> _previewOrShare(Uint8List bytes) async {
    try {
      final dir = await getTemporaryDirectory();
      // Windows 等でファイル名に使えない文字を避ける（コロンをハイフンに）
      final timestamp =
          DateTime.now().toIso8601String().replaceAll(':', '-');
      final filePath = '${dir.path}/screening_$timestamp.pdf';
      final file = File(filePath)..writeAsBytesSync(bytes);
      debugPrint('PDFファイル保存先: $filePath');

      if (Platform.isWindows || Platform.isMacOS || Platform.isLinux) {
        await Printing.layoutPdf(onLayout: (_) => bytes);
      } else {
        await Printing.sharePdf(bytes: bytes, filename: file.path);
      }
    } catch (e, st) {
      debugPrint('_previewOrShare failed: $e\n$st');
      // 必要ならここで UI 側に伝える仕組み（例: throw して上位で SnackBar）を追加しても良い
    }
  }
}

