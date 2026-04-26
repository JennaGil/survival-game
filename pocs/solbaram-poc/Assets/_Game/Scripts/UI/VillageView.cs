using TMPro;
using UnityEngine;
using UnityEngine.UI;

/// <summary>
/// MainVillageScene의 시설 버튼 클릭 처리와 업그레이드 UI를 담당한다.
/// 씬에 버튼 2개(도토리밭, 신나무숲)를 배치하고 Inspector에서 연결한다.
/// </summary>
public class VillageView : MonoBehaviour
{
    [Header("도토리밭 UI")]
    [SerializeField] private Button acornFarmButton;
    [SerializeField] private TMP_Text acornFarmLevelText;
    [SerializeField] private TMP_Text acornFarmCostText;

    [Header("신나무숲 UI")]
    [SerializeField] private Button spiritTreeButton;
    [SerializeField] private TMP_Text spiritTreeLevelText;
    [SerializeField] private TMP_Text spiritTreeCostText;

    // 시설 색상 블록 (Placeholder sprite 대신 색상 사각형)
    [Header("Placeholder 색상 블록 (Image 컴포넌트)")]
    [SerializeField] private Image acornFarmImage;
    [SerializeField] private Image spiritTreeImage;

    private const string ACORN_FARM_ID = "acorn_farm";
    private const string SPIRIT_TREE_ID = "spirit_tree";

    // 시설별 색상 (placeholder)
    private static readonly Color ACORN_FARM_COLOR = new Color(0.8f, 0.5f, 0.2f); // 주황빛 갈색
    private static readonly Color SPIRIT_TREE_COLOR = new Color(0.2f, 0.7f, 0.3f); // 초록

    private void Start()
    {
        AutoFindReferences();

        // 버튼 클릭 이벤트 등록
        if (acornFarmButton != null)
            acornFarmButton.onClick.AddListener(OnAcornFarmButtonClicked);
        if (spiritTreeButton != null)
            spiritTreeButton.onClick.AddListener(OnSpiritTreeButtonClicked);

        // placeholder 색상 적용
        if (acornFarmImage != null) acornFarmImage.color = ACORN_FARM_COLOR;
        if (spiritTreeImage != null) spiritTreeImage.color = SPIRIT_TREE_COLOR;

        RefreshBuildingUI();
    }

    private void OnAcornFarmButtonClicked()
    {
        TryUpgrade(ACORN_FARM_ID);
    }

    private void OnSpiritTreeButtonClicked()
    {
        TryUpgrade(SPIRIT_TREE_ID);
    }

    private void TryUpgrade(string buildingId)
    {
        if (BuildingManager.Instance == null) return;

        bool success = BuildingManager.Instance.TryUpgrade(buildingId);
        if (success)
        {
            Debug.Log($"[VillageView] {buildingId} 업그레이드 성공!");
        }
        else
        {
            Debug.Log($"[VillageView] {buildingId} 업그레이드 실패 (자원 부족 또는 최대 레벨)");
        }

        RefreshBuildingUI();
    }

    /// <summary>
    /// 시설 레벨과 다음 업그레이드 비용을 갱신한다.
    /// 자원이 충분하면 버튼 활성, 부족하면 반투명 처리.
    /// </summary>
    public void RefreshBuildingUI()
    {
        if (BuildingManager.Instance == null) return;

        RefreshSingleBuildingUI(ACORN_FARM_ID, acornFarmLevelText, acornFarmCostText, acornFarmButton);
        RefreshSingleBuildingUI(SPIRIT_TREE_ID, spiritTreeLevelText, spiritTreeCostText, spiritTreeButton);
    }

    private void RefreshSingleBuildingUI(string buildingId, TMP_Text levelText, TMP_Text costText, Button button)
    {
        if (BuildingManager.Instance == null) return;

        BuildingData data = BuildingManager.Instance.GetBuildingData(buildingId);
        if (data == null) return;

        int level = BuildingManager.Instance.GetBuildingLevel(buildingId);
        ResourceCost? cost = BuildingManager.Instance.GetUpgradeCost(buildingId);

        // 레벨 텍스트
        if (levelText != null)
            levelText.text = $"{data.displayName} Lv.{level}";

        // 비용 텍스트 및 버튼 상태
        if (costText != null && button != null)
        {
            if (cost.HasValue)
            {
                float currentAmount = ResourceManager.Instance != null
                    ? ResourceManager.Instance.GetResource(cost.Value.type)
                    : 0f;

                bool canAfford = currentAmount >= cost.Value.amount;
                string costTypeName = cost.Value.type == ResourceType.Food ? "도토리" : "신목재";
                costText.text = $"업그레이드: {costTypeName} {cost.Value.amount:F0}";

                // 자원이 충분하면 버튼 밝게, 부족하면 어둡게
                var colors = button.colors;
                colors.normalColor = canAfford ? Color.white : new Color(0.5f, 0.5f, 0.5f);
                button.colors = colors;
            }
            else
            {
                costText.text = "최대 레벨";
                button.interactable = false;
            }
        }
    }

    private void Update()
    {
        // 1초마다 버튼 상태 갱신 (자원 충분 여부가 바뀔 수 있으므로)
        refreshTimer += Time.deltaTime;
        if (refreshTimer >= 1f)
        {
            refreshTimer = 0f;
            RefreshBuildingUI();
        }
    }

    private float refreshTimer = 0f;

    /// <summary>
    /// Inspector 미연결 시 자식에서 이름으로 자동 탐색 (Editor 자동 셋업 호환).
    /// 자식 hierarchy: AcornFarmButton/{ButtonBg, LevelText, CostText}, SpiritTreeButton/{...}
    /// </summary>
    private void AutoFindReferences()
    {
        if (acornFarmButton == null) acornFarmButton = transform.Find("AcornFarmButton")?.GetComponent<Button>();
        if (acornFarmLevelText == null) acornFarmLevelText = transform.Find("AcornFarmButton/LevelText")?.GetComponent<TMP_Text>();
        if (acornFarmCostText == null) acornFarmCostText = transform.Find("AcornFarmButton/CostText")?.GetComponent<TMP_Text>();
        if (acornFarmImage == null) acornFarmImage = transform.Find("AcornFarmButton/ButtonBg")?.GetComponent<Image>();

        if (spiritTreeButton == null) spiritTreeButton = transform.Find("SpiritTreeButton")?.GetComponent<Button>();
        if (spiritTreeLevelText == null) spiritTreeLevelText = transform.Find("SpiritTreeButton/LevelText")?.GetComponent<TMP_Text>();
        if (spiritTreeCostText == null) spiritTreeCostText = transform.Find("SpiritTreeButton/CostText")?.GetComponent<TMP_Text>();
        if (spiritTreeImage == null) spiritTreeImage = transform.Find("SpiritTreeButton/ButtonBg")?.GetComponent<Image>();
    }
}
