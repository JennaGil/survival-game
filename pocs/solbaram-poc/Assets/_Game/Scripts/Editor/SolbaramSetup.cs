using TMPro;
using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEngine;
using UnityEngine.EventSystems;
using UnityEngine.UI;

/// <summary>
/// 솔바람골 PoC 씬 자동 세팅 Editor 스크립트.
///
/// Unity 메뉴: 솔바람골 → 전체 씬 자동 세팅
///
/// 한 번 실행하면 BootScene / MainVillageScene / MiniGameScene 3개를
/// Assets/_Game/Scenes/ 아래에 생성하고 Build Settings에 등록한다.
/// 이후 BootScene을 열고 Play 버튼을 누르면 게임이 시작된다.
///
/// 주의: 실행 전에 Window → TextMeshPro → Import TMP Essential Resources
/// 가 한 번 실행되어 있어야 한다.
/// </summary>
public static class SolbaramSetup
{
    private const string SCENES_DIR = "Assets/_Game/Scenes";
    private const string BOOT_PATH = SCENES_DIR + "/BootScene.unity";
    private const string VILLAGE_PATH = SCENES_DIR + "/MainVillageScene.unity";
    private const string MINIGAME_PATH = SCENES_DIR + "/MiniGameScene.unity";

    private static readonly Color CREAM_BG = new Color(0.96f, 0.9f, 0.78f);
    private static readonly Color HUD_BG = new Color(0.3f, 0.2f, 0.1f, 0.85f);
    private static readonly Color ACORN_COLOR = new Color(0.85f, 0.55f, 0.25f);
    private static readonly Color SPIRIT_COLOR = new Color(0.25f, 0.7f, 0.35f);
    private static readonly Color MINIGAME_BTN_COLOR = new Color(0.85f, 0.3f, 0.2f);
    private static readonly Color THROW_BTN_COLOR = new Color(0.9f, 0.5f, 0.1f);
    private static readonly Color BACK_BTN_COLOR = new Color(0.45f, 0.45f, 0.45f);

    [MenuItem("솔바람골/전체 씬 자동 세팅")]
    public static void SetupAllScenes()
    {
        if (!CheckTMPInstalled()) return;

        EnsureFolder("Assets/_Game", "Scenes");

        SetupBootScene();
        SetupMainVillageScene();
        SetupMiniGameScene();
        SetupBuildSettings();

        AssetDatabase.SaveAssets();
        AssetDatabase.Refresh();

        EditorSceneManager.OpenScene(BOOT_PATH);

        EditorUtility.DisplayDialog(
            "세팅 완료",
            "솔바람골 PoC 씬 3개가 생성되어 Build Settings에 등록되었습니다.\n\n" +
            "현재 BootScene이 열려 있습니다. 상단의 Play 버튼(▶)을 누르면 게임이 시작됩니다.\n\n" +
            "흐름: BootScene → MainVillageScene (자동) → 윷놀이 버튼 → MiniGameScene",
            "확인");

        Debug.Log("[SolbaramSetup] 완료. BootScene이 열렸습니다. Play 버튼을 누르세요.");
    }

    [MenuItem("솔바람골/Build Settings에만 씬 등록")]
    public static void SetupBuildSettingsOnly()
    {
        SetupBuildSettings();
        AssetDatabase.SaveAssets();
        Debug.Log("[SolbaramSetup] Build Settings 등록 완료");
    }

    // ========================================================================
    // TMP 설치 확인
    // ========================================================================

    private static bool CheckTMPInstalled()
    {
        bool tmpInstalled = AssetDatabase.IsValidFolder("Assets/TextMesh Pro")
                         || AssetDatabase.IsValidFolder("Assets/TextMeshPro");

        if (!tmpInstalled)
        {
            EditorUtility.DisplayDialog(
                "TextMeshPro 필수 리소스 없음",
                "먼저 TextMeshPro 필수 리소스를 임포트해야 합니다.\n\n" +
                "Unity 상단 메뉴에서:\n" +
                "Window → TextMeshPro → Import TMP Essential Resources\n\n" +
                "팝업이 뜨면 'Import TMP Essentials' 버튼을 누르세요.\n" +
                "임포트가 완료되면 이 메뉴(솔바람골 → 전체 씬 자동 세팅)를 다시 실행하세요.",
                "확인");
            return false;
        }

        return true;
    }

    // ========================================================================
    // BootScene
    // ========================================================================

    private static void SetupBootScene()
    {
        var scene = EditorSceneManager.NewScene(NewSceneSetup.EmptyScene, NewSceneMode.Single);

        CreateMainCamera(CREAM_BG);

        var managers = new GameObject("GameManagers");
        managers.AddComponent<SaveManager>();
        managers.AddComponent<ResourceManager>();
        managers.AddComponent<BuildingManager>();
        managers.AddComponent<UIManager>();
        managers.AddComponent<GameManager>();

        EditorSceneManager.SaveScene(scene, BOOT_PATH);
        Debug.Log("[SolbaramSetup] BootScene 생성: " + BOOT_PATH);
    }

    // ========================================================================
    // MainVillageScene
    // ========================================================================

    private static void SetupMainVillageScene()
    {
        var scene = EditorSceneManager.NewScene(NewSceneSetup.EmptyScene, NewSceneMode.Single);

        CreateMainCamera(CREAM_BG);
        CreateEventSystem();
        var canvas = CreateCanvas();

        // 1) HUD (상단 자원 표시)
        var hudPanel = NewUIObject("HUDPanel", canvas, anchorMin: new Vector2(0, 0.9f), anchorMax: new Vector2(1, 1));
        AddImage(hudPanel, HUD_BG);
        hudPanel.AddComponent<HUDView>();

        var foodText = NewTMPText(hudPanel, "FoodText", "도토리: 0",
            anchorMin: new Vector2(0, 0), anchorMax: new Vector2(0.5f, 1),
            fontSize: 36, color: Color.white);
        var woodText = NewTMPText(hudPanel, "WoodText", "신목재: 0",
            anchorMin: new Vector2(0.5f, 0), anchorMax: new Vector2(1, 1),
            fontSize: 36, color: Color.white);

        // 2) 마을 영역 (시설 버튼 2개)
        var villagePanel = NewUIObject("VillagePanel", canvas, anchorMin: new Vector2(0, 0.32f), anchorMax: new Vector2(1, 0.85f));
        villagePanel.AddComponent<VillageView>();

        CreateBuildingButton(villagePanel, "AcornFarmButton",
            anchorMin: new Vector2(0.05f, 0.1f), anchorMax: new Vector2(0.48f, 0.9f),
            color: ACORN_COLOR, levelLabel: "도토리밭 Lv.0", costLabel: "업그레이드 비용: -");

        CreateBuildingButton(villagePanel, "SpiritTreeButton",
            anchorMin: new Vector2(0.52f, 0.1f), anchorMax: new Vector2(0.95f, 0.9f),
            color: SPIRIT_COLOR, levelLabel: "신나무숲 Lv.0", costLabel: "업그레이드 비용: -");

        // 3) 윷놀이 진입 버튼 (하단)
        var miniGameBtn = NewUIObject("MiniGameButton", canvas, anchorMin: new Vector2(0.15f, 0.1f), anchorMax: new Vector2(0.85f, 0.26f));
        var miniBtnImg = AddImage(miniGameBtn, MINIGAME_BTN_COLOR);
        var miniBtn = miniGameBtn.AddComponent<Button>();
        miniBtn.targetGraphic = miniBtnImg;
        miniGameBtn.AddComponent<MiniGameEntryButton>();
        NewTMPText(miniGameBtn, "Label", "윷놀이 시작",
            anchorMin: Vector2.zero, anchorMax: Vector2.one,
            fontSize: 48, color: Color.white);

        EditorSceneManager.SaveScene(scene, VILLAGE_PATH);
        Debug.Log("[SolbaramSetup] MainVillageScene 생성: " + VILLAGE_PATH);
    }

    // ========================================================================
    // MiniGameScene
    // ========================================================================

    private static void SetupMiniGameScene()
    {
        var scene = EditorSceneManager.NewScene(NewSceneSetup.EmptyScene, NewSceneMode.Single);

        CreateMainCamera(new Color(0.92f, 0.86f, 0.7f));
        CreateEventSystem();
        var canvas = CreateCanvas();

        canvas.AddComponent<YutnoriMiniGame>();

        // 제목
        NewTMPText(canvas, "TitleText", "윷놀이",
            anchorMin: new Vector2(0.1f, 0.86f), anchorMax: new Vector2(0.9f, 0.96f),
            fontSize: 72, color: new Color(0.3f, 0.15f, 0.05f));

        // 결과 텍스트
        NewTMPText(canvas, "ResultText", "윷을 던지세요",
            anchorMin: new Vector2(0.1f, 0.72f), anchorMax: new Vector2(0.9f, 0.84f),
            fontSize: 60, color: new Color(0.85f, 0.3f, 0.1f));

        // 위치 텍스트
        NewTMPText(canvas, "PositionText", "위치: 0 / 20칸",
            anchorMin: new Vector2(0.1f, 0.62f), anchorMax: new Vector2(0.9f, 0.7f),
            fontSize: 40, color: new Color(0.2f, 0.1f, 0));

        // 안내 텍스트
        NewTMPText(canvas, "InstructionText", "탭해서 윷을 던지세요",
            anchorMin: new Vector2(0.1f, 0.55f), anchorMax: new Vector2(0.9f, 0.62f),
            fontSize: 30, color: new Color(0.4f, 0.3f, 0.2f));

        // 말 트랙 영역 + 말
        var pawnArea = NewUIObject("PawnArea", canvas,
            anchorMin: new Vector2(0.05f, 0.36f), anchorMax: new Vector2(0.95f, 0.5f));
        AddImage(pawnArea, new Color(0.2f, 0.15f, 0.05f, 0.25f));

        var pawn = NewUIObject("Pawn", pawnArea,
            anchorMin: new Vector2(0, 0), anchorMax: new Vector2(0, 1),
            sizeDelta: new Vector2(50, 0));
        AddImage(pawn, new Color(0.9f, 0.2f, 0.2f));
        pawn.GetComponent<RectTransform>().anchoredPosition = new Vector2(-300f, 0f);

        // 윷 던지기 버튼
        CreateLabeledButton(canvas, "ThrowButton", "윷 던지기",
            anchorMin: new Vector2(0.1f, 0.18f), anchorMax: new Vector2(0.9f, 0.32f),
            color: THROW_BTN_COLOR, fontSize: 56);

        // 마을로 돌아가기 버튼
        CreateLabeledButton(canvas, "BackButton", "마을로",
            anchorMin: new Vector2(0.1f, 0.05f), anchorMax: new Vector2(0.9f, 0.16f),
            color: BACK_BTN_COLOR, fontSize: 36);

        // 승리 패널 (처음엔 숨김)
        var victoryPanel = NewUIObject("VictoryPanel", canvas,
            anchorMin: new Vector2(0.1f, 0.32f), anchorMax: new Vector2(0.9f, 0.7f));
        AddImage(victoryPanel, new Color(1f, 0.9f, 0.5f, 0.95f));
        NewTMPText(victoryPanel, "VictoryText", "완주!",
            anchorMin: Vector2.zero, anchorMax: Vector2.one,
            fontSize: 64, color: new Color(0.85f, 0.2f, 0.1f));
        victoryPanel.SetActive(false);

        EditorSceneManager.SaveScene(scene, MINIGAME_PATH);
        Debug.Log("[SolbaramSetup] MiniGameScene 생성: " + MINIGAME_PATH);
    }

    // ========================================================================
    // Build Settings
    // ========================================================================

    private static void SetupBuildSettings()
    {
        var scenes = new EditorBuildSettingsScene[]
        {
            new EditorBuildSettingsScene(BOOT_PATH, true),
            new EditorBuildSettingsScene(VILLAGE_PATH, true),
            new EditorBuildSettingsScene(MINIGAME_PATH, true),
        };
        EditorBuildSettings.scenes = scenes;
        Debug.Log("[SolbaramSetup] Build Settings에 씬 3개 등록 완료");
    }

    // ========================================================================
    // 헬퍼: 카메라 / EventSystem / Canvas
    // ========================================================================

    private static void CreateMainCamera(Color bgColor)
    {
        var go = new GameObject("Main Camera");
        go.tag = "MainCamera";
        var cam = go.AddComponent<Camera>();
        cam.clearFlags = CameraClearFlags.SolidColor;
        cam.backgroundColor = bgColor;
        cam.orthographic = true;
        cam.orthographicSize = 5;
        go.AddComponent<AudioListener>();
    }

    private static void CreateEventSystem()
    {
        var go = new GameObject("EventSystem");
        go.AddComponent<EventSystem>();
        go.AddComponent<StandaloneInputModule>();
    }

    private static GameObject CreateCanvas()
    {
        var go = new GameObject("Canvas");
        var canvas = go.AddComponent<Canvas>();
        canvas.renderMode = RenderMode.ScreenSpaceOverlay;
        canvas.sortingOrder = 0;
        var scaler = go.AddComponent<CanvasScaler>();
        scaler.uiScaleMode = CanvasScaler.ScaleMode.ScaleWithScreenSize;
        scaler.referenceResolution = new Vector2(1080, 1920);
        scaler.screenMatchMode = CanvasScaler.ScreenMatchMode.MatchWidthOrHeight;
        scaler.matchWidthOrHeight = 0.5f;
        go.AddComponent<GraphicRaycaster>();
        return go;
    }

    // ========================================================================
    // 헬퍼: UI 빌딩 블록
    // ========================================================================

    private static GameObject NewUIObject(string name, GameObject parent,
        Vector2 anchorMin, Vector2 anchorMax, Vector2 sizeDelta = default)
    {
        var go = new GameObject(name);
        go.transform.SetParent(parent.transform, false);
        var rt = go.AddComponent<RectTransform>();
        rt.anchorMin = anchorMin;
        rt.anchorMax = anchorMax;
        rt.pivot = new Vector2(0.5f, 0.5f);
        rt.anchoredPosition = Vector2.zero;
        rt.sizeDelta = sizeDelta;
        return go;
    }

    private static Image AddImage(GameObject go, Color color)
    {
        var img = go.GetComponent<Image>();
        if (img == null) img = go.AddComponent<Image>();
        img.color = color;
        return img;
    }

    private static GameObject NewTMPText(GameObject parent, string name, string text,
        Vector2 anchorMin, Vector2 anchorMax, int fontSize, Color color)
    {
        var go = NewUIObject(name, parent, anchorMin, anchorMax);
        var tmp = go.AddComponent<TextMeshProUGUI>();
        tmp.text = text;
        tmp.fontSize = fontSize;
        tmp.color = color;
        tmp.alignment = TextAlignmentOptions.Center;
        tmp.enableWordWrapping = false;
        return go;
    }

    /// <summary>
    /// 시설 버튼 한 개 생성. 자식 hierarchy: Button/{ButtonBg(Image), LevelText, CostText}.
    /// VillageView.AutoFindReferences가 정확히 이 이름으로 찾는다.
    /// </summary>
    private static void CreateBuildingButton(GameObject parent, string name,
        Vector2 anchorMin, Vector2 anchorMax, Color color, string levelLabel, string costLabel)
    {
        // Button 루트 (투명 Image + Button)
        var btnGO = NewUIObject(name, parent, anchorMin, anchorMax);
        var btnImg = AddImage(btnGO, new Color(1, 1, 1, 0));
        var btn = btnGO.AddComponent<Button>();
        btn.targetGraphic = btnImg;

        // ButtonBg: 시각적 색상 블록 (placeholder sprite 대용)
        var bg = NewUIObject("ButtonBg", btnGO,
            anchorMin: new Vector2(0.1f, 0.3f), anchorMax: new Vector2(0.9f, 0.92f));
        AddImage(bg, color);

        // LevelText (중간)
        NewTMPText(btnGO, "LevelText", levelLabel,
            anchorMin: new Vector2(0, 0.13f), anchorMax: new Vector2(1, 0.28f),
            fontSize: 28, color: new Color(0.15f, 0.08f, 0));

        // CostText (하단)
        NewTMPText(btnGO, "CostText", costLabel,
            anchorMin: new Vector2(0, 0), anchorMax: new Vector2(1, 0.13f),
            fontSize: 22, color: new Color(0.4f, 0.25f, 0.1f));
    }

    private static void CreateLabeledButton(GameObject parent, string name, string label,
        Vector2 anchorMin, Vector2 anchorMax, Color color, int fontSize)
    {
        var btnGO = NewUIObject(name, parent, anchorMin, anchorMax);
        var img = AddImage(btnGO, color);
        var btn = btnGO.AddComponent<Button>();
        btn.targetGraphic = img;

        NewTMPText(btnGO, "Label", label,
            anchorMin: Vector2.zero, anchorMax: Vector2.one,
            fontSize: fontSize, color: Color.white);
    }

    // ========================================================================
    // 헬퍼: 폴더
    // ========================================================================

    private static void EnsureFolder(string parent, string folderName)
    {
        var path = parent + "/" + folderName;
        if (!AssetDatabase.IsValidFolder(path))
            AssetDatabase.CreateFolder(parent, folderName);
    }
}
