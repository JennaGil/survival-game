using System;
using UnityEngine;

/// <summary>
/// Unix timestamp 변환 및 오프라인 경과 시간 계산 유틸리티.
/// 오프라인 진행 계산에 사용된다.
/// </summary>
public static class TimeUtils
{
    private static readonly DateTime UNIX_EPOCH = new DateTime(1970, 1, 1, 0, 0, 0, DateTimeKind.Utc);

    /// <summary>
    /// 현재 시각을 Unix timestamp (초)로 반환한다.
    /// </summary>
    public static long GetCurrentUnixTimestamp()
    {
        return (long)(DateTime.UtcNow - UNIX_EPOCH).TotalSeconds;
    }

    /// <summary>
    /// Unix timestamp (초)를 DateTime으로 변환한다.
    /// </summary>
    public static DateTime UnixTimestampToDateTime(long timestamp)
    {
        return UNIX_EPOCH.AddSeconds(timestamp);
    }

    /// <summary>
    /// 마지막 저장 시각으로부터 현재까지의 경과 시간(초)을 계산한다.
    /// 음수 반환 시 (시계가 거꾸로 갔을 때) 0으로 보정.
    /// </summary>
    public static float GetOfflineSeconds(long lastSaveTimestamp)
    {
        if (lastSaveTimestamp <= 0) return 0f;

        long now = GetCurrentUnixTimestamp();
        float elapsed = (float)(now - lastSaveTimestamp);

        // 시계 역행 또는 잘못된 저장값 방어
        if (elapsed < 0f)
        {
            Debug.LogWarning($"[TimeUtils] 경과 시간이 음수입니다 ({elapsed}초). 0으로 보정.");
            return 0f;
        }

        return elapsed;
    }

    /// <summary>
    /// 초(float)를 "N시간 M분 S초" 형식의 문자열로 변환한다.
    /// UI 표시에 사용.
    /// </summary>
    public static string FormatSeconds(float seconds)
    {
        int totalSec = Mathf.FloorToInt(seconds);
        int hours = totalSec / 3600;
        int minutes = (totalSec % 3600) / 60;
        int secs = totalSec % 60;

        if (hours > 0)
            return $"{hours}시간 {minutes}분";
        if (minutes > 0)
            return $"{minutes}분 {secs}초";
        return $"{secs}초";
    }
}
