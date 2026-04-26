# 기술 스택 결정 (01-stack-decision)

> 작성일: 2026-04-26 (전면 재작성) | tech-architect | 스택 변경 기록 문서
>
> **이전 결정 (Unity 6 LTS) 폐기.** 사용자가 Unity Editor 의 씬·Inspector 기반 GUI 워크플로우 셋업에 부담을 느껴 코드 중심의 Flutter 로 전환. 본 문서는 새로운 결정 (Flutter) 의 의사결정 근거를 기록한다.

---

## 0. 변경 요약 (Why pivot)

| 항목 | 이전 (폐기) | 새 결정 |
|------|-----------|--------|
| 엔진/프레임워크 | Unity 6000.0 LTS | **Flutter 3.x stable (latest)** |
| 언어 | C# | **Dart 3.x** |
| UI 모델 | Unity Editor + GameObject/Component | **Flutter Widget tree (declarative)** |
| State 관리 | MonoBehaviour + ScriptableObject | **Provider + ChangeNotifier** |
| 저장 | PlayerPrefs / JSON file | **shared_preferences (key-value)** |
| IDE | JetBrains Rider / VSCode + C# Dev Kit | **VSCode + Flutter/Dart 확장** (또는 Android Studio) |

**전환 사유 (한 줄)**: Unity 의 GUI 셋업 (씬 배치, Inspector 드래그, prefab 워크플로우) 이 백엔드 출신 1인 개발자의 진입 비용을 과대화했다. 코드만으로 100% 작성 가능한 declarative UI 프레임워크로 전환해 "코드 → 화면" 직선 워크플로우를 확보한다.

---

## 1. 결정 요약

| 항목 | 결정 |
|------|------|
| **프레임워크** | Flutter 3.x (latest stable) |
| **언어** | Dart 3.x |
| **State 관리** | `provider` package (Spring Bean 컨테이너 ↔ Provider 비유) |
| **로컬 저장** | `shared_preferences` (Redis-like key-value, JSON 문자열 저장) |
| **렌더링/2D** | 기본은 Flutter Widget + `CustomPainter`. 본격 2D 가 필요해지면 추후 `flame` 추가 (PoC 단계 미도입) |
| **Android minSDK** | API 24 (Android 7.0) |
| **Android targetSDK / compileSDK** | API 34 (Android 14) |
| **IDE** | VSCode + Flutter/Dart 확장 (1순위) / Android Studio (대안) |
| **라이선스** | Flutter SDK = BSD-3-Clause / Dart = BSD-3-Clause / 100% 무료, 매출/설치당 fee 없음 |

---

## 2. 평가 매트릭스 (Unity vs Flutter vs Godot vs Kotlin Compose)

> 점수: 1 (매우 나쁨) ~ 5 (매우 좋음). 가중치는 **Unity 시도 실패의 핵심 원인** 인 "agent autonomy / 코드만으로 작성 가능한 비율" 을 최상위 가중치로 재조정.

| 평가 기준 | 가중치 | Unity 6 (C#) | **Flutter (Dart)** | Godot 4 (GDScript/C#) | Kotlin Compose Multiplatform |
|----------|:------:|:------------:|:------------------:|:--------------------:|:----------------------------:|
| **Agent autonomy (코드 only 100% 작성 가능 비율)** | 30% | 2 | **5** | 3 | 5 |
| 백엔드 개발자 학습 곡선 (Java/Spring 친화도) | 20% | 4 | **4** | 3 | **5** |
| Hot reload / 개발 iteration 속도 | 15% | 3 | **5** | 5 | 4 |
| Android 빌드 toolchain 성숙도 | 15% | **5** | 4 | 4 | 4 |
| 2D idle 게임 적합성 | 10% | **5** | 3 | **5** | 2 |
| 외주 인력 풀 (한국 인디 시장) | 5% | **5** | 3 | 2 | 3 |
| 라이선스·런타임 fee 리스크 | 5% | 3 | **5** | **5** | **5** |
| **가중 합계** | 100% | 3.50 | **4.30** | 3.65 | 4.20 |

### 점수 산정 근거

#### Flutter (선택)
- **Agent autonomy 5점** — Widget tree 가 100% 코드. 씬·prefab·Inspector 같은 GUI 셋업 단계 없음. Claude Code 같은 코드 에이전트가 단일 텍스트 파일에서 화면 전체를 생성·수정 가능. **Unity 시도 실패의 직접 해소책**.
- **학습 곡선 4점** — Dart 는 Java 와 친척 언어 (class·interface·null safety·async/await 거의 동형). Spring 의 DI 컨테이너 ↔ Provider, ChangeNotifier ↔ EventEmitter, Widget ↔ JSP/React Component 비유로 매핑 가능. 단 reactive UI 패턴은 새로 익혀야 함 (-1점).
- **Hot reload 5점** — `r` 키 1회 = 0.5초 내 화면 갱신. Unity Domain Reload 보다 체감 10배 빠름. PoC iterate 의 핵심 이점.
- **Android toolchain 4점** — `flutter build apk` / `flutter build appbundle` 공식 명령. Google Play 공식 지원. AAB·64bit·R8 모두 자동. 단 Unity 만큼 게임 특화 (IL2CPP, ARM 최적화) 는 아니라 -1점.
- **2D idle 적합성 3점** — Widget + CustomPainter 로 idle UI (자원 카운터, 시설 카드, 진행 바) 는 충분. 단 본격 2D 스프라이트 애니메이션은 `flame` 패키지 추가 필요. PoC 스코프 (placeholder 색상 블록 + 텍스트) 에는 무리 없음.
- **외주 인력 풀 3점** — 한국 인디 게임 외주는 Unity 가 표준. Flutter 게임 외주는 희소. 단 Phase 4 정식 외주 시점에 재평가.
- **라이선스 5점** — BSD-3, 매출 cap 없음, 런타임 fee 없음. Unity 의 2023 fee 논란 같은 정책 리스크 0.

#### Unity 6 (폐기)
- Agent autonomy 2점 — 씬·Inspector·드래그 셋업이 GUI 의존. 코드 에이전트가 .unity 파일을 직접 편집하기 어렵고, prefab 참조가 GUID 기반이라 텍스트 편집 위험.
- 학습 곡선 4점 — C# 자체는 친숙하나 Editor 메타개념 (씬, 컴포넌트, prefab, ScriptableObject) 학습 비용. **사용자가 실제로 막힌 지점**.
- Hot reload 3점 — Domain Reload 가 1-3초 소요, 빈번한 재컴파일.
- 2D 적합성 5점 — Asset Store, URP 2D, Tilemap 등 idle 게임에 최적.
- 종합: **2D 적합성·외주 풀에서는 1위지만, agent autonomy 가 결정적으로 떨어져 사용자 진입 차단됨**.

#### Godot 4
- Agent autonomy 3점 — .tscn 씬 파일이 텍스트 (parsable) 이지만 여전히 노드 트리 구조라 GUI 셋업 의존. Unity 보단 낫지만 Flutter 보단 못함.
- 학습 곡선 3점 — GDScript 는 Python-like, Java 출신에 약간 낯섦. C# 옵션 있으나 모바일 export 시 일부 제약.
- 2D 5점, 라이선스 5점 — Godot 의 강점.
- 종합: 2등급 후보. 만약 본격 2D 스프라이트·물리가 PoC 에 필요했다면 1순위였을 것.

#### Kotlin Compose Multiplatform
- Agent autonomy 5점, 학습 곡선 5점 — Java 출신 백엔드에게 가장 친숙 (Kotlin = "더 간결한 Java"). 코드 100% 작성.
- 2D 적합성 2점 — 게임 엔진 아님. idle UI 는 가능하나 미니게임 (윷놀이) 의 보드·말 애니메이션·턴 진행은 직접 Canvas 로 구현해야 함.
- Android toolchain 4점 — Android 네이티브 친화적이나 iOS·Web 은 아직 alpha/beta.
- **Hot reload 4점** — 좋지만 Flutter 만큼 즉각적이지 않음.
- 종합: Flutter 와 0.1점 차이. 게임이 아닌 일반 앱이었으면 동률 또는 우위. 미니게임 모듈을 위한 그림·애니메이션 표현력에서 Flutter (CustomPainter + 향후 Flame) 가 약간 우위.

---

## 3. Flutter 선택 핵심 근거

### 3-1. Agent autonomy = "코드만으로 100% 작성 가능"
- Widget tree 는 전부 Dart 코드. `Column`, `Row`, `Container`, `Text` 가 HTML·JSP 의 태그처럼 텍스트로 조립됨. 씬 파일·prefab·Inspector 가 없다.
- `lib/screens/village_screen.dart` 한 파일을 열어 코드만 수정 → hot reload → 즉시 결과 확인. Claude Code 같은 에이전트가 사용자 개입 없이 화면 변경 가능.
- **Unity 에서 막혔던 구체 지점** ("씬에 GameObject 를 어디에 두는가, Inspector 에서 어떤 컴포넌트를 추가하는가") 이 Flutter 에는 존재하지 않는다.

### 3-2. 백엔드 개발자 학습 곡선
- Dart 는 "Java + null safety + async/await" 라고 봐도 무방. class, interface, generics, abstract, extends, implements 모두 Java 와 동일 키워드.
- Spring 비유 매핑 (자세한 건 02-architecture.md):
  - `@Component`/`@Service` Bean ↔ `Provider<T>` 등록
  - `ApplicationEventPublisher` ↔ `ChangeNotifier.notifyListeners()`
  - `@Autowired` ↔ `context.read<T>()` / `context.watch<T>()`
  - JSP/Thymeleaf 템플릿 ↔ `build()` 메서드의 Widget tree
  - Redis key-value ↔ `shared_preferences`

### 3-3. Hot reload = 개발 iteration 속도
- 코드 저장 → `r` 키 1회 → **0.5~1초** 내 화면 갱신. State 보존된 채로.
- Unity (Domain Reload 1~3초, 씬 재로드 시 더 길어짐) 대비 개발 사이클 체감 5~10배.
- 윷놀이 미니게임 보드 좌표 조정·자원 생성률 튜닝 같은 PoC 단계 작업에서 이점이 가장 큼.

### 3-4. Android 빌드 toolchain
- `flutter build apk --release` / `flutter build appbundle --release` 공식 명령.
- Google Play 정책 (AAB 필수, 64bit, target API 34) 모두 자동 충족.
- minSdk 24 / targetSdk 34 / compileSdk 34 — `android/app/build.gradle` 한 곳에서 설정.
- Firebase, AdMob, Google Play Games SDK 모두 공식 plugin 존재 (Phase 5 LiveOps 시 추가).

### 3-5. 2D idle 게임 적합성 (PoC 스코프 한정)
- PoC 스코프 (GDD 8.1) 의 시각 요소: 자원 HUD, 시설 카드, 마을 레이아웃, 윷놀이 보드. 모두 Widget + 색상 블록 + 텍스트로 충분 (placeholder).
- 본격 SD 캐릭터 애니메이션이 필요해지는 시점 (Phase 3 아트 디렉션 후) 에 `flame` 패키지 추가. flame 은 Flutter widget 안에 SpriteAnimation·게임 루프를 얹는 형태라 점진 도입 가능.
- 따라서 **PoC 단계는 vanilla Flutter, 정식 빌드 단계에 flame 추가** 의 단계적 도입이 합리적.

### 3-6. 라이선스·비용
- Flutter SDK: BSD-3-Clause. 무료. 매출 cap 없음.
- Dart: BSD-3-Clause.
- 런타임 설치당 fee 없음 (Unity 2023 논란 같은 정책 리스크 0).
- 출시 시 추가 비용: Google Play Developer 등록비 일회성 \$25 (Flutter 와 무관, 모든 Android 출시 공통).

---

## 4. 선택 도구 스펙

### Flutter SDK 3.x (latest stable)
- 설치 (Mac):
  - 1순위: `brew install --cask flutter` (Homebrew, 자동 PATH 등록)
  - 2순위: 공식 zip / git clone (수동 PATH 설정. 03-poc-workflow.md 에 step-by-step)
- 검증: `flutter --version`, `flutter doctor`
- 채널: `stable` 고정 (PoC 단계에 beta·dev 채널 비추천)

### Dart 3.x
- Flutter SDK 에 번들. 별도 설치 불필요.
- null safety 활성화 (Dart 3 기본).

### State 관리: `provider` package
- `pubspec.yaml` 에 추가: `provider: ^6.1.0` (latest stable 기준)
- 선택 이유: 공식 권장, 학습 비용 최소, Spring DI 와 1:1 매핑 가능. Riverpod·BLoC 등 대안은 PoC 단계에 over-engineering.

### 로컬 저장: `shared_preferences`
- `pubspec.yaml`: `shared_preferences: ^2.2.0`
- key-value 저장. JSON 문자열로 직렬화한 게임 세이브를 단일 키 (`game_save`) 에 저장.
- 서버 동기화는 Phase 5 LiveOps 단계에서 도입 (현재 PoC 스코프 외).

### IDE: VSCode + Flutter/Dart 확장 (권장)
- Dart-Code.flutter (공식 확장) — Flutter 명령 팔레트, 디버거, hot reload 단축키 (`Cmd+S` 저장 시 자동).
- Dart-Code.dart-code — Dart 언어 서버, lint, 포매팅.
- 무료, 1인 개발자 부담 없음.
- 대안: Android Studio (IntelliJ 기반, 더 무겁지만 Android 빌드·에뮬레이터 통합 우수).

---

## 5. Android 빌드 타겟

| 항목 | 값 | 비고 |
|------|----|----|
| Minimum SDK (`minSdkVersion`) | API 24 (Android 7.0 Nougat) | 전 세계 기기 ~96% 커버 |
| Target SDK (`targetSdkVersion`) | API 34 (Android 14) | Google Play 2024년 요구사항 충족 |
| Compile SDK (`compileSdkVersion`) | API 34 | targetSdk 와 동일 권장 |
| ABI | arm64-v8a + armeabi-v7a | 64bit 필수, 32bit 는 구형 호환 |
| Build Format | AAB (.aab) | Play Console 출시 필수 포맷 |
| Dev/Test Format | APK (.apk) | sideload / 실기기 테스트용 |
| 설정 위치 | `android/app/build.gradle` | minSdkVersion·targetSdkVersion 직접 편집 |

---

## 6. 라이선스·런타임 Fee 현황

| 항목 | Flutter | Dart |
|------|---------|------|
| 라이선스 | BSD-3-Clause | BSD-3-Clause |
| 비용 | 무료 | 무료 |
| 매출 제한 | 없음 | 없음 |
| 런타임/설치당 fee | 없음 | 없음 |
| 스플래시 화면 강제 | 없음 (커스텀 가능) | n/a |

**결론**: Flutter 는 Unity 의 2023 정책 논란 같은 리스크가 구조적으로 없다. Google 이 BSD 로 오픈소스 공개 + GitHub 에 코드 호스팅. 정책 단독 변경으로 강제 fee 부과 불가능.

---

## 7. PoC 단계 부족함을 인지한 trade-off

본 결정의 약점을 명시:

| 약점 | 완화 방안 |
|------|---------|
| 본격 2D 스프라이트 애니메이션 (캐릭터 walk·idle 사이클) 약함 | PoC 단계는 placeholder 색상 블록. Phase 3 아트 디렉션 후 `flame` 추가 도입 |
| 한국 인디 외주 인력 풀이 Unity 대비 적음 | Phase 4 정식 외주 시점 재평가. 그때까지 1인 개발 |
| 게임 엔진 native 한 물리/충돌 부재 | idle 게임은 물리 미사용. 윷놀이는 단순 확률 (Random) + 좌표 갱신으로 충분 |
| Asset Store 같은 즉시 활용 가능한 idle 게임 에셋 생태계 없음 | placeholder UI 로 PoC. 정식 아트는 외주·AI 생성으로 별도 조달 |
| 모바일 GPU 최적화는 Unity IL2CPP 보다 미세 우위 X | PoC 스코프 (단순 idle UI) 에서 GPU 부하 거의 없음. 60FPS 유지에 문제 없을 것으로 예상. 실측은 PoC 후 검증 |

---

## 메모

### 검증 거리 (PoC 진입 전)
- `flutter doctor` 실행 결과에서 Android toolchain (Android Studio + cmdline-tools + 라이선스 동의) 모두 ✓ 인지 사용자 환경에서 1회 확인 필요
- shared_preferences 의 Android 저장 위치 (`/data/data/<package>/shared_prefs/`) 와 앱 재설치 시 데이터 소실 정책 확인. 필요 시 추후 path_provider + 파일 저장으로 보강
- minSdk 24 가 실제로 사용자 폰 (와 향후 베타 테스터 풀) 을 커버하는지 1회 확인

### 추후 결정 보류 항목
- **`flame` 패키지 도입 시점**: PoC 1차 검증 완료 후, 캐릭터 애니메이션·미니게임 그래픽 풍부함이 필요해지는 시점. 결정 트리거 = "사용자 테스트에서 시각적 빈약함이 retention 에 영향" 데이터.
- **상태 관리 진화**: Provider 가 PoC 의 단순 게임 상태에는 충분하나, 시즌·이벤트·복잡한 동기화가 들어오는 시점에 Riverpod 으로 migrate 검토. PoC 단계는 Provider 고정.
- **iOS 지원**: Flutter 는 iOS 자동 지원하나 빌드에 macOS + Xcode + Apple Developer 등록 (\$99/년) 필요. Phase 5 LiveOps 단계에서 결정. 현재는 Android 전용.
- **서버 동기화**: 현재 단일 단말 로컬 저장. 단말 교체·계정 복원은 Phase 5 LiveOps 에서 Firebase or 자체 Spring Boot 서버 (사용자 백엔드 경험 활용) 결정.

### Unity 시도 실패의 회고 (간략)
- 사용자가 Unity Hub·프로젝트 생성·씬 워크플로우 학습 단계에서 "코드 외 GUI 작업이 너무 많다" 는 부담 호소. 이는 1인 + 첫 모바일 + Claude Code 협업 모델의 구조적 미스매치.
- 교훈: **에이전트 협업 환경에서는 "코드만으로 100% 빌드 가능" 이 사실상 hard requirement**. 매트릭스 가중치에 30% 부여한 이유.
