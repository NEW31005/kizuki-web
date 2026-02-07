import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PaywallScreen extends StatelessWidget {
  const PaywallScreen({Key? key}) : super(key: key);

  /* 疑似購入 */
  Future<void> _unlockPro(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_pro', true);
    if (!context.mounted) return;
    Navigator.pop(context);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Pro 機能がアンロックされました！')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pro へアップグレード')),
      body: Center(                                   // ← 追加① 全体を中央寄せ
        child: ConstrainedBox(                        // ← 追加② 最大幅を制限
          constraints: const BoxConstraints(maxWidth: 500),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Text(
                  '📁 履歴の閲覧は Pro 機能です！\n\n'
                  'Pro になると……\n'
                  '・診断履歴の一覧表示\n'
                  '・PDF / 印刷機能（β）\n'
                  '・（今後）広告なし＆多機能\n',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () => _unlockPro(context),
                  child: const Text('¥600 で今すぐアップグレード'),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('あとで'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
