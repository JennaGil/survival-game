using TMPro;
using UnityEngine;
using UnityEngine.SceneManagement;
using UnityEngine.UI;

/// <summary>
/// 윷놀이 미니게임 로직.
///
/// 규칙:
///   - 말 1개, 20칸 트랙 (0번 = 시작, 20번 이상 = 완주)
///   - 탭 1회 → 윷 던지기 → 결과(도/개/걸/윷/모) → 말 자동 전진
///   - 윷(4칸) / 모(5칸): 한 번 더 던질 수 있음
///   - 20칸 이상 이동 시 승리 → 식량 +100 보상 지급
///
/// 씬 연결:
///   1. MiniGameScene에 빈 GameObject 생성 → YutnoriMiniGame 컴포넌트 추가
///   2. Inspector에서 아래 UI 요소들을 연결
/// </summary>
public class YutnoriMiniGame : MonoBehaviour
{
    // ------------------------------------------------------------------
    // 윷 결과 상수
    // ------------------------------------------------------------------
    private const int DO = 1;   // 도: 1칸
    private const int GAE = 2;  // 개: 2칸
    private const int GEOL = 3; // 걸: 3칸
    private const int YUT = 4;  // 윷: 4칸 + 한 번 더
    private const int MO = 5;   // 모: 5칸 + 한 번 더

    private const int TRACK_LENGTH = 20;  // 완주 필요 칸 수
    private const float FOOD_REWARD = 100f;

    // 각 결과가 나올 확률 가중치 (합계 = 100)
    // 도:25, 개:35, 걸:20, 윷:12, 모:8 (실제 윷놀이와 유사하게)
    private static readonly int[] RESULT_WEIGHTS = { 25, 35, 20, 12, 8 };
    private static readonly int[] RESULT_MOVES   = { DO, GAE, GEOL, YUT, MO };
    private static readonly string[] RESULT_NAMES = { "도", "개", "걸", "윷", "모" };

    // ------------------------------------------------------------------
    // 게임 상태
    // ------------------------------------------------------------------
    private int playerPosition = 0;   // 플레이어 말 위치 (0 = 시작)
    private bool canThrow = true;     // 던지기 가능 여부
    private bool gameOver = false;

    // ------------------------------------------------------------------
    // Inspector 연결 UI 요소
    // ------------------------------------------------------------------
    [Header("결과 표시")]
    [SerializeField] private TMP_Text resultText;       // 도/개/걸/윷/모 결과 표시
    [SerializeField] private TMP_Text positionText;     // 말 현재 위치 표시
    [SerializeField] private TMP_Text instructionText;  // 안내 텍스트

    [Header("버튼")]
    [SerializeField] private Button throwButton;        // 윷 던지기 버튼
    [SerializeField] private Button backButton;         // 마을로 돌아가기 버튼

    [Header("말 위치 시각화 (선택)")]
    [SerializeField] private RectTransform pawnTransform;  // 말 이미지 (색상 블록)
    [SerializeField] private Image pawnImage;               // 말 색상 블록

    [Header("승리 UI")]
    [SerializeField] private GameObject victoryPanel;   // 승리 패널 (평소 비활성화)
    [SerializeField] private TMP_Text victoryText;      // 승리 메시지

    // 말 트랙 시각화 시작/끝 위치 (Inspector에서 설정, 없으면 화면 하단~상단)
    [Header("트랙 시각화 (선택)")]
    [SerializeField] private RectTransform trackStart;  // 트랙 시작점 RectTransform
    [SerializeField] private RectTransform trackEnd;    // 트랙 끝점 RectTransform

    // ------------------------------------------------------------------
    // 초기화
    // ------------------------------------------------------------------
    private void Start()
    {
        AutoFindReferences();

        // placeholder 색상 적용 (말 = 빨간 블록)
        if (pawnImage != null)
            pawnImage.color = new Color(0.9f, 0.2f, 0.2f);

        if (throwButton != null)
            throwButton.onClick.AddListener(OnThrowButtonClicked);
        if (backButton != null)
            backButton.onClick.AddListener(OnBackButtonClicked);

        if (victoryPanel != null)
            victoryPanel.SetActive(false);

        UpdateUI();
        Debug.Log("[윷놀이] 게임 시작! 탭 1회로 윷을 던지세요.");
    }

    // ------------------------------------------------------------------
    // 윷 던지기
    // ------------------------------------------------------------------
    private void OnThrowButtonClicked()
    {
        if (!canThrow || gameOver) return;

        int result = RollYut();
        int moves = RESULT_MOVES[result];
        string name = RESULT_NAMES[result];

        Debug.Log($"[윷놀이] 결과: {name} ({moves}칸)");

        // 말 전진
        playerPosition += moves;

        // 윷/모: 한 번 더 던질 수 있음 (canThrow 유지)
        bool extraThrow = (moves == YUT || moves == MO);
        canThrow = extraThrow;

        // 승리 조건: 20칸 이상 이동
        if (playerPosition >= TRACK_LENGTH)
        {
            playerPosition = TRACK_LENGTH; // 시각화를 위해 최대값으로 고정
            OnVictory();
        }
        else
        {
            if (!extraThrow)
            {
                // 일반 결과 → 한 번 더는 없음, 단순히 canThrow를 다시 true
                // (PoC는 1인 솔로, AI 턴 없음)
                canThrow = true;
            }
        }

        UpdateUI(name, moves, extraThrow);
        UpdatePawnPosition();
    }

    /// <summary>
    /// Inspector 미연결 시 자식에서 이름으로 자동 탐색 (Editor 자동 셋업 호환).
    /// </summary>
    private void AutoFindReferences()
    {
        if (resultText == null) resultText = transform.Find("ResultText")?.GetComponent<TMP_Text>();
        if (positionText == null) positionText = transform.Find("PositionText")?.GetComponent<TMP_Text>();
        if (instructionText == null) instructionText = transform.Find("InstructionText")?.GetComponent<TMP_Text>();
        if (throwButton == null) throwButton = transform.Find("ThrowButton")?.GetComponent<Button>();
        if (backButton == null) backButton = transform.Find("BackButton")?.GetComponent<Button>();

        var victoryT = transform.Find("VictoryPanel");
        if (victoryPanel == null && victoryT != null) victoryPanel = victoryT.gameObject;
        if (victoryText == null) victoryText = transform.Find("VictoryPanel/VictoryText")?.GetComponent<TMP_Text>();

        if (pawnTransform == null) pawnTransform = transform.Find("PawnArea/Pawn") as RectTransform;
        if (pawnImage == null) pawnImage = transform.Find("PawnArea/Pawn")?.GetComponent<Image>();
    }

    /// <summary>
    /// 가중치 기반 랜덤으로 윷 결과 인덱스를 반환한다.
    /// 0=도, 1=개, 2=걸, 3=윷, 4=모
    /// </summary>
    private int RollYut()
    {
        int total = 0;
        foreach (int w in RESULT_WEIGHTS) total += w;

        int rand = Random.Range(0, total);
        int cumulative = 0;

        for (int i = 0; i < RESULT_WEIGHTS.Length; i++)
        {
            cumulative += RESULT_WEIGHTS[i];
            if (rand < cumulative) return i;
        }
        return 0; // 도 (fallback)
    }

    // ------------------------------------------------------------------
    // 승리 처리
    // ------------------------------------------------------------------
    private void OnVictory()
    {
        gameOver = true;
        canThrow = false;

        // 보상 지급
        if (ResourceManager.Instance != null)
        {
            ResourceManager.Instance.AddResource(ResourceType.Food, FOOD_REWARD);
            Debug.Log($"[윷놀이] 승리! 식량 +{FOOD_REWARD} 지급");
        }

        // 승리 패널 표시
        if (victoryPanel != null)
        {
            victoryPanel.SetActive(true);
            if (victoryText != null)
                victoryText.text = $"완주! 도토리 +{FOOD_REWARD:F0} 획득!";
        }

        // GameManager에 저장 요청
        if (GameManager.Instance != null)
            GameManager.Instance.SaveGame();
    }

    // ------------------------------------------------------------------
    // 마을로 돌아가기
    // ------------------------------------------------------------------
    private void OnBackButtonClicked()
    {
        if (GameManager.Instance != null)
            GameManager.Instance.SaveGame();

        Debug.Log("[윷놀이] 마을로 돌아가기");
        SceneManager.LoadScene("MainVillageScene");
    }

    // ------------------------------------------------------------------
    // UI 갱신
    // ------------------------------------------------------------------
    private void UpdateUI(string resultName = "-", int moves = 0, bool extraThrow = false)
    {
        if (gameOver) return;

        if (resultText != null)
        {
            if (resultName != "-")
                resultText.text = $"{resultName}! ({moves}칸 전진)";
            else
                resultText.text = "윷을 던지세요";
        }

        if (positionText != null)
            positionText.text = $"위치: {playerPosition} / {TRACK_LENGTH}칸";

        if (instructionText != null)
        {
            if (extraThrow)
                instructionText.text = $"{resultName}! 한 번 더 던질 수 있습니다!";
            else
                instructionText.text = "탭해서 윷을 던지세요";
        }

        if (throwButton != null)
            throwButton.interactable = canThrow && !gameOver;
    }

    /// <summary>
    /// 말(pawn)을 트랙 위치에 맞게 이동시킨다.
    /// trackStart/End가 설정된 경우 그 사이를 보간, 없으면 화면 중앙 고정.
    /// </summary>
    private void UpdatePawnPosition()
    {
        if (pawnTransform == null) return;

        float t = (float)playerPosition / TRACK_LENGTH;

        if (trackStart != null && trackEnd != null)
        {
            Vector2 start = trackStart.anchoredPosition;
            Vector2 end = trackEnd.anchoredPosition;
            pawnTransform.anchoredPosition = Vector2.Lerp(start, end, t);
        }
        else
        {
            // 기본: 화면 좌→우로 이동 (-300 → +300)
            float x = Mathf.Lerp(-300f, 300f, t);
            pawnTransform.anchoredPosition = new Vector2(x, 0f);
        }
    }
}
