// 変更点：ScreeningCardモデルに表示用フィールド（displayTitle, displaySubtitle）を追加
// 検証：enumのfromJsonで大小文字寛容な解析、型安全性確保、後方互換性
// ロールバック：displayTitle, displaySubtitleフィールドを削除



enum Target { adult, child }
enum Genre { a, b, c, d }
enum Tier { free, pro }
enum Variant { simple, full }

class ScreeningCard {
  final String id;
  final String title;
  final String description;
  final String? imagePath;
  final Target target;
  final Genre genre;
  final Tier tier;
  final Variant variant;
  final int order;
  final String? navTargetRoute;
  final Map<String, dynamic>? navTargetArgs;
  final int questionCount;
  final int estimatedTime;
  final String resultExplanation;
  final String evidence;
  final String disclaimer;
  final String? displayTitle;
  final String? displaySubtitle;
  final String? ageHint;
  final int version;

  const ScreeningCard({
    required this.id,
    required this.title,
    required this.description,
    this.imagePath,
    required this.target,
    required this.genre,
    required this.tier,
    required this.variant,
    required this.order,
    this.navTargetRoute,
    this.navTargetArgs,
    required this.questionCount,
    required this.estimatedTime,
    required this.resultExplanation,
    required this.evidence,
    required this.disclaimer,
    this.displayTitle,
    this.displaySubtitle,
    this.ageHint,
    required this.version,
  });

  factory ScreeningCard.fromJson(Map<String, dynamic> json) {
    return ScreeningCard(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      imagePath: json['imagePath'] as String?,
      target: Target.values.firstWhere(
        (e) => e.name.toLowerCase() == (json['target'] as String).toLowerCase(),
      ),
      genre: Genre.values.firstWhere(
        (e) => e.name.toLowerCase() == (json['genre'] as String).toLowerCase(),
      ),
      tier: Tier.values.firstWhere(
        (e) => e.name.toLowerCase() == (json['tier'] as String).toLowerCase(),
      ),
      variant: Variant.values.firstWhere(
        (e) => e.name.toLowerCase() == (json['variant'] as String).toLowerCase(),
      ),
      order: json['order'] as int,
      navTargetRoute: json['navTargetRoute'] as String?,
      navTargetArgs: json['navTargetArgs'] as Map<String, dynamic>?,
      questionCount: json['questionCount'] as int,
      estimatedTime: json['estimatedTime'] as int,
      resultExplanation: json['resultExplanation'] as String,
      evidence: json['evidence'] as String,
      disclaimer: json['disclaimer'] as String,
      displayTitle: json['displayTitle'] as String?,
      displaySubtitle: json['displaySubtitle'] as String?,
      ageHint: json['ageHint'] as String?,
      version: json['version'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'imagePath': imagePath,
      'target': target.name,
      'genre': genre.name,
      'tier': tier.name,
      'variant': variant.name,
      'order': order,
      'navTargetRoute': navTargetRoute,
      'navTargetArgs': navTargetArgs,
      'questionCount': questionCount,
      'estimatedTime': estimatedTime,
      'resultExplanation': resultExplanation,
      'evidence': evidence,
      'disclaimer': disclaimer,
      'displayTitle': displayTitle,
      'displaySubtitle': displaySubtitle,
      'ageHint': ageHint,
      'version': version,
    };
  }
}

class ScreeningCardsData {
  final int version;
  final List<ScreeningCard> items;

  const ScreeningCardsData({
    required this.version,
    required this.items,
  });

  factory ScreeningCardsData.fromJson(Map<String, dynamic> json) {
    return ScreeningCardsData(
      version: json['version'] as int,
      items: (json['items'] as List<dynamic>)
          .map((item) => ScreeningCard.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'version': version,
      'items': items.map((item) => item.toJson()).toList(),
    };
  }
}
