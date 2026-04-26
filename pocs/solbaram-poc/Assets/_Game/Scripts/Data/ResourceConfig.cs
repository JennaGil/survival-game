using UnityEngine;

/// <summary>
/// 자원 전역 설정 ScriptableObject.
/// 오프라인 누적 최대 시간, 자원 종류별 표시 이름 등을 정의한다.
/// Unity 에디터: Assets/_Game/ScriptableObjects/Resources/ResourceConfig_Default.asset
/// </summary>
[CreateAssetMenu(menuName = "솔바람골/자원 설정", fileName = "ResourceConfig_Default")]
public class ResourceConfig : ScriptableObject
{
    [Header("오프라인 누적 설정")]
    [Tooltip("오프라인으로 쌓일 수 있는 최대 시간 (시간 단위). 기본: 8시간")]
    public float offlineCapHours = 8f;

    [Header("자원 종류 설정")]
    public ResourceTypeConfig[] resourceTypes;

    // ------------------------------------------------------------------
    // 코드 기반 기본값 생성
    // ------------------------------------------------------------------
    public static ResourceConfig CreateDefault()
    {
        var config = ScriptableObject.CreateInstance<ResourceConfig>();
        config.offlineCapHours = 8f;
        config.resourceTypes = new ResourceTypeConfig[]
        {
            new ResourceTypeConfig
            {
                type = ResourceType.Food,
                displayName = "도토리",
                initialAmount = 50f,
                maxStorage = 9999f
            },
            new ResourceTypeConfig
            {
                type = ResourceType.Wood,
                displayName = "신목재",
                initialAmount = 30f,
                maxStorage = 9999f
            }
        };
        return config;
    }
}

/// <summary>
/// 자원 종류별 설정. 직렬화 가능.
/// </summary>
[System.Serializable]
public struct ResourceTypeConfig
{
    public ResourceType type;
    public string displayName;  // 예: "도토리", "신목재"
    public float initialAmount; // 새 게임 시작 시 초기 보유량
    public float maxStorage;    // 최대 저장량
}
