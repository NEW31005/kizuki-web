import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';          // ❶ 追加
import 'package:kizuki_checker/screens/result_screen.dart';
import 'package:kizuki_checker/widgets/five_level_selector.dart';

class QuizScreen extends StatefulWidget {
  final List<Map<String, dynamic>> questions;
  final String testType;

  const QuizScreen({
    Key? key,
    required this.questions,
    required this.testType,
  }) : super(key: key);

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final FlutterTts _flutterTts = FlutterTts();

  int _currentIndex = 0;
  int _totalScore = 0;
  int? _selectedIndex;

  @override
  void initState() {
    super.initState();
    _loadSavedProgress();                                            // ❷ 追加
    _setupTts();
  }

  /* ---------------- TTS ---------------- */

  Future<void> _setupTts() async {
    await _flutterTts.setLanguage("ja-JP");
    await _flutterTts.setSpeechRate(0.5);
    await _flutterTts.setPitch(1.0);
    await _flutterTts.awaitSpeakCompletion(true);
    _speakCurrentQuestion();                                         // 読み上げはここで呼ぶ
  }

  Future<void> _speakCurrentQuestion() async {
    try {
      await _flutterTts.stop();
      if (!mounted) return;
      if (!mounted) return;
      final q = widget.questions[_currentIndex]['question'] ?? '';
      if (q.isNotEmpty) await _flutterTts.speak(q);
    } catch (e) {
      debugPrint('TTS error: $e');
    }
  }

  /* ---------------- 状態保存 ---------------- */

  Future<void> _saveProgress() async {                               // ❸ 追加
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('idx_${widget.testType}', _currentIndex);
    await prefs.setInt('score_${widget.testType}', _totalScore);
  }

  Future<void> _loadSavedProgress() async {                          // ❸ 追加
    final prefs = await SharedPreferences.getInstance();
    final idx = prefs.getInt('idx_${widget.testType}');
    final scr = prefs.getInt('score_${widget.testType}');
    if (idx != null && scr != null) {
      setState(() {
        _currentIndex = idx;
        _totalScore  = scr;
      });
    }
  }

  Future<void> _clearProgress() async {                              // ❸ 追加
    final prefs = await SharedPreferences.getInstance();
    prefs.remove('idx_${widget.testType}');
    prefs.remove('score_${widget.testType}');
  }

  /* ---------------- 質問遷移 ---------------- */

  void _nextQuestion(int score) async {
    _totalScore += score;
    await _saveProgress();                                           // ← 毎回答後に保存

    if (_currentIndex < widget.questions.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedIndex = null;
      });
      await _speakCurrentQuestion();
    } else {
      await _flutterTts.stop();
      await _clearProgress();
      if (!mounted) return;
      if (!context.mounted) return;


      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ResultScreen(
            score: _totalScore,
            totalQuestions: _calculateMaxScore(),
            testType: widget.testType,
          ),
        ),
      );
    }
  }

  void _goBack() async {
    if (_currentIndex > 0) {
      setState(() {
        _currentIndex--;
        _selectedIndex = null;
      });
      await _saveProgress();                                         // 戻った位置を保存
      await _speakCurrentQuestion();
    }
  }

  /* ---------------- その他 ---------------- */

  int _calculateMaxScore() {
    final type = widget.testType.toUpperCase();
    return (type == 'AQ' || type == 'ASRS')
        ? widget.questions.length * 4
        : widget.questions.length * 1;
  }

  @override
  void dispose() {
    _flutterTts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final current = widget.questions[_currentIndex];
    final questionText = current['question'] ?? '';
    final imagePath    = current['image'] ?? '';
    final type         = widget.testType.toUpperCase();

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.testType} チェック (${_currentIndex + 1}/${widget.questions.length})'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            if (imagePath.isNotEmpty) ...[
              Image.asset(imagePath, height: 200),
              const SizedBox(height: 20),
            ],
            Text(questionText,
              style: const TextStyle(fontSize: 20),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 30),

            /* 選択UI（従来どおり） */
            if (type == 'AQ' || type == 'ASRS')
              FiveLevelSelector(
                selectedIndex: _selectedIndex,
                onSelected: (idx) {
                  setState(() => _selectedIndex = idx);
                  Future.delayed(const Duration(milliseconds: 500), () {
                    final sc = (type == 'AQ') ? idx + 1 : idx;
                    _nextQuestion(sc);
                  });
                },
              )
            else
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton(
                    onPressed: () => _nextQuestion(1),
                    child: const Text('はい', style: TextStyle(fontSize: 18)),
                  ),
                  ElevatedButton(
                    onPressed: () => _nextQuestion(0),
                    child: const Text('いいえ', style: TextStyle(fontSize: 18)),
                  ),
                ],
              ),

            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _currentIndex > 0 ? _goBack : null,
              child: const Text('← 前の質問に戻る'),
            ),
            const Spacer(),
          ],
        ),
      ),
    );
  }
}

