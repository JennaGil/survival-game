# 아키텍처 (02-architecture)

> 작성일: 2026-04-26 (전면 재작성) | tech-architect
>
> 대상: PoC 수준 Flutter 아키텍처. `01-stack-decision.md` 의 결정 (Flutter + Dart + Provider + shared_preferences) 기반.
> 청중: 백엔드 (Java/Spring) 출신 1인 개발자. Spring 비유 적극 활용.

---

## 1. Flutter / Dart 빠른 설명 (Java 비유 5~7개)

| Flutter / Dart 개념 | Java / Spring 비유 | 한 줄 설명 |
|--------------------|------------------|----------|
| **Widget** | JSP 태그 / React Component | UI 의 단위. `Column`, `Text`, `ElevatedButton` 등을 트리로 조립해 화면을 구성 |
| **`StatelessWidget`** | 순수 함수형 JSP 조각 | 상태 없는 widget. 입력 (props) 만으로 출력 결정 |
| **`StatefulWidget` + `State`** | JSF managed bean (request scope) | 자기 자신의 상태를 가진 widget. `setState()` 호출로 재빌드 |
| **`ChangeNotifier`** | `ApplicationEventPublisher` | 상태 변경 시 `notifyListeners()` 로 구독자에게 방송 |
| **`Provider<T>` + `MultiProvider`** | Spring `ApplicationContext` + `@Bean` | 싱글턴 service 등록 컨테이너. 어디서든 `context.read<T>()` 로 주입 |
| **`context.watch<T>()`** | `@Autowired` + 변경 감지 | 의존성 주입 + 변경 시 widget 자동 재빌드 |
| **`Future` / `async-await`** | `CompletableFuture` / `@Async` | Dart 의 비동기 모델. Java 와 거의 동형 |
| **`Stream`** | RxJava `Observable` / Spring `Flux` | 시간에 따른 값 시퀀스. (PoC 에선 직접 사용 적음) |
| **`pubspec.yaml`** | `pom.xml` / `build.gradle` | 의존성 선언 + 메타데이터 |
| **`flutter pub get`** | `mvn install` / `gradle build` | 의존성 fetch |
| **hot reload (`r` 키)** | Spring DevTools restart | 코드 변경 → 0.5~1초 내 화면 반영, state 보존 |

### 가장 중요한 멘탈 모델 한 문장
> "**Widget = build() 메서드가 반환하는 view tree**, **상태 = ChangeNotifier 를 extends 한 service 클래스**, **둘을 묶는 풀 = Provider (=Spring ApplicationContext)**".

---

## 2. 디렉토리 구조 (lib/ 풀 트리)

```
idle_survival_game/                  ← Flutter 프로젝트 루트
├── android/                         ← Android 빌드 설정 (자동 생성)
├── ios/                             ← iOS (Phase 5 결정, 무시)
├── lib/                             ← Dart 소스 코드 (= Java src/main/java)
│   ├── main.dart                    ← entry point. main() 함수, runApp()
│   ├── app.dart                     ← MaterialApp 루트, 라우팅 테이블
│   │
│   ├── core/                        ← 도메인 service (Spring @Service 계층)
│   │   ├── game_state.dart          ← Provider root (전역 game 상태 컨테이너)
│   │   ├── resource_manager.dart    ← ChangeNotifier + Timer (idle 자원 누적)
│   │   ├── building_manager.dart    ← ChangeNotifier (시설 레벨·업그레이드)
│   │   └── save_manager.dart        ← shared_preferences 래퍼 (정적 함수)
│   │
│   ├── data/                        ← 도메인 모델 (Spring @Entity / DTO)
│   │   ├── building_data.dart       ← const class (시설 카탈로그 정적 정의)
│   │   ├── game_save_data.dart      ← toJson / fromJson (직렬화 모델)
│   │   └── resource_type.dart       ← enum (FOOD, WOOD, SPIRIT, GOBLIN_FIRE)
│   │
│   ├── screens/                     ← 화면 단위 widget (= Spring @Controller 의 view 반환)
│   │   ├── boot_screen.dart         ← 저장 로드 + 오프라인 정산 + village 전환
│   │   ├── village_screen.dart      ← 메인 마을 (자원 HUD + 시설 배치)
│   │   └── yutnori_screen.dart      ← 윷놀이 미니게임
│   │
│   ├── widgets/                     ← 재사용 component (JSP fragment)
│   │   ├── resource_hud.dart        ← 화면 상단 자원 4종 표시 widget
│   │   ├── building_card.dart       ← 시설 1개 카드 (이름/레벨/업그레이드 버튼)
│   │   └── yutnori_board.dart       ← 윷놀이 보드 + 말 표시
│   │
│   └── utils/                       ← 잡 유틸
│       └── time_utils.dart          ← 오프라인 경과 시간 계산 등
│
├── assets/                          ← 정적 에셋 (PoC 에선 거의 미사용)
│   └── (필요 시 이미지·폰트)
│
├── test/                            ← 단위 테스트 (= src/test/java)
│
├── pubspec.yaml                     ← 의존성 + 메타 (= pom.xml)
├── analysis_options.yaml            ← lint 규칙 (= checkstyle.xml)
└── README.md
```

### 디렉토리 설계 원칙
- **3계층** (Spring 친숙): `core/` (서비스) ← `data/` (모델) → `screens/`·`widgets/` (뷰).
- 의존 방향: `screens` / `widgets` → `core` → `data`. `core` 가 `screens` 를 import 하지 않는다 (역의존 금지).
- PoC 단계는 한 폴더 안에 평평하게 둠 (sub-package 분기는 over-engineering).

---

## 3. 핵심 매니저 모듈

> 각 매니저는 `extends ChangeNotifier`. Spring `@Service` 의 싱글턴 + 이벤트 발행자 역할.
> Provider 컨테이너에 등록되어 모든 widget 에서 주입받음.

### 3-1. `ResourceManager extends ChangeNotifier`
**역할**: 자원 4종 (FOOD, WOOD, SPIRIT, GOBLIN_FIRE) 의 현재 양·생산률·캡 관리. `Timer.periodic` 으로 1초마다 자동 누적.

```dart
class ResourceManager extends ChangeNotifier {
  final Map<ResourceType, int> _amounts = {...};      // 현재 보유량
  final Map<ResourceType, int> _ratesPerSec = {...};  // 초당 생산
  final Map<ResourceType, int> _caps = {...};          // 자원 캡

  Timer? _tickTimer;

  // 1초 tick: 모든 자원에 ratesPerSec 만큼 더하고 cap clip 후 notify
  void start();

  // 시설 업그레이드 시 호출: 자원 차감
  bool spend(ResourceType type, int amount);

  // 오프라인 정산: 경과 시간 × ratesPerSec 일괄 누적 (cap 초과분 폐기)
  void applyOfflineGain(Duration elapsed);

  // 시설/영웅이 생산률 변경 시 호출
  void setRate(ResourceType type, int newRatePerSec);

  // getter
  int amountOf(ResourceType type);
  int rateOf(ResourceType type);
  int capOf(ResourceType type);
}
```

### 3-2. `BuildingManager extends ChangeNotifier`
**역할**: 시설 7종 (도토리밭·신나무숲·제단·도깨비 화로·마을 회관·훈련장·마당) 의 레벨·업그레이드 큐 관리. 업그레이드 시 ResourceManager 와 협업.

```dart
class BuildingManager extends ChangeNotifier {
  final ResourceManager _resourceManager;             // 의존성 주입
  final Map<String, int> _levels = {};                // 시설 id → 현재 레벨
  // 업그레이드 진행 중 큐 (PoC 는 즉시 완료, Phase 4 에서 시간 큐 도입)

  BuildingManager(this._resourceManager);

  int levelOf(String buildingId);

  // 업그레이드 시도. 자원 차감 + 레벨 +1 + 생산률 갱신
  bool tryUpgrade(String buildingId);

  // 시설 레벨에 따른 생산률 재계산 → ResourceManager.setRate()
  void recalculateProduction();

  // 직렬화
  Map<String, int> levelsSnapshot();
  void restoreLevels(Map<String, int> levels);
}
```

### 3-3. `SaveManager` (정적 함수 + shared_preferences)
**역할**: 게임 상태 직렬화 / 역직렬화. shared_preferences 단일 키 (`game_save`) 에 JSON 문자열로 저장.

```dart
class SaveManager {
  static const String _key = 'game_save';

  // 저장: GameSaveData → toJson() → JSON string → SharedPreferences
  static Future<void> save(GameSaveData data);

  // 로드: SharedPreferences → JSON string → fromJson() → GameSaveData
  // 저장 없으면 null 반환 (= 신규 유저)
  static Future<GameSaveData?> load();

  // 디버그/리셋용
  static Future<void> clear();
}
```

### 3-4. `GameState` (Provider root)
**역할**: 위 매니저 3종을 묶어 Provider tree 의 루트로 제공. `MultiProvider` 로 `MaterialApp` 위에 wrap.

```dart
// app.dart 에서:
MultiProvider(
  providers: [
    ChangeNotifierProvider(create: (_) => ResourceManager()..start()),
    ChangeNotifierProxyProvider<ResourceManager, BuildingManager>(
      create: (ctx) => BuildingManager(ctx.read<ResourceManager>()),
      update: (ctx, rm, prev) => prev ?? BuildingManager(rm),
    ),
  ],
  child: MaterialApp(...),
)
```

> Spring 비유: `MultiProvider` = `@Configuration` 클래스의 `@Bean` 모음. 각 `ChangeNotifierProvider` = `@Bean` + `@Scope("singleton")`.

---

## 4. 데이터 모델 (`lib/data/`)

### 4-1. `ResourceType` (enum)
```dart
enum ResourceType { food, wood, spirit, goblinFire }
```
- GDD 의 `FOOD`, `WOOD`, `SPIRIT`, `GOBLIN_FIRE` 4종에 대응.

### 4-2. `BuildingData` (const class)
```dart
@immutable
class BuildingData {
  final String id;                     // 'BLDG_ACORN_FARM' 등
  final String displayName;            // '도토리밭'
  final ResourceType produces;         // 생산 자원 (마을 회관·훈련장은 null)
  final ResourceType upgradeCost;      // 업그레이드 재화
  final List<int> upgradeCostByLevel;  // 레벨별 비용 테이블
  final List<int> productionByLevel;   // 레벨별 생산률 (초당)

  const BuildingData({...});
}

// 정적 카탈로그
const Map<String, BuildingData> kBuildingCatalog = {
  'BLDG_ACORN_FARM': BuildingData(
    id: 'BLDG_ACORN_FARM',
    displayName: '도토리밭',
    produces: ResourceType.food,
    upgradeCost: ResourceType.wood,
    upgradeCostByLevel: [0, 50, 120, 250, 500, 1000],
    productionByLevel: [0, 1, 2, 4, 7, 12],
  ),
  // ... 6종 추가
};
```
> Spring 비유: `@ConfigurationProperties` 로 yaml 에서 읽어오던 정적 카탈로그를 const map 으로 hard-code.

### 4-3. `GameSaveData` (직렬화 모델)
```dart
class GameSaveData {
  final Map<ResourceType, int> resourceAmounts;
  final Map<String, int> buildingLevels;
  final DateTime lastSavedAt;          // 오프라인 정산 기준 시각

  GameSaveData({...});

  Map<String, dynamic> toJson();
  factory GameSaveData.fromJson(Map<String, dynamic> json);
}
```
> Spring 비유: Jackson `@JsonSerialize` 모델. 단 Dart 는 reflection 기반 자동 직렬화가 약해 `toJson` / `fromJson` 직접 작성 (또는 `json_serializable` 코드 생성기 추후 도입).

---

## 5. 화면 구성 (`lib/screens/`)

### 5-1. 라우팅 (Navigator.pushNamed)
`app.dart` 에서 라우팅 테이블 선언:
```dart
MaterialApp(
  initialRoute: '/boot',
  routes: {
    '/boot': (ctx) => const BootScreen(),
    '/village': (ctx) => const VillageScreen(),
    '/yutnori': (ctx) => const YutnoriScreen(),
  },
)
```
> Spring 비유: `@RequestMapping` 의 path → controller 매핑.

### 5-2. 화면 흐름
```
BootScreen
  ├─ SaveManager.load()
  ├─ 오프라인 경과 계산 (now - lastSavedAt)
  ├─ ResourceManager.applyOfflineGain(elapsed)
  ├─ "오프라인 보상 X 획득!" 요약 다이얼로그 표시
  └─ Navigator.pushReplacementNamed('/village')

VillageScreen (메인 화면)
  ├─ 상단: ResourceHUD (자원 4종 실시간)
  ├─ 중앙: 시설 카드 grid (BuildingCard × 7)
  └─ 하단: "윷놀이" 진입 버튼 → Navigator.pushNamed('/yutnori')

YutnoriScreen
  ├─ YutnoriBoard widget
  ├─ "윷 던지기" 탭 1회 → Random 결과 → 말 이동 애니메이션
  ├─ AI 상대 자동 턴
  └─ 종료 시 보상 → Navigator.pop()
```

### 5-3. `BootScreen` 의 핵심 로직
```dart
@override
void initState() {
  super.initState();
  _bootSequence();
}

Future<void> _bootSequence() async {
  final save = await SaveManager.load();

  if (save != null) {
    // 1. 매니저에 데이터 복원
    context.read<ResourceManager>().restoreFrom(save);
    context.read<BuildingManager>().restoreLevels(save.buildingLevels);

    // 2. 오프라인 경과 계산
    final elapsed = DateTime.now().difference(save.lastSavedAt);

    // 3. 오프라인 정산 (cap 적용)
    context.read<ResourceManager>().applyOfflineGain(elapsed);

    // 4. 요약 다이얼로그 (UX 요구사항: 3초 내)
    await _showOfflineSummaryDialog(elapsed);
  }

  // 5. village 로 전환
  if (mounted) Navigator.pushReplacementNamed(context, '/village');
}
```

---

## 6. 핵심 idle 루프

### 6-1. 자원 자동 누적
`ResourceManager.start()` 에서 `Timer.periodic(Duration(seconds: 1), ...)` 으로 1초 tick.
```dart
void start() {
  _tickTimer?.cancel();
  _tickTimer = Timer.periodic(const Duration(seconds: 1), (_) {
    bool changed = false;
    for (final type in ResourceType.values) {
      final current = _amounts[type] ?? 0;
      final cap = _caps[type] ?? 0;
      final rate = _ratesPerSec[type] ?? 0;
      if (current < cap && rate > 0) {
        _amounts[type] = (current + rate).clamp(0, cap);
        changed = true;
      }
    }
    if (changed) notifyListeners();   // → widget 자동 재빌드
  });
}
```
> Spring 비유: `@Scheduled(fixedRate = 1000)` + `eventPublisher.publishEvent(new ResourceTickEvent())`.

### 6-2. 오프라인 정산
```dart
void applyOfflineGain(Duration elapsed) {
  final seconds = elapsed.inSeconds.clamp(0, 72 * 3600);  // 72h cap (GDD F-IP-02)
  for (final type in ResourceType.values) {
    final rate = _ratesPerSec[type] ?? 0;
    final cap = _caps[type] ?? 0;
    final gained = rate * seconds;
    final current = _amounts[type] ?? 0;
    _amounts[type] = (current + gained).clamp(0, cap);
  }
  notifyListeners();
}
```

### 6-3. 자동 저장
- 앱 lifecycle 이벤트 (`WidgetsBindingObserver.didChangeAppLifecycleState`) 의 `paused` 상태에서 `SaveManager.save()` 호출.
- 추가로 30초마다 주기적 auto-save (Timer 기반) 권장. PoC 단계는 lifecycle 만으로 충분.

---

## 7. 윷놀이 미니게임 모듈 (간략 spec)

`YutnoriScreen` + `YutnoriBoard` widget 의 핵심 로직만:

```dart
class YutnoriScreen extends StatefulWidget {...}

class _YutnoriScreenState extends State<YutnoriScreen> {
  int _playerPosition = 0;     // 0 ~ 28 (윷판 좌표)
  int _aiPosition = 0;
  bool _isPlayerTurn = true;
  String _lastResult = '';     // '도', '개', '걸', '윷', '모'

  // 윷 4개 던지기: 각각 평/등 (50/50). 결과 = 등의 개수
  // 0=모(5), 1=도(1), 2=개(2), 3=걸(3), 4=윷(4)
  void _throwYut() {
    final rng = Random();
    final backs = List.generate(4, (_) => rng.nextBool() ? 1 : 0)
        .reduce((a, b) => a + b);
    final move = (backs == 0) ? 5 : (backs == 4 ? 4 : backs);
    final resultName = ['모','도','개','걸','윷'][backs == 0 ? 0 : backs];

    setState(() {
      _lastResult = resultName;
      if (_isPlayerTurn) {
        _playerPosition = (_playerPosition + move).clamp(0, 28);
      } else {
        _aiPosition = (_aiPosition + move).clamp(0, 28);
      }
    });

    // 종료 검사
    if (_playerPosition >= 28 || _aiPosition >= 28) {
      _showResultAndReturn();
      return;
    }

    // 윷·모면 한 번 더, 아니면 턴 교대
    if (move != 4 && move != 5) {
      _isPlayerTurn = !_isPlayerTurn;
      if (!_isPlayerTurn) Future.delayed(Duration(seconds: 1), _throwYut); // AI 턴
    }
  }
}
```
- `YutnoriBoard` 는 `CustomPainter` 로 윷판 격자 그리기 + `Stack` + `Positioned` 으로 말 위치 표시.
- PoC 는 색상 원으로 말 표시 (placeholder).

---

## 8. PoC 한계 표

| # | 한계 | 향후 보강 시점 |
|---|------|--------------|
| 1 | 서버 없음 (단말 로컬 저장만) | Phase 5 LiveOps — Firebase or 자체 백엔드 |
| 2 | 단일 단말 — 기기 변경 시 데이터 소실 | Phase 5 LiveOps — Google Play Games 계정 연동 |
| 3 | 미니게임 1종 (윷놀이) 만 — 카탈로그 5종 중 1종 | PoC v2 — 제기차기·떡 만들기 등 추가 |
| 4 | 시각 자산 = placeholder 색상 블록 + 텍스트만 | Phase 3 아트 디렉션 후 — flame + 스프라이트 도입 |
| 5 | 사운드/BGM 없음 | Phase 3 UX 후 — `audioplayers` package |
| 6 | 다국어 미지원 (한국어 hardcode) | Phase 5 글로벌 — `flutter_localizations` |
| 7 | 영웅 (HERO) 시스템 미구현 — 자원·시설만 | PoC v2 — HeroManager 추가 |
| 8 | 결제 (IAP) 없음 — BM 시뮬레이션만 | Phase 5 LiveOps — `in_app_purchase` plugin |
| 9 | 푸시 알림 없음 | Phase 5 LiveOps — `firebase_messaging` |
| 10 | 분석 (analytics) 없음 — 사용자 행동 측정 미실시 | PoC v2 — Firebase Analytics 또는 자체 로그 서버 |

---

## 9. 의존성 (`pubspec.yaml` 핵심)

```yaml
name: idle_survival_game
description: 한국 도깨비 마을 키우기 (PoC)
publish_to: 'none'

environment:
  sdk: '>=3.0.0 <4.0.0'
  flutter: '>=3.16.0'

dependencies:
  flutter:
    sdk: flutter
  provider: ^6.1.0
  shared_preferences: ^2.2.0

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^3.0.0

flutter:
  uses-material-design: true
  # assets: (필요 시 추가)
```

> 주의: Flame, Firebase, AdMob 등은 PoC 스코프 외. 추가 시점은 위 한계 표 참조.

---

## 10. 빌드·실행 흐름 (요약, 자세한 건 03)

```
[코드 편집]
   ↓ (Cmd+S 저장)
[VSCode + Flutter 확장 자동 hot reload]
   ↓ (0.5~1초)
[Chrome / 에뮬레이터 / 실기기 화면 갱신]
   ↓
[검증·iterate]
   ↓ (한 사이클 완료 시)
[git commit]
```

---

## 메모

### 검증 거리
- `Provider` + `Timer.periodic` 의 1초 tick 이 widget 트리 전체를 매번 재빌드하면 60FPS 에 영향. `Selector` 로 부분 watch 최적화 필요할 수 있음 — PoC 측정 후 결정.
- shared_preferences 의 동기 API (`getString`) 는 첫 호출에만 디스크 I/O. 이후 in-memory cache. 부팅 시 1회만 호출 → 성능 문제 없을 것.
- Dart 의 `Timer.periodic` 은 단일 스레드 (event loop) 기반. 백그라운드 (앱 minimize 시) 에는 멈추므로, 오프라인 정산은 `lastSavedAt` 타임스탬프 차이로 일괄 계산해야 한다 (Timer 의존 X).

### 후속 작업
- Phase 3 아트 디렉션 결과 받은 후 `flame` 도입 + Sprite·SpriteAnimation 워크플로우 별도 문서화 (`04-flame-integration.md` 등).
- 단위 테스트 (`test/`) 는 PoC 1차 통과 후 도입. 매니저 3종 (`ResourceManager`, `BuildingManager`, `SaveManager`) 의 로직 단위 테스트만 우선.
- `analysis_options.yaml` 에 `flutter_lints` 기본 + `prefer_const_constructors` 등 추가 권장 — PoC 코드 품질 일관성 위함.

### 디렉토리 1라인 정렬 원칙 (재확인)
- `core/` = "동작 (=service)", `data/` = "데이터 (=model)", `screens/` = "화면 (=controller+view)", `widgets/` = "조각", `utils/` = "잡 함수". 백엔드의 service/repository/model/controller 를 그대로 옮긴 구조라고 보면 됨.
