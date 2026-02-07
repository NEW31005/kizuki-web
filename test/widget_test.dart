// test/widget_test.dart
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

// pubspec.yaml の name が kizuki_checker の場合
import 'package:kizuki_checker/main.dart';

Uint8List _transparentPngBytes() => base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAAE0lEQVR42mP8/5+hHgAHggJ/PQp3VQAAAABJRU5ErkJggg==',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    // 1) FlutterTts のメソッドチャネルを丸ごとモック
    const MethodChannel ttsChannel = MethodChannel('plugins.flutter.io/flutter_tts');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(ttsChannel, (MethodCall call) async => null);

    // 2) アセット読み込みチャネルをモック
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

    messenger.setMockMessageHandler('flutter/assets', (ByteData? message) async {
      if (message == null) return null;

      // 要求されたアセットのキー（パス）を文字列に
      final keyBytes = message.buffer.asUint8List(
        message.offsetInBytes,
        message.lengthInBytes,
      );
      final key = utf8.decode(keyBytes);
      final lower = key.toLowerCase();

      // ---- AssetManifest 系は正しい形式で返す（ここが今回の急所） ----
      if (lower.endsWith('assetmanifest.bin')) {
        // StandardMessageCodec でエンコードされた「空のマニフェスト(Map)」
        const codec = StandardMessageCodec();
        final ByteData? data = codec.encodeMessage(<String, dynamic>{});
        return data;
      }
      if (lower.endsWith('assetmanifest.bin.json') ||
          lower.endsWith('assetmanifest.json')) {
        // JSON 版の空マニフェスト（Map）
        final bytes = Uint8List.fromList(utf8.encode('{}'));
        return ByteData.view(bytes.buffer);
      }

      // ---- フォントマニフェストは空の配列でOK ----
      if (lower.endsWith('fontmanifest.json')) {
        final bytes = Uint8List.fromList(utf8.encode('[]'));
        return ByteData.view(bytes.buffer);
      }

      // ---- それ以外の JSON は空配列 [] を返す（質問データなど） ----
      if (lower.endsWith('.json')) {
        final bytes = Uint8List.fromList(utf8.encode('[]'));
        return ByteData.view(bytes.buffer);
      }

      // ---- 画像などは 1x1 透明PNG を返す ----
      final png = _transparentPngBytes();
      return ByteData.view(png.buffer);
    });
  });

  testWidgets('app smoke test', (tester) async {
    // rootBundle 経路をモック済みなので、素直にアプリを起動するだけでOK
    await tester.pumpWidget(const KizukiApp());

    // ルートウィジェットが存在することだけを確認（壊れにくい）
    expect(find.byType(KizukiApp), findsOneWidget);
  });
}

