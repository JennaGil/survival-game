using UnityEngine;
using UnityEngine.SceneManagement;

/// <summary>
/// 게임 진입점. BootScene에서 생성되어 전체 생명주기 동안 유지된다.
/// 매니저 초기화 순서: SaveManager → ResourceManager → BuildingManager → UIManager
/// </summary>
public class GameManager : MonoBehaviour
{
    public static GameManager Instance { get; private set; }

    // BootScene에서 씬에 배치된 매니저 컴포넌트들을 Inspector에서 연결
    [Header("매니저 참조")]
    [SerializeField] private SaveManager saveManager;
    [SerializeField] private ResourceManager resourceManager;
    [SerializeField] private BuildingManager buildingManager;

    private void Awake()
    {
        if (Instance != null && Instance != this)
        {
            Destroy(gameObject);
            return;
        }
        Instance = this;
        DontDestroyOnLoad(gameObject);

        // Inspector에서 안 연결됐으면 같은 GameObject에서 자동으로 찾는다.
        if (saveManager == null) saveManager = GetComponent<SaveManager>();
        if (resourceManager == null) resourceManager = GetComponent<ResourceManager>();
        if (buildingManager == null) buildingManager = GetComponent<BuildingManager>();
    }

    private void Start()
    {
        InitializeGame();
    }

    /// <summary>
    /// 게임 초기화 순서를 관리한다.
    /// 저장 데이터 로드 → 자원 복원 → 오프라인 정산 → 메인 씬 전환
    /// </summary>
    private void InitializeGame()
    {
        Debug.Log("[GameManager] 솔바람골 초기화 시작");

        // 1. 저장 데이터 로드
        GameSaveData saveData = saveManager.Load();

        // 2. 자원 복원
        resourceManager.RestoreFromSave(saveData);

        // 3. 시설 레벨 복원
        buildingManager.RestoreFromSave(saveData);

        // 4. 오프라인 진행 정산
        if (saveManager.HasSaveFile())
        {
            float offlineSeconds = TimeUtils.GetOfflineSeconds(saveData.lastSaveTimestamp);
            float cappedSeconds = Mathf.Min(offlineSeconds, ResourceManager.OFFLINE_CAP_HOURS * 3600f);

            if (cappedSeconds > 0f)
            {
                resourceManager.ApplyOfflineGain(cappedSeconds);
                Debug.Log($"[GameManager] 오프라인 {cappedSeconds / 60f:F1}분 진행 정산 완료");
            }
        }

        // 5. 메인 마을 씬으로 전환
        Debug.Log("[GameManager] MainVillageScene 로딩");
        SceneManager.LoadScene("MainVillageScene");
    }

    /// <summary>
    /// 앱이 백그라운드로 전환될 때 자동 저장
    /// </summary>
    private void OnApplicationPause(bool pauseStatus)
    {
        if (pauseStatus)
        {
            SaveGame();
        }
    }

    private void OnApplicationQuit()
    {
        SaveGame();
    }

    public void SaveGame()
    {
        GameSaveData data = new GameSaveData();
        data.lastSaveTimestamp = TimeUtils.GetCurrentUnixTimestamp();
        data.resources.FromDictionary(resourceManager.GetAllResources());
        data.buildingLevels.FromDictionary(buildingManager.GetAllBuildingLevels());

        saveManager.Save(data);
        Debug.Log("[GameManager] 게임 저장 완료");
    }
}
