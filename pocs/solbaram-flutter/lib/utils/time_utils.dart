/// 시간 관련 유틸.
class TimeUtils {
  /// 현재 시각 epoch millis.
  static int nowEpochMillis() => DateTime.now().millisecondsSinceEpoch;

  /// epoch millis 두 시점의 경과 [Duration].
  /// before > now 인 비정상 케이스는 0 반환 (시계 역행 방어).
  static Duration elapsedSince(int beforeEpochMillis) {
    final now = nowEpochMillis();
    if (beforeEpochMillis <= 0 || beforeEpochMillis > now) {
      return Duration.zero;
    }
    return Duration(milliseconds: now - beforeEpochMillis);
  }

  /// `Duration` 을 한국어 짧은 표현으로 ("1시간 23분").
  /// 다이얼로그 표시용.
  static String formatElapsedKorean(Duration elapsed) {
    if (elapsed.inSeconds < 60) {
      return '${elapsed.inSeconds}초';
    }
    if (elapsed.inMinutes < 60) {
      return '${elapsed.inMinutes}분';
    }
    if (elapsed.inHours < 24) {
      final hours = elapsed.inHours;
      final minutes = elapsed.inMinutes % 60;
      return minutes > 0 ? '$hours시간 $minutes분' : '$hours시간';
    }
    final days = elapsed.inDays;
    final hours = elapsed.inHours % 24;
    return hours > 0 ? '$days일 $hours시간' : '$days일';
  }
}
