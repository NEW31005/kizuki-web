import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_gauges/gauges.dart';
import '../utils/shared_preferences_helper.dart';

class ResultScreen extends StatefulWidget {
  final int score;
  final int totalQuestions;
  final String testType;

  const ResultScreen({
    super.key,
    required this.score,
    required this.totalQuestions,
    required this.testType,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    _saveHistoryOnce();
  }

  Future<void> _saveHistoryOnce() async {
    if (_saved) return;

    await SharedPreferencesHelper.addResult(
      testType: widget.testType,
      score: widget.score,
      total: widget.totalQuestions,
      level: _shortLabel(),
    );

    _saved = true; // 保存が完了してからフラグを立てる
  }

  String _shortLabel() => _resultMessage().split('\n').first;

  String _resultMessage() {
    if (widget.testType == 'M-CHAT') {
      if (widget.score >= 8) {
        return '【高リスク】\n行動に自閉スペクトラム症の強い傾向が見られます。\n早めに専門機関への相談をおすすめします。';
      } else if (widget.score >= 3) {
        return '【中リスク】\n一部に気になる傾向があります。\n継続して様子を見たり、再チェックしてみてください。';
      } else {
        return '【低リスク】\n現在のところ大きな心配はなさそうです。\n今後もお子さんの成長を温かく見守ってあげてください。';
      }
    }

    if (widget.testType == 'AQ') {
      if (widget.score >= 32) {
        return '【非常に強い傾向】\nスクリーニングの結果から、特性が強く見られます。\n必要に応じて医療機関などへのご相談をご検討ください。';
      } else if (widget.score >= 26) {
        return '【やや強い傾向】\n自閉スペクトラム傾向がやや高めに見られます。\n今後の様子に注意を払いながら、必要に応じたサポートを考えてみてください。';
      } else if (widget.score >= 20) {
        return '【やや傾向あり】\n少しだけ特性が見られますが、大きな問題ではありません。\n意識的に自分を見つめ直すことでより良い理解に繋がります。';
      } else {
        return '【特に強い傾向は見られません】\nこの結果だけで全てを判断はできませんが、特性の強さは見られませんでした。';
      }
    }

    if (widget.testType == 'ASRS') {
      return widget.score >= 4
          ? '【要配慮レベル】\n日常生活に注意が必要なADHD傾向が見られます。\n必要に応じて専門機関でのご相談をご検討ください。'
          : '【特に問題なし】\n現時点では明確なADHD傾向は見られませんでした。\nただし気になる点がある場合は専門家へ相談してみてください。';
    }

    return 'このテストタイプにはまだ対応していません。';
  }

  @override
  Widget build(BuildContext context) {
    final scoreLabel = '${widget.score} / ${widget.totalQuestions}';
    final message = _resultMessage();

    return Scaffold(
      appBar: AppBar(title: const Text('チェック結果')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Column(
            children: [
              const SizedBox(height: 16),
              SfRadialGauge(
                axes: [
                  RadialAxis(
                    minimum: 0,
                    maximum: widget.totalQuestions.toDouble(),
                    showLabels: false,
                    showTicks: false,
                    axisLineStyle: const AxisLineStyle(
                      thickness: 0.2,
                      cornerStyle: CornerStyle.bothCurve,
                      color: Color(0xFFE0E0E0),
                      thicknessUnit: GaugeSizeUnit.factor,
                    ),
                    pointers: [
                      RangePointer(
                        value: widget.score.toDouble(),
                        width: 0.2,
                        sizeUnit: GaugeSizeUnit.factor,
                        cornerStyle: CornerStyle.bothCurve,
                        color: Colors.orange,
                      ),
                    ],
                    annotations: [
                      GaugeAnnotation(
                        angle: 90,
                        positionFactor: 0.1,
                        widget: Text(
                          scoreLabel,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 32),
              const Text('あなたのスコアは……', style: TextStyle(fontSize: 20)),
              const SizedBox(height: 12),
              Text(
                scoreLabel,
                style: const TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: Colors.indigo,
                ),
              ),
              const SizedBox(height: 24),
              Text(message,
                  style: const TextStyle(fontSize: 18),
                  textAlign: TextAlign.center),
              const SizedBox(height: 40),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('もう一度チェックする'),
              ),
              const SizedBox(height: 24),
              const Text(
                '※本チェックは、医学的な診断や評価を目的としたものではありません。\n'
                '発達の特性に「気づく」ための参考情報としてご利用ください。\n'
                'より深く理解したいと感じた場合は、医師や支援機関などの専門機関へのご相談をおすすめします。',
                style: TextStyle(fontSize: 12, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}



