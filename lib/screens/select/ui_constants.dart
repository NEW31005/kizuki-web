// UI定数 - 横リストとカードの統一サイズ
const double kCardWidth = 176;         // そのまま

// 行の高さ（各横リストの"1段"の高さ）をさらに短く
const double kRowHeight = 248;         // 260 → 248  ←★さらに12pxだけ詰める（溢れたら252に戻してOK）

// タイトルは3行固定のまま、行高をさらにタイト
const double kTitleLines = 3;          // タイトルは3行固定
const double kTitleBlockHeight = 54;   // 56 → 54（タイトル3行分の枠をさらにタイト）
const double kSubtitleHeight = 14;     // 16 → 14

// チップ段の高さをさらに下げる
const double kChipRowHeight = 22;      // 24 → 22
const double kBadgeRowHeight = 20;     // 22 → 20

// 余白（上下の"間"）をさらに詰める
const double kChipRowGapTop = 4;       // 6 → 4（さらに-2で相殺）
const double kChipRowGapMiddle = 6;    // 8 → 6

// カード内パディング
const double kCardPaddingTop = 4;      // 8 → 4（上の詰めを-4で相殺）
const double kCardPaddingSide = 10;    // 据え置き
const double kCardPaddingBottom = 4;   // ← "下だけ"さらに2px削る（見た目のだぶつきを解消）

// 追加：カード自体の固定身長（内容ちょうど＋α）
const double kCardHeight = 220;        // 目安：内容総和(約208)＋マージン少々

// アイコンの直径（見栄えが良い最小の"効く"サイズ）
const double kHeroIconSize = 44;       // 32 → 44（見栄えが良い最小の"効く"サイズ）
const double kIconTitleGap = 10;       // 4 → 10（画像→タイトルの間を広げる）

// 配色定数
const double kCardBgOpacity = 0.06;    // ← 0.10前後から"ぐっと薄く"
const double kIconBgOpacity = 0.12;    // アイコン丸の淡色

// Proロゼット（右上・はみ出しOK）
const double kProRosetteSize = 44;      // 表示サイズ
const double kProRosetteTop  = -6;      // 貼り出し（マイナス＝外へ）
const double kProRosetteRight = -2;

// 角掛けフラッグ（カード内に収める）
const double kRibbonInsetTop  = 10;     // 上からの内側オフセット
const double kRibbonInsetLeft = 10;     // 左からの内側オフセット
const double kRibbonWidth     = 112;    // リボン長（カード幅より小さく）
const double kRibbonHeight    = 28;     // 高さ
const double kRibbonAngleRad  = -0.75;  // 斜め角度（左上→右下）
const double kRibbonTextSize  = 12;     // 指定フォントサイズ
