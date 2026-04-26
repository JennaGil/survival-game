import 'package:flutter/foundation.dart';

import '../data/score_data.dart';
import '../utils/time_utils.dart';
import 'save_manager.dart';

/// 게임 진행·점수 누적 매니저.
///
/// - 미니게임 클리어 시 [recordMinigameClear] 호출 → 총점·완료 리스트 누적
/// - notifyListeners() 로 마을 화면·결과 화면 자동 갱신
/// - 자동 저장: 점수 변경 후 즉시 [SaveManager.save] (PoC 단순 구현)
///
/// Spring 비유: `@Service` + `@Repository` 결합. PoC 단계에선 분리 불필요.
class ScoreManager extends ChangeNotifier {
  ScoreData _data = ScoreData.empty();

  ScoreData get data => _data;

  int get totalScore => _data.totalScore;

  List<String> get completedMinigames =>
      List.unmodifiable(_data.completedMinigames);

  int get dokkaebiAffection => _data.dokkaebiAffection;

  /// 특정 미니게임 클리어 횟수 (도감 stamp 카운트).
  int clearCountFor(String minigameId) =>
      _data.completedMinigames.where((id) => id == minigameId).length;

  /// 부팅 시 저장된 데이터 복원. 없으면 empty.
  Future<void> loadFromDisk() async {
    final loaded = await SaveManager.load();
    _data = loaded ?? ScoreData.empty();
    notifyListeners();
  }

  /// 미니게임 1판 클리어 기록.
  ///
  /// - [minigameId]: e.g. `MINI_TTEOK`
  /// - [scoreEarned]: 이번 판 획득 점수 (별 점수 * 가중치 등 caller 가 계산)
  /// - [affectionDelta]: 캐릭터 호감도 증가량 (떡쇠 = 1)
  Future<void> recordMinigameClear({
    required String minigameId,
    required int scoreEarned,
    int affectionDelta = 1,
  }) async {
    final newCompleted = [..._data.completedMinigames, minigameId];
    _data = _data.copyWith(
      totalScore: _data.totalScore + scoreEarned,
      completedMinigames: newCompleted,
      dokkaebiAffection:
          (_data.dokkaebiAffection + affectionDelta).clamp(0, 100),
      lastSaveTimestamp: TimeUtils.nowEpochMillis(),
    );
    notifyListeners();
    await SaveManager.save(_data);
  }

  /// 디버그용. 저장 + 메모리 모두 리셋.
  Future<void> reset() async {
    _data = ScoreData.empty();
    notifyListeners();
    await SaveManager.clear();
  }
}
