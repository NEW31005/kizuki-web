

// 変更点：横リストの行コンテナ高さを220に変更、カード間隔を12に調整
// 検証：Target固定表示、A〜D縦セクション×横スクロール、新しいUIデザイン
// ロールバック：元のタブ付きデザインに戻す

import 'package:flutter/material.dart';
import 'package:kizuki_checker/data/screenings_catalog.dart';
import 'package:kizuki_checker/models/screening_card.dart';
import 'package:kizuki_checker/screens/select/widgets/screening_card_widget.dart';
import 'package:kizuki_checker/screens/select/widgets/section_header_pill.dart';
import 'package:kizuki_checker/screens/select/ui_constants.dart';

class ScreeningSelectScreen extends StatefulWidget {
  final Target target;

  const ScreeningSelectScreen({
    super.key,
    required this.target,
  });

  @override
  State<ScreeningSelectScreen> createState() => _ScreeningSelectScreenState();
}

class _ScreeningSelectScreenState extends State<ScreeningSelectScreen> {
  List<ScreeningCard> _cards = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });

      final cards = widget.target == Target.adult
          ? await ScreeningsCatalog.getAdultCards()
          : await ScreeningsCatalog.getChildCards();

      setState(() {
        _cards = cards;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'データの読み込みに失敗しました: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.target == Target.adult ? '大人用スクリーニング' : '子ども用スクリーニング';
    
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: Colors.blue[600],
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? _buildErrorWidget()
              : _buildContent(),
    );
  }

  Widget _buildErrorWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            _errorMessage!,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _loadData,
            child: const Text('再試行'),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    return RefreshIndicator(
      onRefresh: _loadData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // セクションA
            _buildGenreSection('セクションA', Genre.a),
            const SizedBox(height: 16),
            
            // セクションB
            _buildGenreSection('セクションB', Genre.b),
            const SizedBox(height: 16),
            
            // セクションC
            _buildGenreSection('セクションC', Genre.c),
            const SizedBox(height: 16),
            
            // セクションD
            _buildGenreSection('セクションD', Genre.d),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildGenreSection(String title, Genre genre) {
    final genreCards = ScreeningsCatalog.getCardsByGenre(_cards, genre);
    
    if (genreCards.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeaderPill(
          text: _getGenreLabel(genre),
          color: _getGenreColor(context, genre),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: kRowHeight,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            primary: false,
            physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: genreCards.length,
            itemBuilder: (context, index) {
              final card = genreCards[index];
              final genreColor = _getGenreColor(context, genre);
              return Padding(
                padding: EdgeInsets.only(right: index == genreCards.length - 1 ? 0 : 12),
                                    child: ConstrainedBox(
                      constraints: const BoxConstraints.tightFor(
                        width: kCardWidth,
                        height: kCardHeight,   // ← カードの背丈を明示
                      ),
                      child: ScreeningCardWidget(
                        card: card,
                        tint: genreColor,
                      ),
                    ),
              );
            },
          ),
        ),
      ],
    );
  }

  String _getGenreLabel(Genre genre) {
    // Target × Genre ごとのセクションタイトル辞書
    final sectionTitles = {
      Target.child: {
        Genre.a: '発達の気づき',
        Genre.b: '学習発達の気づき',
        Genre.c: '病気の気づき',
        Genre.d: 'その他の気づき',
      },
      Target.adult: {
        Genre.a: '発達の気づき',
        Genre.b: '生活・心理の気づき',
        Genre.c: '学習の気づき',
        Genre.d: 'その他の気づき',
      },
    };
    
    return sectionTitles[widget.target]?[genre] ?? 'セクション${genre.name.toUpperCase()}';
  }

  Color _getGenreColor(BuildContext context, Genre genre) {
    // Target × Genre ごとの色分け
    final colorMap = {
      Target.child: {
        Genre.a: Colors.purple[400]!,
        Genre.b: Colors.green[400]!,
        Genre.c: Colors.orange[400]!,
        Genre.d: Colors.yellow[600]!,
      },
      Target.adult: {
        Genre.a: Colors.purple[400]!,
        Genre.b: Colors.blue[400]!,
        Genre.c: Colors.green[400]!,
        Genre.d: Colors.yellow[600]!,
      },
    };
    
    return colorMap[widget.target]?[genre] ?? Colors.grey[400]!;
  }
}
