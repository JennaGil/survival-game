# prototype-builder Review 1 — 2026-04-26 (Flutter PoC)

## 검토 결과: ✅ Approve

> Flutter 3.22 + Dart 3.4 기반 PoC 가 `flutter pub get && flutter run -d chrome` 한 흐름으로 실행 가능한 상태로 완결됐다. 12개 .dart 파일의 의존 방향(screens/widgets → core → data)이 02-architecture 와 1:1, GDD 8.1 의 8개 검증 항목 중 PoC 가 측정 가능한 5개 (자원 자동 누적·시설 업그레이드·윷놀이·오프라인 정산·로컬 저장) 모두 코드에 반영됨. tech-architect Review 2 가 인계한 4개 carry-over 도 모두 적절히 처리됐다.
>
> 발견된 결함은 모두 "PoC 단계 무시 가능 / 정식 빌드 시 보강" 수준으로, 사용자가 곧바로 `flutter run` 하기에 막힐 요소는 없음.

---

## tech-architect Review 2 인계 4개 지적 처리 상태

### 1. 디렉토리 경로 일관성: ✅
- runbook 2단계 (line 89) 가 절대경로 `cd /Users/kwonjen/projects/idle-survival-game/pocs/solbaram-flutter` 로 통일됨
- README (line 13) 도 상대경로 `cd pocs/solbaram-flutter` 로 동일 디렉토리 가리킴
- 03-poc-workflow.md 의 메모와 충돌하던 `~/projects` / `app/` 모호함이 사라지고 `pocs/<name>/` 으로 정착 — `prototype-builder.md` 의 출력 경로 지침 (`pocs/godae-village-poc/`) 과도 정합

### 2. upgradeCost 구조 vs 마을 회관: ✅
- PoC 스코프를 시설 2종 (도토리밭·신나무숲) 으로 축소 (`building_data.dart` lines 84-103). 마을 회관은 의도적으로 제외 → 단일 `ResourceType upgradeCost` 필드로 충분
- README "정식 빌드 시 재검토 항목" 1번 (line 71) 에 "정식은 7종 + 마을 회관 상한 적용" 명시 — 차후 작업 시 빠뜨릴 위험 없음
- runbook 메모 line 391 에도 동일 항목 재기록 — 더블 커버리지

### 3. APK debug 우선 안내: ✅
- runbook 8단계 line 279-285 가 **Debug APK 를 먼저 배치** ("Debug APK" 섹션이 "Release APK" 보다 위)
- Debug 설명에 "서명 키 불필요" 명시 → 사용자가 `keystore not configured` 에러를 만나기 전에 debug 경로로 자연스럽게 유도
- Release 섹션도 "임시 debug 키로 서명 (Play Store 업로드 X, sideload OK)" 로 한계 설명 → 추후 Phase 5 keystore 셋업 시점 암시

### 4. mount 가드: ✅
- `yutnori_screen.dart` line 110: `_grantCompletionReward()` 의 `await showDialog` 후 `if (!mounted) return;` 가드 적용 → `Navigator.of(context).pop()` 안전
- `boot_screen.dart` lines 56, 63: `await SaveManager.load()` / `await _showOfflineRewardsDialog(...)` 양쪽 await 후 `if (!mounted) return;` 가드 — 02-architecture 5-3 절보다 한 단계 더 꼼꼼함
- `village_screen.dart` line 123, 155, 157: 모든 async navigation 전후로 mount 가드 + dispose 시 last save 시도까지 — lifecycle 안정성 충분
- 추가 발견: PoC 가 윷놀이를 **AI 턴 없는 단일 플레이어** 트랙 1바퀴로 단순화함으로써 `Future.delayed` 자체를 제거 → 잠재적 race condition 의 근원 자체가 사라짐. 02-architecture 7절의 AI 턴 코드는 재검토 항목으로 README 와 runbook 메모에 기록됨

---

## 파일별 상세

### Dart 코드 (lib/) 12개

**잘된 점**
- **의존 방향 단방향 준수** — `screens` / `widgets` → `core` → `data`. `core/` 의 어느 파일도 screens/widgets 를 import 하지 않음. 02-architecture 2절 원칙 정확히 반영
- **`ResourceManager.start()` 의 tick 로직** (lines 77-89) — `rate <= 0` continue / `current >= cap` continue 로 불필요한 변경 없으면 `notifyListeners` 호출 X → widget 재빌드 빈도 자연 최적화. `Selector` 도입 전이라도 PoC 단계 충분
- **`applyOfflineGain` 의 cap clip + 반환값** (lines 138-160) — 자원별 실제 누적된 양만 반환해 다이얼로그가 "0개" 자원을 표시하지 않도록 함 (`_showOfflineRewardsDialog` line 84-89 의 `where((e) => e.value > 0)` 와 자연스럽게 정합)
- **`BuildingManager` 의 dependency injection** (line 20) — constructor 에서 `ResourceManager` 주입 + `ChangeNotifierProxyProvider` 로 wiring. Spring `@Service` constructor injection 패턴 그대로
- **`SaveManager` 의 `try/catch` + null 반환 정책** — 잘못된 JSON 이면 신규 게임으로 처리. 사용자가 디버그 중 shared_preferences 데이터를 깨뜨려도 앱 크래시 없음
- **`TimeUtils.elapsedSince` 의 시계 역행 방어** (line 10) — `beforeEpochMillis > now` 면 0 반환. NTP 보정·시간대 변경 등 edge case 견고성
- **`BootScreen` 의 `addPostFrameCallback`** (line 33) — `initState` 에서 `context.read` 사용을 위한 정석 패턴. Flutter 처음 사용자의 "build 끝나기 전 context 접근" 함정 회피
- **`VillageScreen` 의 3중 저장 안전망** — lifecycle paused (line 49-56) + 30s auto-save (line 36) + dispose (line 44). Web 환경에서 lifecycle paused 가 미발화하는 경우까지 커버
- **`YutnoriScreen` 의 `_isFinishing` 플래그** (line 50) — 완주 다이얼로그 표시 중 추가 탭 무시. UX race condition 방어
- **`BuildingData.upgradeCostFor / productionFor`** (lines 43-56) — null safety + bounds check. 레벨 음수·overflow 모두 안전하게 fall back
- **`ResourceTypeDisplay` extension** — `displayName` / `placeholderColor` / `iconText` / `key` 4종 메타데이터를 한 곳에 응집 → 정식 빌드 시 i18n 도입 위치도 명확
- **`Consumer` / `Consumer2` 패턴 일관성** — `resource_hud.dart` 는 `Consumer<ResourceManager>`, `building_card.dart` 는 `Consumer2<BuildingManager, ResourceManager>` 로 정확히 의존하는 매니저만 watch

**지적 사항** (PoC 단계 무시 가능 / 정식 빌드 시 보강)
- `building_card.dart` line 41, 55, `resource_hud.dart` line 28: `Color.withOpacity(...)` 는 Flutter 3.27+ 에서 deprecated → `Color.withValues(alpha: ...)` 권장. **현재 pubspec 의 Flutter 3.22 에선 동작하나, brew 로 최신 stable 설치 시 `withOpacity` deprecation warning 발생 가능**. PoC 첫 실행 시 warning 만 보이고 동작은 OK — 정식 빌드 전 일괄 마이그레이션 권장
- `building_manager.dart` line 25-30 `_initializeStartingLevels()` 가 카탈로그 모든 시설을 레벨 1로 초기화 — 신규 게임에서 자원이 즉시 누적됨. PoC 검증에는 적합하지만 정식 게임에서는 "건설" 단계가 별도 필요 → README "정식 빌드 시 재검토 항목" 에 추가 권장 (현재 미명시)
- `yutnori_screen.dart` line 25-33 의 가중치 (`도25 / 개35 / 걸20 / 윷12 / 모8`) 는 README line 73 + runbook line 394 에 "정식은 윷 4개 독립 던지기 (등 개수 = 결과) 로 통계적 정확도" 로 한계 명시됨 — OK. 다만 4개 독립 50/50 던지기의 이론값 (도25/개37.5/걸25/윷6.25/모6.25) 과 PoC 가중치가 이미 비슷해 plausible (의도된 단순화)
- `resource_manager.dart` line 123 `setRate` 의 `1 << 30` upper clamp 는 magic number — `static const int kMaxRate` 로 빼면 더 좋음. 단 사용자가 만지지 않을 내부 sanity check 라 PoC 단계 OK
- `game_save_data.dart` 의 `lastSaveTimestamp` 필드명이 `02-architecture.md` 4-3 의 `lastSavedAt: DateTime` 와 다른 타입 (epoch millis int). `int` 가 직렬화에 더 안전한 선택이고 architecture 문서가 spec 수준이라 코드 구현이 우선 — 차후 architecture 문서 v2 에서 정합 맞추면 됨

### 프로젝트 메타 (pubspec / README / .gitignore / analysis_options)

**잘된 점**
- `pubspec.yaml` 의 SDK constraint (`sdk: ^3.4.0`, `flutter: ^3.22.0`) 가 Flutter 3.22 stable 의 Dart 3.4 와 정합. 02-architecture 9절의 `sdk: '>=3.0.0 <4.0.0'` 보다 더 구체적이지만 호환 범위 내
- `provider: ^6.1.2`, `shared_preferences: ^2.2.3` 두 의존성만 — PoC 스코프 외 패키지 (flame, firebase) 없음. 검토 기준 8 (단순성) 충족
- `analysis_options.yaml` 이 `prefer_const_constructors`, `prefer_const_literals_to_create_immutables`, `prefer_final_locals` 를 명시 → 모든 widget 에서 `const` 일관 사용. `avoid_print: false` 는 `save_manager.dart` 의 디버그 로그용 명시적 허용 → 의도 분명
- `.gitignore` 가 Dart/Flutter (`.dart_tool/`, `pubspec.lock`, `build/`) + iOS + Android + IDE + macOS (`.DS_Store`) 까지 커버 — 로컬 빌드 산출물이 commit 되지 않음
- `README.md` 의 "동작 확인 체크리스트" (lines 52-62) 9개 항목이 GDD 8.1 검증 항목 + PoC 코드 동작을 1:1 매칭. 사용자가 무엇을 확인해야 할지 즉시 알 수 있음
- README 의 "PoC 한계" 섹션 (line 64-67) + "정식 빌드 시 재검토 항목" (line 69-75) 5개 — 검토 기준 10 (PoC 한계 명시) 충족

**지적 사항**
- `pubspec.lock` 이 .gitignore 에 포함됨 (line 11) — Flutter 공식 권장은 **app 프로젝트는 lock 을 commit, package 프로젝트만 ignore**. 본 PoC 는 app 이므로 정식 빌드 진입 시 .gitignore 에서 제거 권장. 단 PoC 단계 reproducibility 는 `pubspec.yaml` caret constraint 로 충분해서 즉시 문제 X
- README 가 `lib/` 트리 도식에 "test/ (PoC v1 미구현)" 로 마킹 (line 49) — 정합. 다만 02-architecture 메모 "PoC 1차 통과 후 매니저 3종 단위 테스트 도입" 일정도 README 에 명시되면 더 친절. (현재 architecture 문서에만 있음)
- `pubspec.yaml` 에 `assets:` 섹션 부재 — placeholder 색상 블록 only 라 OK. 정식 빌드 시 NotoSansKR 폰트 추가 시점 = runbook 메모 line 396 에 이미 명시됨

### docs/tech/poc-runbook.md

**잘된 점**
- 0~7 단계 + 트러블슈팅 + 일상 흐름 + 다음 작업 + 메모 — 모든 섹션 채워짐. 검토 기준 9 (runbook 완결성) 충족
- 0절 키워드 표 + 백엔드 비유 ("Flutter SDK = JDK + Spring Boot CLI / Dart = Java / `flutter run` = `mvn spring-boot:run`") — 백엔드 출신 사용자가 즉시 멘탈 모델 형성
- 1-3절 `flutter doctor` **예상 출력 예시**가 명시되어 사용자가 자신의 환경 차이를 즉시 진단 가능
- 3절 의 "platform 폴더 누락 시 `flutter create . --project-name solbaram_flutter --org com.kwonjen --platforms=android,web`" 안내 (line 124-134) — 본 PoC 가 lib/ + pubspec.yaml 만 포함하는 실제 상태에 정확히 대응. **사용자가 막힐 가능성 1순위 시나리오 사전 차단**
- 4절 `flutter run -d chrome` 트러블슈팅 표 4행 — 실제 발생 가능 에러를 위주로 컴팩트하게 정리. 한국어 □ 표시 항목까지 PoC 단계 무시 가능 명시
- 5절 동작 확인 체크리스트가 README 와 동일 항목을 일부 중복 제공 — 사용자가 두 문서 어디서 시작해도 같은 검증 흐름 보장
- 8절 APK 빌드: Debug 우선 + Release 보조 + sideload 옵션 A(adb) / B(파일 공유) 모두 명시. INSTALL_FAILED_USER_RESTRICTED 같은 한국 Galaxy 환경 특화 에러 → fix 매핑
- 11절 "다음 작업" 4개 — PoC 검증 → GDD v0→v1 → Phase 3 아트 → 미니게임 추가 까지 다음 phase 로의 전환 trigger 명시
- 메모 "본 빌드 시 재검토 항목" 9개 — README 의 5개와 부분 중복하되 더 포괄적 (Firebase Analytics, flame 도입, Keystore 등 포함)

**지적 사항**
- 9절 "자주 발생하는 문제 종합" 의 Hot reload 항목 (line 337-340) 이 짧음 — 첫 실행자가 hot reload 가 발화하지 않을 때 흔한 원인 (저장 안 함 / 파일 변경이 import-level / state 변수 추가 시 R 필요) 1줄씩 더 추가하면 더 친절. 단 PoC 첫 실행에 막히는 수준은 아님
- 7절 Android 실기기 USB 디버깅에서 "(Galaxy) 'USB 디버깅(보안 설정)' 도 ON" — Galaxy 외 기기 (Pixel/LG/Xiaomi 등) 에 대한 1줄 언급이 없음. 사용자 폰이 Galaxy 라는 가정이라 OK 일 수 있으나, 메모에 "사용자 폰 모델: Galaxy 가정" 명시 권장
- 8절 Release APK 트러블슈팅의 `lintVitalRelease` 항목 (line 310) — `android/app/build.gradle` 직접 수정을 안내하지만 PoC 는 `flutter create` 가 자동 생성한 build.gradle 을 그대로 사용. 사용자가 처음 만나는 시점에서야 보강이 필요 — 현 명시 수준 OK
- 10절 일상 iteration 의 "주말 / 마일스톤" 단락에서 "GitHub Issues / docs/tech/_reviews/" 둘 중 어디에 기록할지 모호. 솔로 개발이라 GitHub Issues 보단 _reviews/ 가 우선이라는 한 줄이 있으면 더 명확

---

## Cross-cut 일관성 점검

| 항목 | 02-arch | code | runbook | README | 정합 |
|------|---------|------|---------|--------|------|
| Flutter 3.x stable / Dart 3.x | ✅ | ✅ (`sdk: ^3.4.0`) | ✅ (`flutter --version 3.24.x`) | ✅ | OK |
| `provider: ^6.1.x` / `shared_preferences: ^2.2.x` | ✅ | ✅ (6.1.2 / 2.2.3) | ✅ (`flutter pub get`) | ✅ | OK |
| 디렉토리 구조 (core/data/screens/widgets/utils) | ✅ | ✅ (정확히 일치) | ✅ (3절 트리) | ✅ (구조 도식) | OK |
| ResourceManager.start() Timer.periodic 1s | ✅ | ✅ (line 67-69) | — | — | OK |
| 오프라인 정산 72h cap | ✅ | ✅ (`kOfflineCapSeconds = 72 * 3600`) | — | — | OK |
| BuildingData.upgradeCost 단일 ResourceType | ✅ (지적 후 PoC 단순화 결정) | ✅ (PoC 2종만, 마을회관 제외) | — | ✅ (재검토 항목 1) | OK |
| Yutnori 미니게임 1종 PoC | ✅ | ✅ (track 20칸, food +100) | ✅ (5-4 체크리스트) | ✅ (검증 대상 2) | OK |
| Mount guard async 콜백 | (지적) | ✅ (boot/village/yutnori 모두) | — | — | OK |
| Spring 비유 일관성 | ✅ | (코드 주석에 `@Service`, `@Repository`) | ✅ (0절 백엔드 비유) | — | OK |

세 layer (architecture spec ↔ 실제 코드 ↔ 사용자 runbook) 간 모순 없음.

---

## 종합 평가

| 검토 기준 | 통과 |
|----------|------|
| 1. 디렉토리 경로 일관성 (carry-over 1) | ✅ |
| 2. upgradeCost 구조 vs 마을회관 (carry-over 2) | ✅ |
| 3. APK debug 우선 안내 (carry-over 3) | ✅ |
| 4. mount 가드 (carry-over 4) | ✅ |
| 5. 사용자 실행 가능성 (`flutter pub get && flutter run -d chrome`) | ✅ |
| 6. PoC 스코프 정합 (GDD 8.1 검증 항목 5종) | ✅ |
| 7. 아키텍처 정합 (디렉토리/매니저/Provider/라우팅) | ✅ |
| 8. Dart null safety + 단순성 + const | ✅ |
| 9. runbook 완결성 (0~7 + 트러블슈팅) | ✅ |
| 10. PoC 한계 명시 (README + runbook 메모) | ✅ |

**모든 기준 통과. ✅ Approve.**

특히:
- **carry-over 4개 모두 정확히 처리** — 디렉토리 경로 통일 / 시설 2종으로 PoC 단순화 / Debug APK 우선 / mount 가드 + Future.delayed 자체 제거
- **`flutter create . --platforms=android,web` 안내가 runbook 3절에 포함** — 사용자가 lib/ + pubspec 만 있는 본 PoC 를 처음 빌드할 때 가장 흔한 막힘을 사전 차단
- **3중 저장 안전망 (lifecycle / 30s auto-save / dispose)** + **시계 역행 방어 (`TimeUtils.elapsedSince`)** + **`_isFinishing` flag** 등 PoC 단계 견고성이 spec 보다 한 단계 위
- **GDD 8.1 의 8개 검증 항목 중 5개 (자원 자동 누적 / 시설 업그레이드 / 윷놀이 / 오프라인 정산 / 로컬 저장) 가 코드 실행으로 즉시 측정 가능** — 나머지 3개 (튜토리얼 완료율 / 세션 길이 / IP 친숙도) 는 사용자 테스트 수반 항목이라 PoC 코드 영역 외

를 핵심 강점으로 평가한다.

---

## Rework 지시

해당 없음 (✅ Approve).

> 다만 사용자가 `flutter run` 직후 만날 가능성 1순위 시나리오는 다음 둘:
> 1. **platform 폴더 부재** → runbook 3절의 `flutter create . --platforms=android,web` 안내가 이미 커버
> 2. **`Color.withOpacity` deprecation warning** → Flutter 최신 stable 사용 시 console 에 warning 출력. 동작은 OK. 다음 PoC iterate 사이클에서 `withValues(alpha:)` 로 일괄 마이그레이션 권장
>
> 둘 다 사용자 첫 실행 자체가 막히지는 않음. 즉시 Rework 사유 아님.

### prototype-builder 가 다음 iterate 시 인지할 항목 (메모)
- `_initializeStartingLevels()` 가 신규 유저에게 시설 레벨 1을 즉시 부여 → 정식 빌드 시 "건설" 단계 분리 필요. README "재검토 항목" 에 추가 권장
- `pubspec.lock` 을 .gitignore 에서 제거 (정식 빌드 진입 시점)
- `Color.withOpacity` → `Color.withValues(alpha:)` 일괄 마이그레이션
- `lastSaveTimestamp` (int millis) vs 02-architecture 문서의 `lastSavedAt` (DateTime) 표기 불일치 → architecture 문서 v2 에서 정합 (코드는 그대로 유지)
- 매니저 3종 단위 테스트 (`test/`) 도입 — PoC 1차 사용자 테스트 후
