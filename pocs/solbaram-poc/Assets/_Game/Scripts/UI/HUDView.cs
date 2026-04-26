using TMPro;
using UnityEngine;

/// <summary>
/// 자원 HUD 텍스트를 표시하는 View 컴포넌트.
/// MainVillageScene의 Canvas 아래에 배치하고 TMP_Text를 Inspector에서 연결한다.
/// Awake에서 UIManager에 자신을 등록한다.
/// </summary>
public class HUDView : MonoBehaviour
{
    [Header("자원 HUD 텍스트 (TMP_Text)")]
    [SerializeField] private TMP_Text foodText;     // 식량(도토리) 표시
    [SerializeField] private TMP_Text woodText;     // 나무(신목재) 표시

    [Header("생산 속도 표시 (선택)")]
    [SerializeField] private TMP_Text foodRateText;
    [SerializeField] private TMP_Text woodRateText;

    private void Awake()
    {
        AutoFindReferences();

        // UIManager에 자신을 등록해 자원 변경 이벤트를 받는다
        if (UIManager.Instance != null)
        {
            UIManager.Instance.RegisterHUDView(this);
        }
    }

    private void AutoFindReferences()
    {
        // Inspector 미연결 시 자식에서 이름으로 자동 탐색 (Editor 자동 셋업 호환)
        if (foodText == null) foodText = transform.Find("FoodText")?.GetComponent<TMP_Text>();
        if (woodText == null) woodText = transform.Find("WoodText")?.GetComponent<TMP_Text>();
    }

    private void Start()
    {
        AutoFindReferences();

        // UIManager가 아직 없는 경우 대비해 Start에서도 등록 시도
        if (UIManager.Instance != null)
        {
            UIManager.Instance.RegisterHUDView(this);
        }

        // 초기 값 표시
        RefreshAll();
    }

    /// <summary>
    /// 특정 자원 종류의 텍스트를 갱신한다.
    /// UIManager.OnResourceChanged 이벤트에서 호출된다.
    /// </summary>
    public void UpdateResourceText(ResourceType type, float value)
    {
        switch (type)
        {
            case ResourceType.Food:
                if (foodText != null)
                    foodText.text = $"도토리: {value:F0}";
                break;
            case ResourceType.Wood:
                if (woodText != null)
                    woodText.text = $"신목재: {value:F0}";
                break;
        }
    }

    private void RefreshAll()
    {
        if (ResourceManager.Instance == null) return;

        foreach (ResourceType type in System.Enum.GetValues(typeof(ResourceType)))
        {
            float val = ResourceManager.Instance.GetResource(type);
            UpdateResourceText(type, val);
        }
    }

    private void Update()
    {
        // 생산 속도 표시는 매 프레임 갱신하지 않고 1초마다 갱신 (성능)
        updateTimer += Time.deltaTime;
        if (updateTimer >= 1f)
        {
            updateTimer = 0f;
            RefreshAll();
        }
    }

    private float updateTimer = 0f;
}
