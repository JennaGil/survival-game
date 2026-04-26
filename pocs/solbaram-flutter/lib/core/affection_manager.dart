import 'package:flutter/foundation.dart';

import 'score_manager.dart';

/// 떡쇠 호감도 → 표정·미소 빈도 변환 layer.
///
/// PoC 단순 구현:
/// - 0~9    : 'shy'    — Idle 표정에서 가끔 미소
/// - 10~29  : 'warm'   — Idle 표정에서 자주 미소 + 인사 대사 변형
/// - 30~    : 'bestie' — Idle 표정에서 항상 활짝 + 별 sparkle
///
/// 본 게임 단계에선 호감도 → 의상·대사·sprite swap 까지 확장 가능.
/// 현 단계는 ChangeNotifier 만 들고 있고 [ScoreManager] 에 의존.
class AffectionManager extends ChangeNotifier {
  AffectionManager(this._scoreManager) {
    _scoreManager.addListener(_onScoreChanged);
  }

  final ScoreManager _scoreManager;

  void _onScoreChanged() {
    // 호감도 변화는 점수 매니저에서 일어나므로 listener 만 forwarding.
    notifyListeners();
  }

  int get affection => _scoreManager.dokkaebiAffection;

  /// 호감도 등급 — UI 에서 dokkaebi 표정 mood 결정에 사용.
  AffectionTier get tier {
    final v = affection;
    if (v >= 30) return AffectionTier.bestie;
    if (v >= 10) return AffectionTier.warm;
    return AffectionTier.shy;
  }

  /// 인사 대사 (마을 화면 떡쇠 말풍선용).
  String greetingLine() {
    switch (tier) {
      case AffectionTier.shy:
        return '어이쌰! 같이 떡 만들어볼까?';
      case AffectionTier.warm:
        return '오, 또 왔구나! 떡 한 판 가자!';
      case AffectionTier.bestie:
        return '어이~ 오늘도 환영! 우리 절친 떡 짝꿍!';
    }
  }

  @override
  void dispose() {
    _scoreManager.removeListener(_onScoreChanged);
    super.dispose();
  }
}

enum AffectionTier { shy, warm, bestie }
