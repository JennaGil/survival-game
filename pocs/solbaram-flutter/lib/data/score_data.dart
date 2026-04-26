/// 게임 세이브 모델 (직렬화 가능) — PoC v2.
///
/// shared_preferences 의 단일 키 (`game_save`) 에 JSON 문자열로 저장된다.
/// v1 의 자원·시설 데이터는 모두 제거. v2 는 점수·완료 미니게임·호감도만.
///
/// Spring 비유: Jackson `@JsonSerialize` 모델. Dart 는 reflection 기반 자동
/// 직렬화가 약해 [toJson] / [fromJson] 을 직접 작성한다.
class ScoreData {
  /// 누적 총점. 미니게임 클리어 시마다 점수가 누적된다.
  final int totalScore;

  /// 클리어한 미니게임 id 누적 리스트 (도감 stamp).
  /// 같은 미니게임을 여러 번 클리어해도 매번 append (V-06 재플레이 측정용).
  final List<String> completedMinigames;

  /// 떡쇠 호감도 (0~100). 완료 시 +1. PoC 단순 구현.
  final int dokkaebiAffection;

  /// 마지막 저장 시각 (epoch millis). PoC v2 는 오프라인 정산 X,
  /// 그러나 데이터 정합성·디버깅용으로 유지.
  final int lastSaveTimestamp;

  ScoreData({
    required this.totalScore,
    required this.completedMinigames,
    required this.dokkaebiAffection,
    required this.lastSaveTimestamp,
  });

  /// 신규 유저 기본값.
  factory ScoreData.empty() {
    return ScoreData(
      totalScore: 0,
      completedMinigames: const [],
      dokkaebiAffection: 0,
      lastSaveTimestamp: DateTime.now().millisecondsSinceEpoch,
    );
  }

  ScoreData copyWith({
    int? totalScore,
    List<String>? completedMinigames,
    int? dokkaebiAffection,
    int? lastSaveTimestamp,
  }) {
    return ScoreData(
      totalScore: totalScore ?? this.totalScore,
      completedMinigames: completedMinigames ?? this.completedMinigames,
      dokkaebiAffection: dokkaebiAffection ?? this.dokkaebiAffection,
      lastSaveTimestamp: lastSaveTimestamp ?? this.lastSaveTimestamp,
    );
  }

  Map<String, dynamic> toJson() => {
        'totalScore': totalScore,
        'completedMinigames': completedMinigames,
        'dokkaebiAffection': dokkaebiAffection,
        'lastSaveTimestamp': lastSaveTimestamp,
      };

  factory ScoreData.fromJson(Map<String, dynamic> json) {
    return ScoreData(
      totalScore: (json['totalScore'] as num?)?.toInt() ?? 0,
      completedMinigames: ((json['completedMinigames'] as List?) ?? const [])
          .map((e) => e.toString())
          .toList(),
      dokkaebiAffection: (json['dokkaebiAffection'] as num?)?.toInt() ?? 0,
      lastSaveTimestamp: (json['lastSaveTimestamp'] as num?)?.toInt() ??
          DateTime.now().millisecondsSinceEpoch,
    );
  }
}
