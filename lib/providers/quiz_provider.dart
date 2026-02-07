// lib/providers/quiz_provider.dart

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_tts/flutter_tts.dart';

import 'package:kizuki_checker/models/question.dart';
import 'package:kizuki_checker/screens/result_screen.dart';

class QuizProvider extends ChangeNotifier {
  /// テスト種別（例: 'M-CHAT', 'AQ', 'ASRS' など）
  /// 未指定なら 'M-CHAT' を既定で使う
  final String testType;

  final FlutterTts _flutterTts = FlutterTts();
  final PageController pageController = PageController();

  List<Question> _questions = [];
  // Question に isCritical が無くても動くよう、JSON から別管理
  List<bool> _criticalFlags = [];

  int _currentQuestionIndex = 0;
  int _score = 0;
  bool _isLoading = true;

  // 外部公開ゲッター
  List<Question> get questions => _questions;
  int get currentQuestionIndex => _currentQuestionIndex;
  int get score => _score;
  bool get isLoading => _isLoading;
  int get totalQuestions => _questions.length;

  // 任意＋デフォルト（未指定なら 'M-CHAT'）
  QuizProvider({String? testType})
      : testType = (testType == null || testType.isEmpty) ? 'M-CHAT' : testType {
    _initTts();
    loadQuestions();
  }

  /* ------------------------- 内部ユーティリティ ------------------------- */

  // testType に応じて読み込む JSON のパス
  String _assetPathFor(String type) {
    switch (type.toUpperCase()) {
      case 'M-CHAT':
      case 'MCHAT':
        return 'lib/assets/questions/mchat.json';
      case 'AQ':
        return 'lib/assets/questions/aq.json';
      case 'ASRS':
        return 'lib/assets/questions/asrs.json';
      default:
        return 'lib/assets/questions/mchat.json';
    }
  }

  // TTS 初期化
  Future<void> _initTts() async {
    await _flutterTts.setLanguage("ja-JP");
    await _flutterTts.setSpeechRate(0.5);
    await _flutterTts.setPitch(1.0);
  }

  /* ----------------------------- 資料読み込み ----------------------------- */

  // JSON から質問を読み込む（初期化時にも実行）
  Future<void> loadQuestions() async {
    _isLoading = true;
    notifyListeners();

    final path = _assetPathFor(testType);
    final jsonString = await rootBundle.loadString(path);
    final List<dynamic> list = json.decode(jsonString) as List<dynamic>;

    // JSON → Question
    _questions = list
        .map((e) => Question.fromJson(e as Map<String, dynamic>))
        .toList();

    // isCritical フラグだけ別管理
    _criticalFlags = list.map((e) {
      final m = (e is Map<String, dynamic>) ? e : <String, dynamic>{};
      final raw = m['isCritical'];
      if (raw is bool) return raw;
      if (raw is String) {
        final s = raw.toLowerCase();
        return s == 'true' || s == '1' || s == 'yes';
      }
      if (raw is num) return raw != 0;
      return false;
    }).toList();

    _isLoading = false;
    notifyListeners();

    // 最初の質問を読み上げ
    speakQuestion();
  }

  /* ----------------------------- 進行・採点 ------------------------------ */

  // 現在の質問を読み上げ
  void speakQuestion() {
    if (_questions.isNotEmpty &&
        _currentQuestionIndex >= 0 &&
        _currentQuestionIndex < _questions.length) {
      _flutterTts.speak(_questions[_currentQuestionIndex].text);
    }
  }

  // 回答処理（Yes/No ボタンなどから呼ぶ想定）
  void answerQuestion(BuildContext context, {required bool isYes}) {
    if (_questions.isEmpty) return;

    final isCritical = (_currentQuestionIndex >= 0 &&
            _currentQuestionIndex < _criticalFlags.length)
        ? _criticalFlags[_currentQuestionIndex]
        : false;

    // M-CHAT の採点ルール：
    // - 重要質問(isCritical)で「いいえ」→ +1
    // - それ以外の質問で「はい」→ +1
    if ((isCritical && !isYes) || (!isCritical && isYes)) {
      _score++;
    }

    // 次へ
    if (_currentQuestionIndex < _questions.length - 1) {
      _currentQuestionIndex++;
      if (pageController.hasClients) {
        pageController.nextPage(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeIn,
        );
      }
      notifyListeners();
      speakQuestion();
    } else {
      // 最後の質問 → 結果画面へ
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) =>
              ResultScreen(score: _score, totalQuestions: _questions.length, testType: 'general'),
        ),
      );
    }
  }

  // PageView のページ変更時に呼ばれる
  void onPageChanged(int index) {
    _currentQuestionIndex = index;
    speakQuestion();
    notifyListeners();
  }

  // クイズ全体をリセット
  void resetQuiz() {
    _score = 0;
    _currentQuestionIndex = 0;
    if (pageController.hasClients) {
      pageController.jumpToPage(0);
    }
    notifyListeners();
    speakQuestion();
  }

  @override
  void dispose() {
    _flutterTts.stop();
    pageController.dispose();
    super.dispose();
  }
}
