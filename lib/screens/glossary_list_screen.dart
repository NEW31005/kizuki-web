import 'package:flutter/material.dart';

class GlossaryListScreen extends StatelessWidget {
  const GlossaryListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(                     // ← const を外した！
      appBar: AppBar(title: const Text('用語解説（準備中）')),
      body: const Center(child: Text('Coming Soon…')),
    );
  }
}
