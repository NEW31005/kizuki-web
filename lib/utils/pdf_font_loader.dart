import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/widgets.dart' as pw;

/// NotoSansJP を 1 回だけメモリに保持して返す
class PdfFontLoader {
  static pw.Font? _cached;

  static Future<pw.Font> loadJpFont() async {
    if (_cached != null) return _cached!;
    final data = await rootBundle
        .load('lib/assets/fonts/NotoSansJP-Regular.ttf');
    _cached = pw.Font.ttf(data);
    return _cached!;
  }
}
