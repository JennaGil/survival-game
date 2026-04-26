using UnityEngine;
using UnityEngine.SceneManagement;
using UnityEngine.UI;

/// <summary>
/// 미니게임 씬 진입 버튼.
/// 버튼 클릭 시 MiniGameScene으로 전환한다.
/// MainVillageScene의 Canvas에 배치하고 Button 컴포넌트에 연결.
/// </summary>
[RequireComponent(typeof(Button))]
public class MiniGameEntryButton : MonoBehaviour
{
    private const string MINI_GAME_SCENE = "MiniGameScene";

    private Button button;

    private void Awake()
    {
        button = GetComponent<Button>();
        button.onClick.AddListener(OnButtonClicked);
    }

    private void OnButtonClicked()
    {
        Debug.Log("[MiniGameEntryButton] 윷놀이 씬으로 이동");
        SceneManager.LoadScene(MINI_GAME_SCENE);
    }
}
