import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../data/score_data.dart';

/// 세이브 매니저 (정적 함수 + shared_preferences 단일 키).
///
/// - 저장: [ScoreData] → JSON string → SharedPreferences
/// - 로드: SharedPreferences → JSON string → [ScoreData]
/// - 신규 유저는 [load] 가 null 반환.
///
/// 키 (`game_save`) 는 v1 과 동일하게 유지 (인프라 재활용 원칙).
/// v1 데이터가 남아있을 경우 ScoreData.fromJson 이 default 채워 처리.
class SaveManager {
  static const String _key = 'game_save';

  /// 저장. 실패 시 false.
  static Future<bool> save(ScoreData data) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = jsonEncode(data.toJson());
      return await prefs.setString(_key, jsonString);
    } catch (e) {
      // ignore: avoid_print
      print('[SaveManager] save 실패: $e');
      return false;
    }
  }

  /// 로드. 저장 없거나 파싱 실패 시 null (신규 유저 취급).
  static Future<ScoreData?> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_key);
      if (jsonString == null || jsonString.isEmpty) return null;
      final json = jsonDecode(jsonString) as Map<String, dynamic>;
      return ScoreData.fromJson(json);
    } catch (e) {
      // ignore: avoid_print
      print('[SaveManager] load 실패 (신규 게임으로 처리): $e');
      return null;
    }
  }

  /// 디버그/리셋용. 저장 키 삭제.
  static Future<void> clear() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_key);
    } catch (e) {
      // ignore: avoid_print
      print('[SaveManager] clear 실패: $e');
    }
  }
}
