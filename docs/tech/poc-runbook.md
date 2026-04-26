# PoC Runbook — 솔바람골 (Flutter PoC v2)

> 작성일 2026-04-26 v2 / 대상: Flutter 를 처음 사용하는 백엔드 개발자
>
> **v1 (자원·시설·윷놀이) runbook 폐기.** 현재 PoC v2 = 떡 만들기 + 떡쇠 캐릭터.
> Flutter 3.x + Dart 3.x. 한 명령어 (`flutter run -d chrome`) 로 브라우저에서 즉시 확인 가능.
>
> 이 문서대로 따라하면 약 30분 안에 PoC 게임이 화면에서 돌아갑니다.
> AI sprite 생성·폰트 다운로드는 옵션 — sprite 없어도 SVG fallback 으로 정상 동작.

---

## 0. 먼저 알아야 할 것

| 키워드 | 의미 |
|--------|------|
| **Flutter SDK** | Dart 컴파일러 + Flutter 프레임워크 + 빌드 toolchain. 한 번만 설치. |
| **Dart** | 언어. Flutter SDK 에 번들 (별도 설치 X). |
| **`flutter run -d chrome`** | 가장 빠른 iteration 명령. 브라우저에서 PoC 확인. |
| **Hot reload (`r` 키)** | 코드 저장 후 0.5초 만에 화면 갱신. State 보존. |
| **`flutter doctor`** | 환경 검증. ✓ ✗ ! 표시로 빠진 게 무엇인지 알려줌. |

> **백엔드 비유**: Flutter SDK = JDK + Spring Boot CLI / Dart = Java / `flutter run` = `mvn spring-boot:run`.

---

## 1. 0단계 — Flutter SDK 설치 (한 번만)

### 1-1. Mac 에 설치 (Homebrew 권장)

```bash
brew install --cask flutter
```

- PATH 자동 등록. 새 터미널 열어서 검증.
- 업그레이드: `brew upgrade flutter`.

### 대안: 공식 git clone (Homebrew 미사용 시)

```bash
mkdir -p ~/development
cd ~/development
git clone https://github.com/flutter/flutter.git -b stable
echo 'export PATH="$HOME/development/flutter/bin:$PATH"' >> ~/.zshrc
source ~/.zshrc
```

### 1-2. 설치 검증

```bash
flutter --version
```

**예상 출력**:
```
Flutter 3.24.x • channel stable • https://github.com/flutter/flutter.git
Tools • Dart 3.5.x
```

### 1-3. 환경 진단 — `flutter doctor`

```bash
flutter doctor
```

**예상 첫 출력**:
```
[✓] Flutter (Channel stable, 3.24.x, on macOS ...)
[!] Android toolchain - develop for Android devices
    ✗ Unable to locate Android SDK.
[!] Xcode - develop for iOS and macOS
[!] Android Studio (not installed)
[✓] VS Code
[✓] Connected device (1 available)        ← Chrome
[✓] Network resources
```

**해석**:
- `[✓] Connected device` 에 Chrome 만 있어도 1단계 (Chrome 실행) 가능.
- Android 빌드를 하려면 6단계 (Android Studio + SDK) 만 추가하면 됨.
- `[✗] Xcode` — iOS 용. **현재 Android 전용이므로 무시**.

---

## 2. 1단계 — 프로젝트 폴더 진입

```bash
cd /Users/kwonjen/projects/idle-survival-game/pocs/solbaram-flutter
```

이 폴더 안에 `pubspec.yaml` 과 `lib/` 트리가 있어야 합니다.

```
pocs/solbaram-flutter/
├── pubspec.yaml
├── analysis_options.yaml
├── README.md
├── .gitignore
├── lib/
│   ├── main.dart
│   ├── app.dart
│   ├── theme/        (app_theme — UX 토큰)
│   ├── core/         (score_manager·affection_manager·save_manager)
│   ├── data/         (score_data·minigame_meta)
│   ├── screens/      (boot·village_menu·tteok_minigame)
│   ├── widgets/      (dokkaebi_character·tteok_progress_bar·beat_indicator)
│   └── utils/        (time_utils)
└── assets/
    ├── sprites/dokkaebi/   (4 PNG 자리 — 비어 있어도 SVG fallback)
    ├── sfx/                (7 SFX 자리 — PoC v2 미사용)
    └── fonts/              (Pretendard otf 자리)
```

---

## 3. 2단계 — 의존성 설치

```bash
flutter pub get
```

- `pubspec.yaml` 에 선언된 의존성 (`provider`, `shared_preferences`) 을 fetch.
- `mvn install` / `gradle build` 와 동일 역할.
- 첫 실행 ~10~30초.

> Flutter 가 처음이면 이 단계에서 `android/`, `ios/`, `web/` 같은 플랫폼 폴더가 자동 생성될 수 있습니다. 정상.

### 만약 platform 폴더 (android/, web/, ios/) 가 없어 에러가 나면

본 PoC 는 `lib/` 와 `pubspec.yaml` 만 포함합니다. 플랫폼 폴더가 누락되어 빌드가 실패하면 다음 명령으로 1회 생성:

```bash
flutter create . --project-name solbaram_flutter --org com.kwonjen --platforms=android,web
```

- 기존 `lib/`, `pubspec.yaml`, `assets/` 은 보존됨.
- 이후 다시 `flutter pub get`.

---

## 4. 3단계 — Chrome 에서 실행 (가장 자주 쓸 명령)

```bash
flutter run -d chrome
```

- 첫 빌드 ~10~30초 → Chrome 자동 실행 → PoC 화면 표시.
- **sprite 가 없어도 정상 실행됩니다** — SVG-style 도형 fallback 으로 떡쇠 표시.
- 실행 중 터미널 단축키:
  - `r` = hot reload (state 보존, UI 만 갱신, 0.5초)
  - `R` = hot restart (state 초기화, asset 변화 반영, 1~2초)
  - `q` = 종료
  - `h` = 단축키 도움말

### 트러블슈팅

| 증상 | 원인·해결 |
|------|---------|
| `Chrome not found` | `flutter config --enable-web` 1회 실행 후 재시도. |
| `pub get` 실패 (`Could not find package`) | 인터넷 확인. `flutter clean && flutter pub get` 재시도. |
| `flutter doctor` 빨간 X 만 가득 | 1-3 절 참조해서 항목별 해결. Chrome 만 있으면 본 단계 진행 가능. |
| 한국어가 □ 로 표시 | Pretendard 미설치 시. 5단계 참조. |

---

## 5. 4단계 (옵션) — 떡쇠 sprite 4장 생성

> **스킵 가능** — sprite 없으면 SVG fallback 으로 표시. PoC 1차 사용자 테스트는 SVG 만으로도 V-04 측정 가능.

### 5-1. AI 이미지 prompt 로 생성 (1순위)

`docs/design/03-character-ux/ai-image-prompts.md` §1 의 4개 prompt 를 그대로 복붙해서 사용.

**도구별 추천**:
- **Midjourney** (유료, 가장 일관성 ↑): prompt 뒤에 `--ar 1:1 --niji 6 --stylize 250 --seed 42` 추가
- **Stable Diffusion WebUI** (로컬 무료): `Anything V5` / `MeinaMix` 모델 + 같은 seed
- **DALL-E 3** (ChatGPT 유료): Negative prompt 미지원이므로 Positive 끝에 "Avoid: dark, scary, evil, fangs..." 추가
- **Flux** (Replicate 등): 일반 prompt 호환

**절차**:
1. prompt §1.1 (`EXPR_IDLE`) 입력 → 4~6장 생성 → 가장 일관된 1장 선택 → seed 값 기록
2. prompt §1.2 (`EXPR_FOCUS`) 입력 + 같은 seed → 같은 캐릭터 다른 표정 1장
3. §1.3 (`EXPR_WIN`) / §1.4 (`EXPR_LOSE`) 동일 워크플로
4. 4장 모두 같은 캐릭터인지 눈으로 확인 — 색·뿔·비율 일관 (어긋나면 재생성)
5. 배경 제거 (https://remove.bg / https://photoroom.com) → transparent PNG
6. `assets/sprites/dokkaebi/idle.png` / `focus.png` / `win.png` / `lose.png` 로 저장
7. `flutter run -d chrome` 실행 중이면 hot restart `R` (hot reload `r` 만으로는 asset 변화 미반영)

### 5-2. itch.io / OpenGameArt fallback

`docs/design/03-character-ux/free-asset-recommendations.md` §1.1 검색어 참조. 도깨비 직접 매칭은 드물어 chibi base + 색 변환 + SVG 뿔 overlay 워크플로 권장.

### 5-3. SVG fallback (그림 0% — 자동)

폴더가 비어 있으면 `lib/widgets/dokkaebi_character.dart` 의 `_DokkaebiPainter` 가 도형으로 떡쇠를 그립니다. PoC 1차는 이 fallback 으로 충분.

---

## 6. 5단계 (옵션) — Pretendard 폰트 다운로드

> **스킵 가능** — 폰트 없으면 시스템 fallback. 한국어 표시는 정상이나 게임 톤이 약해짐.

### 절차

1. https://github.com/orioncactus/pretendard/releases 에서 최신 release zip 다운로드
2. 압축 해제 → `Pretendard-Regular.otf` / `Pretendard-Bold.otf` 두 파일을 `assets/fonts/` 에 복사
3. `pubspec.yaml` 의 `fonts:` 블록 주석 해제:

   ```yaml
   fonts:
     - family: Pretendard
       fonts:
         - asset: assets/fonts/Pretendard-Regular.otf
           weight: 400
         - asset: assets/fonts/Pretendard-Bold.otf
           weight: 700
   ```

4. `flutter pub get` → hot restart `R`

### 라이선스

SIL Open Font License 1.1 — 상업 이용·재배포 자유 ✅

---

## 7. 6단계 — 동작 확인 체크리스트

브라우저에서 PoC 가 떴을 때 다음 항목을 확인하세요.

### 7-1. 부팅 화면
- [ ] '솔바람골' + '도깨비 미니게임 컬렉션' 타이틀 + 로딩 인디케이터 잠시 표시.
- [ ] 1초 이내 자동으로 마을 메뉴 화면으로 fade transition.

### 7-2. 마을 메뉴 (V-02 메타 이해도)
- [ ] 떡쇠 캐릭터 + 말풍선 ("어이쌰! 같이 떡 만들어볼까?") 표시.
- [ ] 총점 / 떡쇠 호감도 / 떡 만든 횟수 stat strip 표시.
- [ ] 미니게임 카드 3개:
  - **떡 만들기** (활성, 🍡 아이콘 + 재생 버튼)
  - **까치 심부름** (비활성, 🔒 + "곧 추가됩니다")
  - **장승 수문장** (비활성, 🔒 + "곧 추가됩니다")
- [ ] V-02 검증: "마을 = 미니게임 메뉴" 가 자명한가? 첫 진입 후 30초 안에 떡 만들기 카드 탭에 도달하는가?

### 7-3. 떡 만들기 화면 (V-01 fun, V-05 한 탭)
- [ ] 마을에서 떡 만들기 카드 탭 → fade transition (0.4초) → 박자 게임 진입.
- [ ] 떡쇠 focus 표정 + 인사 말풍선 잠시 표시.
- [ ] 화면 중앙 박자 indicator (gold target ring + navy 수축 ring) 표시.
- [ ] 진행 바 (떡 완성도) 가 화면 상단에 0% 부터 표시.
- [ ] **화면 어디든 탭** (버튼 아님) → 떡 메 한 번 (한 탭 원칙).
- [ ] V-05 검증: 탭 외 입력 (드래그·멀티터치) 요청이 0인가?

### 7-4. 박자 판정 (V-01 fun)
- [ ] 박자 도착 ±0.2s 안 탭 = `Perfect!` 텍스트 + 떡쇠 `EXPR_WIN` 표정 + 진행도 +12%.
- [ ] ±0.4s 안 = `Good` + 떡쇠 `EXPR_FOCUS` + +8%.
- [ ] 그 외 = `Miss` + 떡쇠 `EXPR_LOSE` (땀방울 표시) + +3%.
- [ ] Perfect 3 콤보 시 콤보 카운터 + 별 1개 획득 + 떡쇠 "와~ 끝내준다!" 말풍선.
- [ ] BPM 100 → 140 점진 가속 (8~12 박자에 걸쳐).

### 7-5. 결과 화면 (V-04 charm, V-06 재플레이)
- [ ] 진행도 100% 또는 12박자 도달 시 다이얼로그.
- [ ] 떡쇠 `EXPR_WIN` + 떡 이모지 표시.
- [ ] 별 1~3개가 elasticOut 으로 차례 등장 (Perfect 비율 70% 이상 = 3, 40% 이상 = 2, 미만 = 1).
- [ ] "+N 점" + Perfect/Good/Miss 카운트 + "떡쇠 호감도 +1" 표시.
- [ ] "한 판 더" 버튼 → 같은 화면에서 즉시 재시작 (V-06 재플레이 fun).
- [ ] "마을로" 버튼 → 마을 메뉴로 페이드 복귀.
- [ ] 마을 메뉴의 stat strip 에 점수·호감도·횟수 모두 +반영.

### 7-6. 세션 길이 (V-03)
- [ ] 1판 60~120초 안에 끝나는가? (BPM 100 시작, 12박자 → 약 7~10초 박자 + 진입·결과 포함 30~60초)
- [ ] 99p ≤ 180초?

### 7-7. 저장·복원
- [ ] 한 판 완료 후 브라우저 새로고침 → 마을 메뉴에 점수·호감도·횟수 유지.
- [ ] AppBar 새로고침 아이콘 → "초기화" 다이얼로그 → 모두 리셋.

---

## 8. 7단계 — 코드 수정 → hot reload

`flutter run -d chrome` 이 실행 중인 상태에서:

1. VSCode 에서 `lib/screens/tteok_minigame_screen.dart` 의 `_perfectWindow` (현재 0.20) 을 0.30 으로 변경.
2. `Cmd+S` 로 저장.
3. 터미널에서 `r` 키 입력 (자동 reload 안 되는 경우).
4. **0.5~1초 후** Chrome 화면에서 박자 zone 폭 변화 확인.

### 단축키 cheatsheet

```
r            # hot reload (코드 변경 반영, asset 미반영)
R            # hot restart (asset 변화 반영, state 초기화)
p            # widget 트리 표시 토글 (디버그)
q            # 종료
```

---

## 9. 8단계 — Android 실기기 (USB)

### 사전 요구
- Android 폰 + USB 케이블 (데이터 전송 가능).
- Android Studio + SDK + Platform-Tools 설치 (1회).

### Android Studio + SDK 설치

```bash
brew install --cask android-studio
```

- Android Studio 실행 → "More Actions" → SDK Manager
- 다음 컴포넌트 체크 후 설치:
  - Android SDK Platform 34
  - Android SDK Command-line Tools (latest)
  - Android SDK Build-Tools 34
  - Android SDK Platform-Tools (= `adb`)
- 라이선스 동의: `flutter doctor --android-licenses` → `y` 여러 번.
- 검증: `flutter doctor` 에서 `[✓] Android toolchain` 확인.

### 폰 설정 (1회)

1. 설정 → 휴대폰 정보 → 빌드 번호 7회 탭 → "개발자 모드 활성화".
2. 설정 → 개발자 옵션 → **USB 디버깅 ON**.
3. (Galaxy) "USB 디버깅(보안 설정)" 도 ON.

### 실행

```bash
cd /Users/kwonjen/projects/idle-survival-game/pocs/solbaram-flutter
flutter devices
```

```bash
flutter run -d <device-id>
# 또는 그냥
flutter run
# 메뉴에서 폰 선택
```

- 첫 빌드 ~1~2분, 이후 hot reload 1~2초.

---

## 10. 9단계 — APK 빌드 (베타·시연)

### Debug APK
```bash
flutter build apk --debug
```
- 출력: `build/app/outputs/flutter-apk/app-debug.apk`

### Release APK (베타·시연 권장)
```bash
flutter build apk --release
```
- 출력: `build/app/outputs/flutter-apk/app-release.apk`
- 빌드 시간 ~3~5분 (첫 빌드).

### sideload (본인 폰)

```bash
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

또는 카카오톡 "나에게" / Google Drive 로 폰 전송 → 폰 파일 매니저에서 APK 탭 → "출처를 알 수 없는 앱" 허용.

---

## 11. PoC 검증 항목 매핑 (V-01 ~ V-06)

`docs/design/02a-poc-gdd.md` §6 검증 항목과 PoC 빌드 동작 매핑.

| ID | 검증 목표 | PoC 코드 위치 | 측정 방법 |
|----|----------|-------------|----------|
| V-01 | 떡 만들기 1판 fun | `lib/screens/tteok_minigame_screen.dart` 전체 | 사용자 테스트 5~10명 직후 5점 척도 설문 |
| V-02 | 마을 = 미니게임 메뉴 자연 학습 | `lib/screens/village_menu_screen.dart` (카드 + 자물쇠 placeholder) | 화면 녹화 / 첫 진입 30초 내 떡 만들기 도달률 |
| V-03 | 1판 60~120초 cap | `tteok_minigame_screen.dart` `_maxBeats=12` + BPM 100~140 | 인게임 타이머 로그 (현 단계 stopwatch 만, log 추가는 backlog) |
| V-04 | 떡쇠 표정 = 보상 채널 | `lib/widgets/dokkaebi_character.dart` 4표정 + `tteok_minigame_screen` 표정 swap | 사용자 인터뷰 "표정 변화가 좋았다" |
| V-05 | 한 탭 원칙 | `tteok_minigame_screen.dart` `GestureDetector onTapDown` (화면 어디든) | 입력 이벤트 로그 (PoC 단계 미구현 — 인터뷰로 대체) |
| V-06 | 1판 후 재플레이 의향 | `_ResultDialog` 의 "한 판 더" 버튼 + 즉시 재시작 | 사용자 테스트 직후 행동 관찰 + 설문 |

---

## 12. 자주 발생하는 문제

### "Chrome 안 떠요"
- `flutter config --enable-web` 1회 실행 → 재시도.
- Chrome 미설치: `brew install --cask google-chrome`.

### "sprite 가 안 보여요" (떡쇠가 도형으로 표시)
- 정상. PoC v2 의 의도된 동작 — sprite 가 없으면 SVG fallback.
- 일러스트 sprite 원하면 5단계 참조.

### "한국어가 □ 로 표시"
- web build fallback 폰트 미스. 6단계 (Pretendard 다운로드) 참조.
- PoC 1차에선 무시 가능 (사용자 테스트 자체에는 영향 없음).

### "Hot reload 가 안 돼요"
- asset 변화는 hot reload `r` 미반영. hot restart `R` 사용.
- 그래도 안 되면 `q` → `flutter run -d chrome` 재실행.

---

## 13. 일상 iteration 권장 흐름

```
[평일 개발]
flutter run -d chrome 켜둔 채로
  → VSCode 에서 lib/ 코드 수정 → Cmd+S → 0.5초 후 화면 갱신
  → 박자 zone 폭·BPM·진행도 증가량 등 magic number 수정 후 즉시 체감
  → 만족하면 git commit

[주말 / 마일스톤]
flutter run -d <폰>  ← 실기기로 1시간 정도 직접 플레이
  → 터치 반응·세션 길이·V-04 표정 charm 체감
  → 발견된 이슈 docs/tech/_reviews/ 기록

[2주마다 / GDD iterate]
flutter build apk --release
  → 본인 + 지인 5~10명 폰 sideload
  → 사용자 테스트 (V-01~V-06 측정)
  → GDD v1 → v2 업데이트 인풋
```

---

## 14. 다음 작업 (PoC v2 검증 후)

1. **사용자 테스트**: 5~10명에게 APK 전달, V-01~V-06 측정.
2. **튜닝**: 박자 zone 폭 / BPM / 진행도 증가량 — V-01 결과 기반.
3. **sprite 일관성**: V-04 결과 기반 — 부족하면 LoRA 학습 또는 외주.
4. **미니게임 추가**: 까치 심부름 / 장승 수문장 등 (`02b-full-gdd-backlog.md`).
5. **SFX 도입**: `audioplayers` plugin + `ux-motif.md` §4.2 카탈로그.

---

## 메모

### PoC v2 한계 (의도적 제약)
- 미니게임: 떡 만들기 1종 — 정식은 5종+
- 캐릭터: 떡쇠 1명 (sprite or SVG) — 정식은 일러 + 까치·장승 추가
- 자원·시설·영웅·동맹 시스템: **없음** (장르 재정의)
- BGM·SFX: 미도입 (PoC 후 결정)
- 다국어: 한국어 hardcode
- 광고·결제·푸시: 없음
- 네트워크·서버: 없음 (단말 1대 로컬 저장)

### 본 빌드 시 재검토 항목
- `lib/screens/tteok_minigame_screen.dart` 박자 zone 폭 (0.20/0.40s) → V-01 사용자 테스트 후 튜닝
- BPM 100~140 → 너무 빠르면 80~120
- `lib/widgets/dokkaebi_character.dart` SVG fallback → 일러 sprite 또는 Spine animation
- `audioplayers` 또는 `flame_audio` plugin 도입 + SFX 7종 + BGM 1곡
- `lib/core/save_manager.dart` 단말 로컬 → 클라우드 (Firebase) — Phase 5
- 1초 tick `notifyListeners()` → `Selector` 부분 watch 최적화 (PoC v2 는 박자 frame timer 만 사용해서 v1 보다 효율적)
- Android Keystore (Play Console 업로드용)
- Firebase Analytics + Crashlytics 연동 (Phase 5)
- 미니게임 추가 시 `lib/data/minigame_meta.dart` 카탈로그 확장 + 화면 추가
