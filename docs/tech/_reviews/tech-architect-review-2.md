# tech-architect Review 2 — 2026-04-26 (Flutter 전환 라운드)

## 검토 결과: ✅ Approve

> Unity → Flutter 스택 전환을 정량 매트릭스 + 사용자 프로필(Java/Spring 출신, Agent autonomy 우선) 기반으로 정당화하고, PoC 부터 APK sideload 까지 4경로 워크플로우를 완결적으로 제시함. 지적 사항은 모두 "경미한 보완" 수준으로, 다음 prototype-builder 작업 전에 메모로 인지만 해두면 충분함.

---

## 파일별 상세

### 01-stack-decision.md

**잘된 점**
- 0절 "변경 요약" 표가 Unity → Flutter 의 모든 축(엔진/언어/UI 모델/state/저장/IDE) 변경을 한 눈에 정렬해 의사결정 추적성 확보. 이전 review-1 결정의 **명시적 폐기**가 첫 줄에 선언됨
- 평가 매트릭스 가중치 재조정(**Agent autonomy 30%** 신설)이 사용자 프로필 메모(`user-stack-pivot-unity-to-flutter`)의 "Agent autonomy 가 스택 결정의 1차 기준"을 정확히 반영. 가중치 변경 사유가 매트릭스 헤더에 명시됨
- 후보 4종(Unity/Flutter/Godot/**Kotlin Compose Multiplatform**)으로 확장. Kotlin Compose 가 Flutter 와 0.1점 차이까지 따라온다는 솔직한 기록은 결정의 견고성을 강화함 — "왜 Kotlin 이 아니고 Flutter 인가" 를 미니게임 표현력으로 명확히 차별화함
- Flutter 5점 항목(Agent autonomy / Hot reload / 라이선스)과 4·3점 항목(외주 풀 / 2D 적합성)의 비대칭이 솔직함. 점수 인플레이션 없음
- 7절 "trade-off" 표가 약점을 5개 명시 + 완화 방안. 검토 기준 7 (정직한 trade-off 기록) 충족
- 메모 "Unity 시도 실패의 회고"에서 교훈을 1줄 캡슐로 정리("에이전트 협업 환경에서는 코드만으로 100% 빌드 가능 = hard requirement") — 향후 스택 재결정 트리거로 재사용 가능

**지적 사항** (Approve 영향 없음, prototype-builder 작업 시 인지)
- 매트릭스의 **2D idle 게임 적합성** 가중치가 10% 로 낮춰짐. 이전 review-1 (Unity-era) 에서는 사실상 1순위 기준 중 하나였고, GDD 5장에서 정의된 미니게임 5종 중 일부(`MINI_GANGGANG` 협동, `MINI_SSIREUM` 격투)는 본격 2D 표현력이 필요해질 가능성이 큼. **PoC 1차 통과 후 flame 도입 시점에 가중치 재조정 검토** 권장 — 메모 "검증 거리"에 한 줄 추가하면 더 좋음
- 라이선스 표(6절)에 "Google 정책 단독 변경으로 fee 부과 불가능"으로 단정했지만, BSD 라이선스가 보장하는 것은 "기존 코드의 fork 가능성" 이지 "Google 이 향후 SDK 배포 정책을 변경하지 못함" 까지 아님. 표현은 현재 수준으로 충분하나 메모에 한 줄 caveat 추가가 더 정확. (Rework 사유 아님)
- 2절 매트릭스의 "Kotlin Compose **Hot reload 4점**" 은 Compose Multiplatform 의 현재 (2026 시점) 모바일 hot reload 가 아직 alpha-quality 인 점 감안하면 살짝 후함. 다만 결정에는 영향 없음

---

### 02-architecture.md

**잘된 점**
- 1절 Java/Spring 비유표 11종이 정확하고 일관됨:
  - **Widget ↔ JSP/React Component** — UI 단위라는 본질 정확
  - **`ChangeNotifier` ↔ `ApplicationEventPublisher`** — `notifyListeners()` = `publishEvent()` 매핑은 백엔드 출신에게 즉시 직관 형성
  - **`Provider<T>` ↔ `ApplicationContext + @Bean`** — DI 컨테이너 비유로 멘탈 모델 1:1 매핑
  - **`pubspec.yaml` ↔ `pom.xml`**, **`flutter pub get` ↔ `mvn install`**, **`Future` ↔ `CompletableFuture`** 모두 정확
- "가장 중요한 멘탈 모델 한 문장"이 비유표를 한 줄로 압축해 첫 진입자에게 손에 잡히는 anchor 제공
- 2절 디렉토리 구조가 Spring 의 service/repository/model/controller 매핑(`core/` ↔ service, `data/` ↔ model, `screens/` ↔ controller+view)으로 일관. PoC 단계 평평한 구조 + 과잉 추상화 없음 (검토 기준 3 충족)
- 3절 매니저 3종 모두 `extends ChangeNotifier` 단일 패턴으로 통일. 의존성 주입(`BuildingManager(this._resourceManager)`) + `ChangeNotifierProxyProvider` 사용 예시까지 명시
- 6-1 idle 자원 누적 코드(`Timer.periodic(Duration(seconds: 1), ...)`)에 cap clip 로직 + `notifyListeners()` 호출이 한 함수에 깔끔히 들어있음. **검토 기준 4 (Idle 게임 적합성)** 충족
- 6-2 오프라인 정산: `elapsed.inSeconds.clamp(0, 72 * 3600)` 으로 GDD 2.2절 "오프라인 누적 캡 72시간"을 직접 반영. **GDD 정합성 (검토 기준 5) 충족** — 단순 명문화가 아니라 코드 한 줄로 cap 강제
- 7절 윷놀이 로직: 4개 윷의 등 개수 → 결과(도/개/걸/윷/모) 매핑이 정확. `move != 4 && move != 5` 시 턴 교대 = 전통 윷놀이 룰 충실(윷·모 시 한 번 더 던지기)
- 8절 PoC 한계 표 10항목 — 서버/단말 변경/미니게임 추가/시각/사운드/다국어/영웅/IAP/푸시/analytics 모두 phase 별로 보강 시점 명시. **GDD 와의 gap (HERO 시스템 미구현 등) 을 솔직히 표 8번에 기록함**
- 메모 "검증 거리"의 `Selector` 부분 watch 최적화 언급, `Timer.periodic` 의 백그라운드 정지 + `lastSavedAt` 타임스탬프 의존성은 Dart 런타임에 대한 정확한 이해를 보여줌

**지적 사항** (Approve 영향 없음)
- 4-2절 `BuildingData.upgradeCost` 는 단일 `ResourceType` 으로 정의되어 있는데, GDD 4장 표에서 마을 회관(`BLDG_VILLAGE_HALL`)의 업그레이드 재화는 "ALL"(다종 자원)로 명시됨. 단일 타입 필드로는 표현 불가 → PoC 한정으로 마을 회관만 4종 자원 평등 차감 등 우회 또는 `Map<ResourceType, int>` 로 확장 필요. **메모에 한 줄만 추가하면 충분** (PoC v0 에서는 마을 회관만 특수 처리하거나 단일 자원으로 단순화 가능)
- 4-2절 `BuildingData.upgradeCostByLevel: [0, 50, 120, ...]` 가 0레벨 시작인데 코드 다른 곳에서는 레벨 1~5 가정. 첫 인덱스가 sentinel(0) 인지 미사용인지 주석으로 명시 권장
- 7절 윷놀이의 `_lastResult` 표시에 **"뒷도"(back-do, 도이지만 -1칸 후퇴) 부재**. 전통 윷놀이의 5번째 결과를 PoC 에서 의도적으로 단순화한 것으로 보이나, 메모에 "PoC 단순화: 뒷도 제외, 5결과만"을 1줄 명시 권장
- 7절 윷놀이 `Future.delayed(Duration(seconds: 1), _throwYut)` 의 AI 턴은 `mounted` 체크 없이 호출됨 → 화면 이탈 시 setState 에러 가능. PoC 단계 무시 가능하나 prototype-builder 가 `if (!mounted) return;` 가드 추가 권장
- 5-3절 BootScreen 의 `_showOfflineSummaryDialog(elapsed)` 는 시그니처만 보일 뿐 실제 GDD 8.1 "복귀 3초 내 요약 화면" 의 3초 제약을 어떻게 충족하는지 본문에 미명시. 다만 placeholder 다이얼로그의 단순한 UX 라 PoC 단계 무시 가능
- 9절 `pubspec.yaml` 의 `flutter: '>=3.16.0'` 은 SDK constraint 가 아니라 Flutter SDK 버전 hint. Dart SDK constraint(`sdk: '>=3.0.0 <4.0.0'`) 만으로 사실상 충분 — 실제 prototype-builder 가 `flutter create` 결과를 그대로 쓰면 자동 정합

---

### 03-poc-workflow.md

**잘된 점**
- 0절 빠른 의사결정 표가 4경로(Chrome / 에뮬레이터 / 실기기 / APK sideload)를 한 눈에 비교 + **권장 1주차 워크플로우**를 한 줄로 정리. 검토 기준 6 (PoC 워크플로우 완결성) 충족
- 1-1절 Flutter 설치를 Homebrew(권장) + git clone(대안) 두 옵션으로 제시 + 검증 명령(`flutter --version`)의 **예상 출력 예시까지 포함**. 사용자가 "성공/실패"를 즉시 판별 가능
- 1-2절 `flutter doctor` 결과를 [✓] / [!] / [✗] 별로 해석 가이드 제공. **"Android 안 할 거면 [✓] Chrome 까지로 충분, 할 거면 Android toolchain 까지" 규칙**이 현실적
- 1-3절 Android Studio + SDK 설치를 GUI 단계까지 명시(SDK Manager 에서 체크할 컴포넌트 목록 5개 정확). 라이선스 동의(`flutter doctor --android-licenses`)도 누락 없음
- 2~5절 4경로 모두 동일 구조(사전 요구 / 실행 / 예상 소요 / 트러블슈팅)로 통일. 인지 부하 낮음
- 2절 `flutter run -d chrome` 은 검토 기준 6 ("한 명령으로 결과 보기") 정확히 만족 — `-d chrome` 옵션까지 명시(메모리의 "명령어는 정확히 복사 가능하게" 준수)
- 3절 에뮬레이터 트러블슈팅의 **Apple Silicon vs Intel HAXM 차이** 를 정확히 구분("Apple Silicon Mac 은 HAXM 불필요, 자동 ARM 가속")
- 4절 실기기 USB 디버깅: Galaxy 일부 모델의 "USB 디버깅(보안 설정)" 별도 ON 같은 한국 사용자 환경 특화 팁 포함
- 5절 APK 빌드: Debug / Release 두 옵션 + sideload 두 방법(adb / 파일 공유) 제시. `INSTALL_FAILED_USER_RESTRICTED` 같은 실제 발생 가능 에러 메시지 → fix 매핑이 백엔드 디버깅 모드 사용자에게 친화적
- 6절 일상 iteration 흐름이 평일/주말/2주마다 단위로 시간축에 나뉘어 있음 — 사용자가 워크플로우를 행동 패턴으로 내재화 가능
- 8절 cheat sheet 가 환경 검증 / 의존성 / 디바이스 / 실행 / 빌드 / 정리 / 분석 7 카테고리로 정렬됨. 즉시 복사 가능
- 메모의 "단계별 우선순위 재확인" Day 1 → Day 7 → Week 2 일정 — prototype-builder 가 즉시 첫 인풋으로 사용 가능

**지적 사항** (Approve 영향 없음)
- 1-5절 프로젝트 생성 위치가 메모 "프로젝트 위치 결정"에서 "옵션 A(현 repo 안 `app/`) 권장"으로 결론 내려져 있는데, 본문 1-5절은 `cd ~/projects` 로 시작해 별도 디렉토리 가정으로 작성됨 — **본문과 메모가 미세 충돌**. prototype-builder 진입 전에 `app/` 디렉토리로 통일 권장 (사용자에게 명시적으로 결정 요청 또는 본 문서 1-5절 경로를 `cd /Users/kwonjen/projects/idle-survival-game && flutter create app/...` 형태로 수정)
- 1-1절 Flutter 설치 Homebrew 옵션이 "PATH 자동 등록" 으로 단정되어 있으나, `brew install --cask flutter` 는 `/opt/homebrew/Caskroom/flutter/.../bin` 경로를 PATH 에 직접 넣지 않는 경우가 있음(zsh 기본 설정 + 새 터미널 필요). 사용자 환경에서 실제 검증 후 보강 필요 — 메모 "검증 거리"에 일부 반영됨
- 5절 Release APK 빌드 시 "임시 debug 키로 서명" 이라고 했는데 정확히는 `flutter build apk --release` 는 키스토어가 없으면 빌드 실패하거나 unsigned APK 생성 (Flutter 버전·gradle 설정에 따라 다름). 실제 사용자가 `flutter build apk --release` 를 처음 실행 시 에러 만날 가능성 — `--debug` 우선 시도 권장 또는 keystore 셋업 한 줄 추가가 안전. 단 메모리에 "사용자가 막히면 즉시 파악" 패턴이 있으므로 prototype-builder 첫 시도 시 발생하면 그때 보강해도 됨
- 7절 iOS 옵션은 현재 PoC 스코프 외이므로 적절. 단 1줄로 "Phase 5 결정 시 04-ios-build.md 작성" 만 명시되면 충분 (이미 명시됨, OK)

---

## Cross-cut 일관성 점검

| 항목 | 01 | 02 | 03 | 정합 |
|------|-----|-----|-----|------|
| Flutter 3.x stable / Dart 3.x | ✅ | ✅ (`pubspec.yaml` `sdk: '>=3.0.0 <4.0.0'`) | ✅ (`flutter --version` 예시) | OK |
| `provider: ^6.1.0` / `shared_preferences: ^2.2.0` | ✅ | ✅ | ✅ (`flutter pub get` 안내) | OK |
| Android minSdk 24 / targetSdk 34 | ✅ (5절 표) | (미명시, OK) | ✅ (1-3절 SDK 34) | OK |
| GDD 자원 4종 (FOOD/WOOD/SPIRIT/GOBLIN_FIRE) | — | ✅ (`enum ResourceType`) | — | OK |
| GDD 시설 7종 | — | ✅ (3-2절 주석에 7종 명시) | — | OK |
| GDD 오프라인 캡 72시간 (F-IP-02) | — | ✅ (`72 * 3600` clamp) | — | OK |
| GDD 미니게임 1종 PoC = 윷놀이 | — | ✅ (7절 코드 구현) | — | OK |
| Spring 비유 일관성 | (Bean/Provider 매핑) | (모든 매니저에 `@Service` 비유) | (`flutter pub get` ↔ `mvn install`) | OK |
| Hot reload 0.5초 강조 | ✅ | ✅ (1절 표) | ✅ (2절 `r` 키) | OK |

검토 결과: 세 문서 간 모순 없음. 사용자 프로필 + GDD + 스택 결정이 모두 정합적으로 연결됨.

---

## 종합 평가

| 검토 기준 | 01 | 02 | 03 | 통과 |
|----------|----|----|----|------|
| 1. 사용자 프로필 정렬 (백엔드/Unity 포기/Agent autonomy) | ✅ | ✅ | ✅ | ✅ |
| 2. 스택 결정 정량성 (4후보 가중치 매트릭스) | ✅ | — | — | ✅ |
| 3. Flutter 아키텍처 단순성 (PoC 적합) | — | ✅ | — | ✅ |
| 4. Idle 게임 적합성 (Timer/Provider/cap) | — | ✅ | — | ✅ |
| 5. GDD 정합 (자원/시설/미니게임) | — | ✅ | — | ✅ |
| 6. PoC 워크플로우 완결성 (4경로 + 트러블슈팅) | — | — | ✅ | ✅ |
| 7. Java/Spring 비유 정확성 | ✅ | ✅ | ✅ | ✅ |

**모든 기준 통과. ✅ Approve.**

지적 사항은 모두 경미한 보완 의견 수준이며, prototype-builder 가 첫 코드 작성 시 자연스럽게 만나거나 메모에 1줄 추가로 해결되는 항목들이다. 즉시 Rework 를 요구할 결함은 없다.

특히:
- **사용자 프로필 메모(Unity 포기 + Agent autonomy 1차 기준)를 매트릭스 가중치 30% 로 직접 반영**한 점
- **GDD 의 자원·시설·미니게임·오프라인 캡(72h) 이 코드 시그니처 / Timer cap clip 까지 1:1 반영**된 점
- **`flutter run -d chrome` 한 명령으로 사용자가 결과를 볼 수 있고**, 실기기·APK·에뮬레이터까지 4경로가 동일 구조로 완결된 점

을 핵심 강점으로 평가한다.

---

## Rework 지시

해당 없음 (✅ Approve).

> 다만 prototype-builder 가 작업 시작 전 아래 4가지를 인지하면 좋음:
> 1. 프로젝트 디렉토리 결정(`/Users/kwonjen/projects/idle-survival-game/app/` 권장) — 03 의 1-5절 경로 보정
> 2. 마을 회관(`BLDG_VILLAGE_HALL`)의 다종 자원 비용 — `Map<ResourceType, int>` 확장 또는 PoC 단순화 결정
> 3. APK release 빌드 시 keystore 미설정 → `--debug` 우선 시도
> 4. 윷놀이 AI 턴 콜백에 `mounted` 가드
