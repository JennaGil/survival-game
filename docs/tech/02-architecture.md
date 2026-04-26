# PoC 아키텍처 (02-architecture)

> 작성일: 2026-04-26 | tech-architect
>
> **본 문서는 PoC 수준 아키텍처이다. 완성 게임의 프로덕션 아키텍처가 아님.**  
> 목표: 백엔드 개발자가 Unity 처음 열어서 게임의 뼈대를 파악할 수 있는 수준의 가이드

---

## 1. Unity 개념 빠른 설명 (백엔드 개발자용)

| Unity 개념 | 백엔드 비유 |
|-----------|------------|
| **Scene** | 하나의 화면/단계. Spring MVC 의 URL 경로처럼 현재 활성 화면을 결정 |
| **GameObject** | 씬에 존재하는 모든 객체. Java 의 인스턴스처럼 생각하면 됨 |
| **Component** | GameObject 에 붙이는 기능 조각 (Java 의 Annotation/Decorator 유사) |
| **MonoBehaviour** | 모든 게임 스크립트의 기본 클래스. `Start()` = 생성자, `Update()` = 매 프레임 실행 |
| **ScriptableObject** | 데이터만 담는 에셋 파일 (DB 에 저장된 읽기 전용 설정값처럼 사용) |
| **Prefab** | 재사용 가능한 GameObject 템플릿 (Java 의 Factory 또는 Blueprint) |

---

## 2. 프로젝트 디렉토리 구조

```
Assets/
├── _Game/                       # 게임 소스 루트 (언더스코어로 상단 정렬)
│   ├── Scripts/
│   │   ├── Core/                # 게임 진입점·매니저 싱글턴
│   │   │   ├── GameManager.cs
│   │   │   ├── ResourceManager.cs
│   │   │   ├── BuildingManager.cs
│   │   │   ├── CharacterManager.cs
│   │   │   ├── MiniGameManager.cs
│   │   │   ├── SaveManager.cs
│   │   │   └── UIManager.cs
│   │   ├── Data/                # ScriptableObject 데이터 모델 정의
│   │   │   ├── BuildingData.cs
│   │   │   ├── CharacterData.cs
│   │   │   └── ResourceConfig.cs
│   │   ├── UI/                  # HUD, 팝업, 화면 전환 스크립트
│   │   │   ├── HUDView.cs
│   │   │   ├── VillageView.cs
│   │   │   └── MiniGameView.cs
│   │   ├── MiniGames/           # 미니게임별 로직 (PoC: 1종 구현)
│   │   │   └── FishingMiniGame.cs
│   │   └── Utils/               # 공통 유틸 (시간 계산, 저장 헬퍼 등)
│   │       ├── TimeUtils.cs
│   │       └── JsonSaveHelper.cs
│   │
│   ├── ScriptableObjects/       # 에셋 인스턴스 (데이터 파일)
│   │   ├── Buildings/
│   │   │   ├── GoblinHut.asset
│   │   │   └── WaterWell.asset
│   │   ├── Characters/
│   │   │   ├── Dokkaebi_Basic.asset
│   │   │   └── Haetae.asset
│   │   └── Resources/
│   │       └── ResourceConfig_Default.asset
│   │
│   ├── Scenes/
│   │   ├── BootScene.unity
│   │   ├── MainVillageScene.unity
│   │   └── MiniGameScene.unity
│   │
│   ├── Prefabs/
│   │   ├── Buildings/
│   │   ├── Characters/
│   │   └── UI/
│   │
│   ├── Sprites/                 # 2D 이미지 에셋
│   │   ├── Characters/
│   │   ├── Buildings/
│   │   ├── UI/
│   │   └── Backgrounds/
│   │
│   ├── Animations/              # Animator Controller, Animation Clip
│   ├── Audio/                   # BGM, SFX
│   └── Fonts/                   # NotoSansKR 등 한국어 폰트
│
├── Settings/                    # URP 렌더러 설정 에셋 (자동 생성)
├── TextMesh Pro/                # TMP 기본 에셋 (자동 생성)
└── Packages/                    # Package Manager 관리 (수동 편집 X)
```

---

## 3. 핵심 시스템 모듈

### 3-1. ResourceManager
자원(식량·나무·마나 등) 의 자동 누적과 오프라인 진행을 담당한다.  
앱을 닫은 시간 동안 쌓인 자원을 재접속 시 계산해 지급한다 (`SaveManager` 저장 타임스탬프 활용).  
자원 증가/감소 이벤트를 `UIManager` 에 브로드캐스트하여 HUD 를 갱신한다.

```csharp
// 핵심 메서드 시그니처 (PoC)
public class ResourceManager : MonoBehaviour
{
    public void AddResource(ResourceType type, float amount);
    public bool SpendResource(ResourceType type, float amount);
    public float GetOfflineGain(ResourceType type, float elapsedSeconds);
}
```

### 3-2. BuildingManager
시설(오두막, 우물, 도장 등) 의 건설·업그레이드를 담당한다.  
각 시설의 스펙은 `BuildingData` ScriptableObject 에 정의되어 있고, 레벨업 비용·생산량을 참조한다.  
건설 완료 후 `ResourceManager` 에 자원 생산 속도를 등록한다.

```csharp
public class BuildingManager : MonoBehaviour
{
    public bool TryBuildOrUpgrade(BuildingData data, int slotIndex);
    public int GetBuildingLevel(string buildingId);
}
```

### 3-3. CharacterManager
도깨비·요괴 등 SD 캐릭터의 배치·애니메이션·상태를 담당한다.  
캐릭터는 `CharacterData` ScriptableObject 에 스탯이 정의되어 있고, 씬에 Prefab 으로 배치된다.  
PoC 에서는 캐릭터 배치 UI 와 기본 Idle 애니메이션만 구현한다.

```csharp
public class CharacterManager : MonoBehaviour
{
    public void PlaceCharacter(CharacterData data, Vector2 position);
    public List<CharacterData> GetUnlockedCharacters();
}
```

### 3-4. MiniGameManager
미니게임 씬으로의 진입·완료·보상 지급을 담당한다.  
`SceneManager.LoadScene("MiniGameScene")` 으로 전환하고, 완료 후 결과를 `ResourceManager` 에 전달한다.  
PoC 에서는 1종 미니게임(낚시 또는 도깨비 달리기)만 구현한다.

```csharp
public class MiniGameManager : MonoBehaviour
{
    public void EnterMiniGame(string miniGameId);
    public void CompleteMiniGame(MiniGameResult result);
}
```

### 3-5. SaveManager
게임 상태를 JSON 파일로 로컬 저장·불러오기한다.  
`Application.persistentDataPath` 경로에 `save.json` 으로 저장한다 (Android 내부 저장소 자동 매핑).  
PoC 에서는 서버 없이 단말 저장만 사용한다. 클라우드 저장은 본 빌드 과제.

```csharp
public class SaveManager : MonoBehaviour
{
    public void Save(GameSaveData data);
    public GameSaveData Load();
    public bool HasSaveFile();
}

[System.Serializable]
public class GameSaveData
{
    public long lastSaveTimestamp;        // Unix timestamp (초)
    public Dictionary<string, float> resources;
    public Dictionary<string, int> buildingLevels;
    public List<string> unlockedCharacters;
    public int playerLevel;
}
```

### 3-6. UIManager
화면 전환과 HUD(자원 표시, 상단 정보) 를 담당한다.  
팝업(건설, 캐릭터, 미니게임 목록)의 열기/닫기를 중앙에서 관리한다.  
`ResourceManager` 의 이벤트를 구독하여 자원 수치를 실시간으로 갱신한다.

```csharp
public class UIManager : MonoBehaviour
{
    public void ShowPopup(PopupType type);
    public void HidePopup(PopupType type);
    public void UpdateResourceDisplay(ResourceType type, float value);
}
```

---

## 4. 데이터 모델 (ScriptableObject 기반)

ScriptableObject 는 Unity 에디터에서 **에셋 파일** 형태로 데이터를 저장한다.  
코드로 "값을 넣어두는 DB 레코드" 처럼 사용하며, 런타임에 읽기 전용으로 참조한다.

### BuildingData
```csharp
[CreateAssetMenu(menuName = "GameData/Building")]
public class BuildingData : ScriptableObject
{
    public string buildingId;            // 고유 식별자 (예: "goblin_hut")
    public string displayName;           // 표시 이름 (한국어)
    public int maxLevel;
    public ResourceCost[] upgradeCosts;  // 레벨별 업그레이드 비용
    public float[] productionPerSecond;  // 레벨별 자원 생산량/초
    public ResourceType producedResource;
    public Sprite buildingSprite;
    public GameObject buildingPrefab;
}

[System.Serializable]
public struct ResourceCost
{
    public ResourceType type;
    public float amount;
}
```

### CharacterData
```csharp
[CreateAssetMenu(menuName = "GameData/Character")]
public class CharacterData : ScriptableObject
{
    public string characterId;           // 예: "dokkaebi_basic"
    public string displayName;           // 예: "도깨비 (기본)"
    public CharacterRarity rarity;       // Common / Rare / Epic
    public float bonusMultiplier;        // 자원 생산 보너스 배율
    public Sprite portraitSprite;
    public RuntimeAnimatorController animator;
    public string unlockCondition;       // 잠금 해제 조건 설명
}
```

### ResourceConfig
```csharp
[CreateAssetMenu(menuName = "GameData/ResourceConfig")]
public class ResourceConfig : ScriptableObject
{
    public float offlineCapHours;        // 오프라인 누적 최대 시간 (예: 8시간)
    public float baseProductionMultiplier;
    public ResourceTypeConfig[] resourceTypes;
}

[System.Serializable]
public struct ResourceTypeConfig
{
    public ResourceType type;
    public string displayName;           // 예: "식량", "나무", "마나"
    public Sprite icon;
    public float initialAmount;
    public float maxStorage;
}
```

---

## 5. 씬 구조

```
BootScene (부팅)
  └─ 역할: 저장 데이터 로드, 매니저 초기화, 로딩 UI 표시
  └─ 전환: 저장 있음 → MainVillageScene / 처음 실행 → 튜토리얼 플로우 → MainVillageScene

MainVillageScene (메인 마을)
  └─ 역할: 방치형 핵심 루프 (마을 보기, 시설 건설, 캐릭터 배치, 자원 HUD)
  └─ 전환: 미니게임 버튼 탭 → MiniGameScene / 앱 종료 → SaveManager.Save() 호출

MiniGameScene (미니게임)
  └─ 역할: 단발 미니게임 실행, 결과 화면 표시
  └─ 전환: 완료/나가기 → MainVillageScene (결과 데이터 전달 후)
```

### 씬 전환 패턴 (PoC)
```csharp
// 간단한 씬 전환 예시
SceneManager.LoadScene("MiniGameScene");

// 데이터 전달은 싱글턴 MiniGameManager 를 통해 (PoC 방식)
MiniGameManager.Instance.PrepareAndEnter("fishing_game");
```

---

## 6. 매니저 싱글턴 패턴

PoC 에서는 각 매니저를 싱글턴으로 구성한다. 씬 전환에도 유지되도록 `DontDestroyOnLoad` 를 사용한다.

```csharp
// 모든 매니저의 공통 기본 패턴
public class ResourceManager : MonoBehaviour
{
    public static ResourceManager Instance { get; private set; }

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
}
```

`BootScene` 에 빈 `GameObject` ("GameManagers") 를 만들고 모든 매니저 컴포넌트를 여기에 붙인다.

---

## 7. PoC 한계 (의도적 제약)

| 항목 | PoC 구현 | 본 빌드 시 필요한 것 |
|------|---------|------------------|
| **저장** | 로컬 JSON (`Application.persistentDataPath`) | 서버 클라우드 저장, 위변조 방지 |
| **네트워크** | 없음 (완전 오프라인) | 서버 API (랭킹, 동맹, LiveOps) |
| **멀티플레이** | 없음 (싱글 플레이만) | 동맹 시스템, PvP 매칭 |
| **아트** | Placeholder sprite (무료 에셋 또는 도형) | 정식 SD 캐릭터·배경 아트 (외주) |
| **미니게임** | 1종 구현 | 5-7종 (Tundra Games 패턴) |
| **수익화** | 없음 | 배틀패스, Cosmetic shop, IAP |
| **분석** | 없음 | Firebase Analytics, A/B 테스트 |
| **푸시 알림** | 없음 | Firebase Cloud Messaging |
| **다국어** | 한국어만 | Unity Localization Package |
| **물리·조명** | 최소 (URP 2D 기본) | 2D Lights, 파티클 이펙트 |

---

## 메모

- PoC 아키텍처는 의도적으로 단순하다. 싱글턴 패턴은 프로덕션에서 EventBus/ServiceLocator 패턴으로 교체 권장
- ScriptableObject 데이터 구조는 본 빌드에서도 유효하다. 단 서버 데이터 동기화 레이어 추가 필요
- `BuildingData.upgradeCosts` 의 배열 인덱스 = 레벨 (0-based). 레벨 1 비용 = `upgradeCosts[0]`
- PoC 씬 전환 중 메모리 관리는 `SceneManager.LoadScene` 기본 동작(이전 씬 언로드)으로 처리
- **재검토 항목 (본 빌드 시)**: 매니저 싱글턴 → DI 컨테이너 (Zenject/VContainer) 교체, 로컬 JSON 저장 → 암호화, Addressables 도입으로 에셋 번들 관리
