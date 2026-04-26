using UnityEngine;

/// <summary>
/// 시설 1종의 데이터를 정의하는 ScriptableObject.
/// Unity 에디터에서 Assets/_Game/ScriptableObjects/Buildings/ 아래에 에셋으로 생성.
/// Inspector에서 직접 편집 가능. 코드 빌드 없이 밸런싱 수정 가능.
/// </summary>
[CreateAssetMenu(menuName = "솔바람골/시설 데이터", fileName = "NewBuildingData")]
public class BuildingData : ScriptableObject
{
    [Header("기본 정보")]
    public string buildingId;       // 고유 식별자 (예: "acorn_farm")
    public string displayName;      // 화면 표시 이름 (한국어, 예: "도토리밭")

    [Header("레벨 설정")]
    public int maxLevel = 3;        // PoC: 최대 레벨 3

    [Header("업그레이드 비용 (인덱스 = 현재레벨 - 1)")]
    // upgradeCosts[0] = 레벨1→2 비용, [1] = 레벨2→3 비용
    public ResourceCost[] upgradeCosts;

    [Header("자원 생산 (인덱스 = 레벨 - 1)")]
    // productionPerSecond[0] = 레벨1 생산량/초, [1] = 레벨2, [2] = 레벨3
    public float[] productionPerSecond;

    [Header("생산 자원 종류")]
    public ResourceType producedResource;

    // ------------------------------------------------------------------
    // 코드 기반 기본값 생성 (ScriptableObject를 에디터에서 생성하지 않아도 작동)
    // PoC 초기 테스트 시 사용. 에디터에서 에셋 파일 생성 후에는 Inspector 값이 우선.
    // ------------------------------------------------------------------

    /// <summary>
    /// 도토리밭 기본 데이터.
    /// 레벨1: 식량 0.5/초, 레벨2: 1.0/초, 레벨3: 2.0/초
    /// 업그레이드: 나무 소비
    /// </summary>
    public static BuildingData CreateAcornFarm()
    {
        var data = ScriptableObject.CreateInstance<BuildingData>();
        data.buildingId = "acorn_farm";
        data.displayName = "도토리밭";
        data.maxLevel = 3;
        data.producedResource = ResourceType.Food;
        data.productionPerSecond = new float[] { 0.5f, 1.0f, 2.0f };
        data.upgradeCosts = new ResourceCost[]
        {
            new ResourceCost { type = ResourceType.Wood, amount = 30f },  // 레벨1 → 레벨2
            new ResourceCost { type = ResourceType.Wood, amount = 80f }   // 레벨2 → 레벨3
        };
        return data;
    }

    /// <summary>
    /// 신나무숲 기본 데이터.
    /// 레벨1: 나무 0.3/초, 레벨2: 0.7/초, 레벨3: 1.5/초
    /// 업그레이드: 식량 소비
    /// </summary>
    public static BuildingData CreateSpiritTree()
    {
        var data = ScriptableObject.CreateInstance<BuildingData>();
        data.buildingId = "spirit_tree";
        data.displayName = "신나무숲";
        data.maxLevel = 3;
        data.producedResource = ResourceType.Wood;
        data.productionPerSecond = new float[] { 0.3f, 0.7f, 1.5f };
        data.upgradeCosts = new ResourceCost[]
        {
            new ResourceCost { type = ResourceType.Food, amount = 40f },  // 레벨1 → 레벨2
            new ResourceCost { type = ResourceType.Food, amount = 100f }  // 레벨2 → 레벨3
        };
        return data;
    }
}

/// <summary>
/// 자원 비용 구조체. 직렬화 가능하여 저장/로드에 사용된다.
/// </summary>
[System.Serializable]
public struct ResourceCost
{
    public ResourceType type;
    public float amount;
}
