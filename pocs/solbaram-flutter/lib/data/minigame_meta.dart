import 'package:flutter/foundation.dart';

/// 미니게임 잠금·해제·준비 상태.
enum MinigameStatus {
  /// 즉시 플레이 가능.
  available,

  /// 조건부 잠금 (호감도·이전 미니게임 클리어 등). PoC 미사용.
  locked,

  /// "준비 중" placeholder. PoC 에서 빈 카드 표현.
  comingSoon,
}

/// 한 미니게임의 정적 메타데이터.
///
/// PoC 단계에선 카탈로그가 hardcode 이지만 본 게임 단계에서는 서버 download
/// (LiveOps 시즌 미니게임 추가) 로 확장 가능. 직렬화는 PoC 단계 미요구.
@immutable
class MinigameMeta {
  /// 식별자. e.g. `MINI_TTEOK`.
  final String id;

  /// 마을 메뉴 카드에 보일 한국어 이름.
  final String displayName;

  /// 호스트 캐릭터 식별자. e.g. `CHAR_DOKKAEBI_TTEOKSWE`.
  final String characterId;

  /// 1줄 소개. 마을 카드 sub-text.
  final String tagline;

  /// 잠금 상태.
  final MinigameStatus status;

  const MinigameMeta({
    required this.id,
    required this.displayName,
    required this.characterId,
    required this.tagline,
    required this.status,
  });
}

// -------- 카탈로그 (PoC v2) --------
// PoC 1순위 = MINI_TTEOK 만 available. 나머지는 "준비 중" placeholder
// (V-02 메타 이해도 측정용 — "마을 = 미니게임 메뉴" 라는 점이 자연스럽게
// 학습되는지 빈 카드로도 검증 가능).

const String kMinigameTteok = 'MINI_TTEOK';
const String kCharDokkaebiTteokswe = 'CHAR_DOKKAEBI_TTEOKSWE';

/// 02a-poc-gdd.md 3장 alias 호환용. 코드 안에서는
/// [kCharDokkaebiTteokswe] 로 통일.
const String kCharDokkaebiTteokAlias = 'CHAR_DOKKAEBI_TTEOK';

const List<MinigameMeta> kMinigameCatalog = [
  MinigameMeta(
    id: kMinigameTteok,
    displayName: '떡 만들기',
    characterId: kCharDokkaebiTteokswe,
    tagline: '떡쇠와 박자 맞춰 떡 메를 내리쳐요',
    status: MinigameStatus.available,
  ),
  MinigameMeta(
    id: 'MINI_KKACHI_DELIVERY',
    displayName: '까치 심부름',
    characterId: 'CHAR_KKACHI',
    tagline: '곧 추가됩니다',
    status: MinigameStatus.comingSoon,
  ),
  MinigameMeta(
    id: 'MINI_JANGSEUNG_GUARD',
    displayName: '장승 수문장',
    characterId: 'CHAR_JANGSEUNG',
    tagline: '곧 추가됩니다',
    status: MinigameStatus.comingSoon,
  ),
];
