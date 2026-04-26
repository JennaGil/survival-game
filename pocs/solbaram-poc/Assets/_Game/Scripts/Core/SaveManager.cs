using System.IO;
using UnityEngine;

/// <summary>
/// 게임 상태를 JSON 파일로 Application.persistentDataPath에 저장/불러오기한다.
/// 파일 경로: {Application.persistentDataPath}/save.json
/// Android: /data/data/{패키지명}/files/save.json
/// macOS(에디터): ~/Library/Application Support/{company}/{product}/save.json
/// </summary>
public class SaveManager : MonoBehaviour
{
    public static SaveManager Instance { get; private set; }

    private const string SAVE_FILE_NAME = "save.json";

    private string SaveFilePath => Path.Combine(Application.persistentDataPath, SAVE_FILE_NAME);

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

    /// <summary>
    /// 게임 데이터를 JSON으로 직렬화하여 저장한다.
    /// Dictionary 필드는 List wrapper에 변환 후 저장.
    /// </summary>
    public void Save(GameSaveData data)
    {
        try
        {
            data.lastSaveTimestamp = TimeUtils.GetCurrentUnixTimestamp();
            string json = JsonUtility.ToJson(data, prettyPrint: true);
            File.WriteAllText(SaveFilePath, json);
            Debug.Log($"[SaveManager] 저장 완료: {SaveFilePath}");
        }
        catch (System.Exception e)
        {
            Debug.LogError($"[SaveManager] 저장 실패: {e.Message}");
        }
    }

    /// <summary>
    /// 저장된 JSON 파일을 읽어 GameSaveData로 반환한다.
    /// 파일이 없거나 파싱 실패 시 빈 데이터를 반환한다.
    /// </summary>
    public GameSaveData Load()
    {
        if (!HasSaveFile())
        {
            Debug.Log("[SaveManager] 저장 파일 없음. 새 게임 시작.");
            return new GameSaveData();
        }

        try
        {
            string json = File.ReadAllText(SaveFilePath);
            GameSaveData data = JsonUtility.FromJson<GameSaveData>(json);
            Debug.Log($"[SaveManager] 불러오기 완료. 마지막 저장: {TimeUtils.UnixTimestampToDateTime(data.lastSaveTimestamp)}");
            return data;
        }
        catch (System.Exception e)
        {
            Debug.LogError($"[SaveManager] 불러오기 실패: {e.Message}. 새 게임 데이터로 대체.");
            return new GameSaveData();
        }
    }

    public bool HasSaveFile()
    {
        return File.Exists(SaveFilePath);
    }

    /// <summary>
    /// 저장 파일을 삭제한다 (테스트/디버그용).
    /// </summary>
    public void DeleteSave()
    {
        if (HasSaveFile())
        {
            File.Delete(SaveFilePath);
            Debug.Log("[SaveManager] 저장 파일 삭제됨");
        }
    }
}
