using System.Collections.Generic;
using UnityEngine;

/// <summary>
/// 시설 2종(도토리밭·신나무숲)의 건설/업그레이드와 생산 속도 등록을 담당한다.
/// 레벨업 시 ResourceManager에 생산 속도를 재등록한다.
/// </summary>
public class BuildingManager : MonoBehaviour
{
    public static BuildingManager Instance { get; private set; }

    // 시설 현재 레벨. 키 = buildingId
    private Dictionary<string, int> buildingLevels = new Dictionary<string, int>();

    // 시설 데이터 (Inspector 또는 코드에서 초기화)
    [Header("시설 데이터 (ScriptableObject)")]
    [SerializeField] private BuildingData acornFarmData;
    [SerializeField] private BuildingData spiritTreeData;

    private List<BuildingData> allBuildings = new List<BuildingData>();

    private void Awake()
    {
        if (Instance != null && Instance != this)
        {
            Destroy(gameObject);
            return;
        }
        Instance = this;
        DontDestroyOnLoad(gameObject);
    }

    private void Start()
    {
        // ScriptableObject가 Inspector에 연결되지 않은 경우 코드에서 기본값 생성
        if (acornFarmData == null) acornFarmData = BuildingData.CreateAcornFarm();
        if (spiritTreeData == null) spiritTreeData = BuildingData.CreateSpiritTree();

        allBuildings.Add(acornFarmData);
        allBuildings.Add(spiritTreeData);

        // 초기 레벨 설정 (저장 데이터가 없는 경우 레벨 1로 시작)
        foreach (var bd in allBuildings)
        {
            if (!buildingLevels.ContainsKey(bd.buildingId))
            {
                buildingLevels[bd.buildingId] = 1;
            }
        }

        // 현재 레벨에 맞는 생산 속도 등록
        RefreshAllProductionRates();
    }

    /// <summary>
    /// 업그레이드 가능 여부 확인 후 레벨업을 시도한다.
    /// 비용 소비 → 레벨 증가 → 생산 속도 갱신 순서로 진행.
    /// </summary>
    public bool TryUpgrade(string buildingId)
    {
        BuildingData data = GetBuildingData(buildingId);
        if (data == null)
        {
            Debug.LogWarning($"[BuildingManager] 알 수 없는 시설: {buildingId}");
            return false;
        }

        int currentLevel = GetBuildingLevel(buildingId);

        // 최대 레벨 확인
        if (currentLevel >= data.maxLevel)
        {
            Debug.Log($"[BuildingManager] {data.displayName}은 이미 최대 레벨({data.maxLevel})입니다.");
            return false;
        }

        // 업그레이드 비용 확인 (배열 인덱스 = 레벨 - 1, 현재 레벨에서 다음 레벨로 올리는 비용)
        ResourceCost cost = data.upgradeCosts[currentLevel - 1];

        if (!ResourceManager.Instance.SpendResource(cost.type, cost.amount))
        {
            Debug.Log($"[BuildingManager] 자원 부족: {cost.type} {cost.amount} 필요");
            return false;
        }

        // 레벨업
        buildingLevels[buildingId] = currentLevel + 1;
        Debug.Log($"[BuildingManager] {data.displayName} 레벨업: {currentLevel} → {currentLevel + 1}");

        // 생산 속도 갱신
        RefreshProductionRate(data);
        return true;
    }

    public int GetBuildingLevel(string buildingId)
    {
        return buildingLevels.ContainsKey(buildingId) ? buildingLevels[buildingId] : 0;
    }

    public BuildingData GetBuildingData(string buildingId)
    {
        return allBuildings.Find(b => b.buildingId == buildingId);
    }

    public List<BuildingData> GetAllBuildings()
    {
        return allBuildings;
    }

    public Dictionary<string, int> GetAllBuildingLevels()
    {
        return new Dictionary<string, int>(buildingLevels);
    }

    public void RestoreFromSave(GameSaveData saveData)
    {
        if (saveData == null || saveData.buildingLevels == null) return;

        var dict = saveData.buildingLevels.ToDictionary();
        foreach (var kvp in dict)
        {
            buildingLevels[kvp.Key] = kvp.Value;
        }

        // Start()가 이미 실행된 경우에만 즉시 속도 갱신
        if (allBuildings.Count > 0)
        {
            RefreshAllProductionRates();
        }
        Debug.Log("[BuildingManager] 저장 데이터 복원 완료");
    }

    /// <summary>
    /// 시설 데이터와 현재 레벨을 바탕으로 ResourceManager에 생산 속도를 등록한다.
    /// </summary>
    private void RefreshProductionRate(BuildingData data)
    {
        if (ResourceManager.Instance == null) return;

        int level = GetBuildingLevel(data.buildingId);
        if (level <= 0) return;

        // productionPerSecond[0] = 레벨1 생산량, [1] = 레벨2, [2] = 레벨3
        int rateIndex = Mathf.Clamp(level - 1, 0, data.productionPerSecond.Length - 1);
        float rate = data.productionPerSecond[rateIndex];

        // 같은 자원 종류의 여러 시설은 누적이 아니라 각 시설별로 별도 관리해야 하지만,
        // PoC에서는 2종 시설이 서로 다른 자원을 생산하므로 단순 SetProductionRate 사용
        ResourceManager.Instance.SetProductionRate(data.producedResource, rate);
    }

    private void RefreshAllProductionRates()
    {
        foreach (var data in allBuildings)
        {
            RefreshProductionRate(data);
        }
    }

    /// <summary>
    /// 현재 레벨에서 다음 레벨로 업그레이드하는 데 필요한 비용을 반환한다.
    /// 최대 레벨이면 null 반환.
    /// </summary>
    public ResourceCost? GetUpgradeCost(string buildingId)
    {
        BuildingData data = GetBuildingData(buildingId);
        if (data == null) return null;

        int currentLevel = GetBuildingLevel(buildingId);
        if (currentLevel >= data.maxLevel) return null;

        int costIndex = Mathf.Clamp(currentLevel - 1, 0, data.upgradeCosts.Length - 1);
        return data.upgradeCosts[costIndex];
    }
}
