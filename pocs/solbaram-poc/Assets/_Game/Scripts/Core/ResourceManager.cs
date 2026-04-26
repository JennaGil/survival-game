using System;
using System.Collections.Generic;
using UnityEngine;

/// <summary>
/// 자원(식량·나무) 2종의 자동 누적, 오프라인 정산, Add/Spend를 담당한다.
/// 자원 변경 시 OnResourceChanged 이벤트로 UIManager에 브로드캐스트한다.
/// </summary>
public class ResourceManager : MonoBehaviour
{
    public static ResourceManager Instance { get; private set; }

    // 오프라인 누적 최대 시간 (8시간)
    public const float OFFLINE_CAP_HOURS = 8f;

    // 자원 종류별 현재 보유량
    private Dictionary<ResourceType, float> resources = new Dictionary<ResourceType, float>();

    // 자원 종류별 초당 생산량 (BuildingManager에서 등록)
    private Dictionary<ResourceType, float> productionRates = new Dictionary<ResourceType, float>();

    // 자원 최대 저장량 (PoC: 고정값)
    private const float MAX_FOOD = 9999f;
    private const float MAX_WOOD = 9999f;

    /// <summary>자원 변경 이벤트. (자원 종류, 현재 값)</summary>
    public event Action<ResourceType, float> OnResourceChanged;

    private void Awake()
    {
        if (Instance != null && Instance != this)
        {
            Destroy(gameObject);
            return;
        }
        Instance = this;
        DontDestroyOnLoad(gameObject);

        // 초기값 설정
        resources[ResourceType.Food] = 0f;
        resources[ResourceType.Wood] = 0f;
        productionRates[ResourceType.Food] = 0f;
        productionRates[ResourceType.Wood] = 0f;
    }

    private void Update()
    {
        // 매 프레임 자동 누적
        AccumulateResources(Time.deltaTime);
    }

    /// <summary>
    /// 시간(초)에 비례해 자원을 자동으로 누적시킨다.
    /// </summary>
    private void AccumulateResources(float deltaSeconds)
    {
        foreach (ResourceType type in Enum.GetValues(typeof(ResourceType)))
        {
            if (productionRates.ContainsKey(type) && productionRates[type] > 0f)
            {
                float gained = productionRates[type] * deltaSeconds;
                AddResourceInternal(type, gained, broadcast: true);
            }
        }
    }

    /// <summary>
    /// 자원을 증가시킨다. 최대치 초과 시 최대치로 고정.
    /// </summary>
    public void AddResource(ResourceType type, float amount)
    {
        AddResourceInternal(type, amount, broadcast: true);
    }

    private void AddResourceInternal(ResourceType type, float amount, bool broadcast)
    {
        if (!resources.ContainsKey(type)) resources[type] = 0f;

        float maxStorage = GetMaxStorage(type);
        resources[type] = Mathf.Clamp(resources[type] + amount, 0f, maxStorage);

        if (broadcast)
        {
            OnResourceChanged?.Invoke(type, resources[type]);
        }
    }

    /// <summary>
    /// 자원을 소비한다. 부족하면 false를 반환하고 소비하지 않는다.
    /// </summary>
    public bool SpendResource(ResourceType type, float amount)
    {
        if (!resources.ContainsKey(type)) return false;
        if (resources[type] < amount) return false;

        resources[type] -= amount;
        OnResourceChanged?.Invoke(type, resources[type]);
        return true;
    }

    /// <summary>
    /// 오프라인 경과 시간(초)에 맞게 자원을 한꺼번에 지급한다.
    /// </summary>
    public void ApplyOfflineGain(float elapsedSeconds)
    {
        foreach (ResourceType type in Enum.GetValues(typeof(ResourceType)))
        {
            float gain = GetOfflineGain(type, elapsedSeconds);
            if (gain > 0f)
            {
                AddResourceInternal(type, gain, broadcast: true);
                Debug.Log($"[ResourceManager] 오프라인 보상: {type} +{gain:F1}");
            }
        }
    }

    /// <summary>
    /// 오프라인 획득량을 계산해 반환한다 (실제 지급 없음).
    /// </summary>
    public float GetOfflineGain(ResourceType type, float elapsedSeconds)
    {
        if (!productionRates.ContainsKey(type)) return 0f;
        return productionRates[type] * elapsedSeconds;
    }

    /// <summary>
    /// BuildingManager에서 호출. 시설 업그레이드 시 생산 속도를 갱신한다.
    /// </summary>
    public void SetProductionRate(ResourceType type, float ratePerSecond)
    {
        productionRates[type] = ratePerSecond;
        Debug.Log($"[ResourceManager] 생산 속도 갱신: {type} = {ratePerSecond}/초");
    }

    public float GetResource(ResourceType type)
    {
        return resources.ContainsKey(type) ? resources[type] : 0f;
    }

    public Dictionary<string, float> GetAllResources()
    {
        var result = new Dictionary<string, float>();
        foreach (var kvp in resources)
        {
            result[kvp.Key.ToString()] = kvp.Value;
        }
        return result;
    }

    public void RestoreFromSave(GameSaveData saveData)
    {
        if (saveData == null || saveData.resources == null) return;

        var dict = saveData.resources.ToDictionary();
        foreach (var kvp in dict)
        {
            if (Enum.TryParse<ResourceType>(kvp.Key, out ResourceType type))
            {
                resources[type] = kvp.Value;
                OnResourceChanged?.Invoke(type, kvp.Value);
            }
        }
        Debug.Log("[ResourceManager] 저장 데이터 복원 완료");
    }

    private float GetMaxStorage(ResourceType type)
    {
        switch (type)
        {
            case ResourceType.Food: return MAX_FOOD;
            case ResourceType.Wood: return MAX_WOOD;
            default: return 9999f;
        }
    }
}

/// <summary>
/// PoC에서 사용하는 자원 종류 2종.
/// 본 빌드에서는 Spirit, GoblinFire 추가 예정.
/// </summary>
public enum ResourceType
{
    Food,   // 도토리 (식량)
    Wood    // 신목재 (나무)
}
