using UnityEngine;

/// <summary>
/// 팝업 열기/닫기, HUD 갱신을 중앙에서 관리한다.
/// ResourceManager의 OnResourceChanged 이벤트를 구독하여 HUD를 실시간 갱신한다.
/// </summary>
public class UIManager : MonoBehaviour
{
    public static UIManager Instance { get; private set; }

    // HUDView는 씬에 배치된 컴포넌트 (씬 로드 시 FindObjectOfType으로 연결)
    private HUDView hudView;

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

    private void OnEnable()
    {
        // ResourceManager 이벤트 구독
        if (ResourceManager.Instance != null)
        {
            ResourceManager.Instance.OnResourceChanged += OnResourceChanged;
        }
    }

    private void OnDisable()
    {
        if (ResourceManager.Instance != null)
        {
            ResourceManager.Instance.OnResourceChanged -= OnResourceChanged;
        }
    }

    /// <summary>
    /// 씬 전환 후 HUDView를 새로 찾아 연결한다.
    /// MainVillageScene 로드 후 HUDView.cs에서 호출한다.
    /// </summary>
    public void RegisterHUDView(HUDView view)
    {
        hudView = view;

        // 구독 갱신 (씬 재로드 대비)
        if (ResourceManager.Instance != null)
        {
            ResourceManager.Instance.OnResourceChanged -= OnResourceChanged;
            ResourceManager.Instance.OnResourceChanged += OnResourceChanged;
        }

        // 현재 자원 값으로 즉시 갱신
        RefreshAllHUD();
    }

    private void OnResourceChanged(ResourceType type, float value)
    {
        UpdateResourceDisplay(type, value);
    }

    public void UpdateResourceDisplay(ResourceType type, float value)
    {
        if (hudView != null)
        {
            hudView.UpdateResourceText(type, value);
        }
    }

    private void RefreshAllHUD()
    {
        if (ResourceManager.Instance == null || hudView == null) return;

        foreach (ResourceType type in System.Enum.GetValues(typeof(ResourceType)))
        {
            float val = ResourceManager.Instance.GetResource(type);
            hudView.UpdateResourceText(type, val);
        }
    }
}
