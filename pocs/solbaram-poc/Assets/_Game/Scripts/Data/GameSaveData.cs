using System.Collections.Generic;

/// <summary>
/// 저장/불러오기에 사용되는 게임 상태 데이터 클래스.
/// JsonUtility.ToJson/FromJson 호환을 위해 [System.Serializable] 필수.
/// Dictionary는 JsonUtility가 직렬화하지 못하므로 List + wrapper 사용.
/// </summary>
[System.Serializable]
public class GameSaveData
{
    /// <summary>마지막 저장 시각 (Unix timestamp, 초)</summary>
    public long lastSaveTimestamp;

    /// <summary>자원 보유량 (ResourceType enum 이름 → 수량)</summary>
    public ResourceList resources = new ResourceList();

    /// <summary>시설 레벨 (buildingId → 레벨)</summary>
    public BuildingLevelList buildingLevels = new BuildingLevelList();

    // ------------------------------------------------------------------
    // JsonUtility는 Dictionary를 직렬화하지 않으므로
    // List<KVP> 형태의 wrapper를 사용한다.
    // 코드에서는 Dictionary처럼 접근하기 위해 wrapper에 변환 메서드 제공.
    // ------------------------------------------------------------------

    // 편의 프로퍼티: Dictionary처럼 접근
    public Dictionary<string, float> GetResourceDictionary() => resources.ToDictionary();
    public Dictionary<string, int> GetBuildingLevelDictionary() => buildingLevels.ToDictionary();
}

// ------------------------------------------------------------------
// JSON 직렬화 가능한 Key-Value 리스트 wrapper
// ------------------------------------------------------------------

[System.Serializable]
public class ResourceList
{
    public List<StringFloatPair> items = new List<StringFloatPair>();

    public Dictionary<string, float> ToDictionary()
    {
        var dict = new Dictionary<string, float>();
        foreach (var item in items)
            dict[item.key] = item.value;
        return dict;
    }

    public void FromDictionary(Dictionary<string, float> dict)
    {
        items.Clear();
        foreach (var kvp in dict)
            items.Add(new StringFloatPair { key = kvp.Key, value = kvp.Value });
    }
}

[System.Serializable]
public class BuildingLevelList
{
    public List<StringIntPair> items = new List<StringIntPair>();

    public Dictionary<string, int> ToDictionary()
    {
        var dict = new Dictionary<string, int>();
        foreach (var item in items)
            dict[item.key] = item.value;
        return dict;
    }

    public void FromDictionary(Dictionary<string, int> dict)
    {
        items.Clear();
        foreach (var kvp in dict)
            items.Add(new StringIntPair { key = kvp.Key, value = kvp.Value });
    }
}

[System.Serializable]
public class StringFloatPair
{
    public string key;
    public float value;
}

[System.Serializable]
public class StringIntPair
{
    public string key;
    public int value;
}
