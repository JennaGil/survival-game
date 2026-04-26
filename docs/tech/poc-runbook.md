# PoC Runbook — 솔바람골 (Flutter)

> 작성일 2026-04-26 (Flutter 전환 후 전면 재작성) / 대상: Flutter 를 처음 사용하는 백엔드 개발자
>
> **이전 Unity 기반 runbook 폐기.** 현재 PoC 는 Flutter 3.x + Dart 3.x.
> 한 명령어 (`flutter run -d chrome`) 로 브라우저에서 즉시 확인 가능.
>
> 이 문서대로 따라하면 약 30분 안에 PoC 게임이 화면에서 돌아갑니다.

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

자세한 옵션 비교는 `03-poc-workflow.md` 참조.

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
└── lib/
    ├── main.dart
    ├── app.dart
    ├── core/      (resource·building·save manager)
    ├── data/      (resource_type·building_data·game_save_data)
    ├── screens/   (boot·village·yutnori)
    ├── widgets/   (resource_hud·building_card·yutnori_board)
    └── utils/     (time_utils)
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

- 기존 `lib/`, `pubspec.yaml` 은 보존됨.
- `--platforms=android,web` 으로 PoC 에 필요한 플랫폼만 생성.
- 이후 다시 `flutter pub get`.

---

## 4. 3단계 — Chrome 에서 실행 (가장 자주 쓸 명령)

```bash
flutter run -d chrome
```

- 첫 빌드 ~10~30초 → Chrome 자동 실행 → PoC 화면 표시.
- 실행 중 터미널 단축키:
  - `r` = hot reload (state 보존, UI 만 갱신, 0.5초)
  - `R` = hot restart (state 초기화, 1~2초)
  - `q` = 종료
  - `h` = 단축키 도움말

### 트러블슈팅

| 증상 | 원인·해결 |
|------|---------|
| `Chrome not found` | `flutter config --enable-web` 1회 실행 후 재시도. |
| `pub get` 실패 (`Could not find package`) | 인터넷 확인. `flutter clean && flutter pub get` 재시도. |
| `flutter doctor` 빨간 X 만 가득 | 1-3 절 참조해서 항목별 해결. Chrome 만 있으면 본 단계 진행 가능. |
| 한국어가 □ 로 표시 | web build 의 한국어 fallback 폰트 미스. PoC 는 무시 가능. 정식 빌드 시 NotoSansKR 추가. |

---

## 5. 4단계 — 동작 확인 체크리스트

브라우저에서 PoC 가 떴을 때 다음 항목을 확인하세요:

### 5-1. 부팅 화면
- [ ] '솔바람골' 타이틀 + 로딩 인디케이터 잠시 표시.
- [ ] 1~2초 후 자동으로 마을 화면으로 전환.

### 5-2. 자원 자동 누적 (방치형 성장 검증)
- [ ] 화면 상단 HUD 에 도토리·신목재 표시 (현재량 / cap, +N/s).
- [ ] **1초마다 양쪽 자원이 +1 씩 자동 증가** (시설 레벨 1 기본).
- [ ] HUD 아래 시설 카드 2개 (도토리밭, 신나무숲) 표시.

### 5-3. 시설 업그레이드
- [ ] 자원이 30 이상 모이면 다른 시설의 "업그레이드" 버튼 활성화.
- [ ] 업그레이드 시 해당 자원 차감 + 시설 레벨 +1 + 생산률 (+N/s) 증가.
- [ ] 최대 레벨 (3) 도달 시 버튼이 "최대 레벨" 로 비활성화.

### 5-4. 윷놀이 미니게임 (변주 검증)
- [ ] "윷놀이 한판" 버튼 → 윷놀이 화면 진입.
- [ ] "윷 던지기" 탭 → 도/개/걸/윷/모 결과 표시 + 빨간 말이 트랙에서 이동.
- [ ] 윷·모면 "한 번 더 던지세요" 안내.
- [ ] 트랙 20칸 1바퀴 완주 → "도토리 +100 획득!" 다이얼로그 → 마을 복귀.
- [ ] 마을 HUD 에 도토리 +100 반영됨.

### 5-5. 저장·복원·오프라인
- [ ] AppBar 의 새로고침 버튼 → "초기화" 시 자원·시설 모두 리셋.
- [ ] 브라우저 탭 닫고 다시 `flutter run -d chrome` → 자원·시설 레벨 유지.
- [ ] 5분 이상 닫고 재실행 → BootScreen 에서 "솔바람 소식" 다이얼로그로 오프라인 보상 표시.

---

## 6. 5단계 — 코드 수정 → hot reload

`flutter run -d chrome` 이 실행 중인 상태에서:

1. VSCode 에서 `lib/data/building_data.dart` 의 `productionByLevel` 값 변경 (예: `[0, 1, 3, 6]` → `[0, 5, 10, 20]`).
2. `Cmd+S` 로 저장.
3. 터미널에서 `r` 키 입력 (자동 reload 가 안 되는 경우).
4. **0.5~1초 후** Chrome 화면에서 자원 증가 속도 변화 확인.

> VSCode + Flutter 확장 설치 시 `Cmd+S` 만으로 자동 hot reload. 별도 `r` 입력 불필요.

### 단축키 cheatsheet

```bash
r            # hot reload
R            # hot restart
p            # widget 트리 표시 토글 (디버그)
o            # iOS/Android 모드 전환 (시뮬)
q            # 종료
```

---

## 7. 6단계 — Android 실기기 (USB)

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

**예상**:
```
SM_S921N (mobile)  • R5CT70xxxxx        • android-arm64
Chrome (web)       • chrome             • web-javascript
```

```bash
flutter run -d R5CT70xxxxx
# 또는 그냥
flutter run
# 메뉴에서 폰 선택
```

- 첫 빌드 ~1~2분, 이후 hot reload 1~2초.
- USB 분리 후에도 폰 앱 아이콘으로 실행 가능 (단 hot reload 는 USB 연결 중에만).

### 트러블슈팅

| 증상 | 해결 |
|------|------|
| `flutter devices` 에 폰 미표시 | USB 케이블 데이터 전송 가능한지 확인 / 폰 알림 패널에서 "USB 사용 용도 → 파일 전송" 선택 / `adb devices` 직접 실행해 unauthorized 시 폰에서 디버깅 허용 |
| `INSTALL_FAILED_USER_RESTRICTED` | Galaxy 의 "USB 디버깅(보안 설정)" ON |
| `Gradle build failed` 첫 빌드 | 첫 빌드는 의존성 다운로드로 5~10분 가능. 인내. |

---

## 8. 7단계 — APK 빌드 (베타·시연)

### Debug APK
```bash
flutter build apk --debug
```
- 출력: `build/app/outputs/flutter-apk/app-debug.apk`
- 즉시 sideload 가능. 서명 키 불필요.

### Release APK (베타·시연 권장)
```bash
flutter build apk --release
```
- 출력: `build/app/outputs/flutter-apk/app-release.apk`
- 빌드 시간 ~3~5분 (첫 빌드).
- 임시 debug 키로 서명 (Play Store 업로드 X, sideload OK).

### sideload (본인 폰)

**옵션 A — adb**:
```bash
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

**옵션 B — 파일 공유**:
1. APK 를 카카오톡 "나에게" / Google Drive 등으로 폰 전송.
2. 폰 파일 매니저에서 APK 탭.
3. "출처를 알 수 없는 앱" 허용.

### 트러블슈팅

| 증상 | 해결 |
|------|------|
| `Execution failed for task ':app:lintVitalRelease'` | `android/app/build.gradle` 에 `lintOptions { checkReleaseBuilds false }` 추가 (PoC 한정) |
| APK 크기 ~50MB | 정상. Flutter engine 자체 ~15MB. AAB (`flutter build appbundle`) 로 Play 업로드 시 자동 split → ~20MB |

---

## 9. 자주 발생하는 문제 종합

### "Chrome 안 떠요"
- `flutter config --enable-web` 1회 실행 → `flutter run -d chrome` 재시도.
- Chrome 미설치 시: `brew install --cask google-chrome`.

### "`flutter pub get` 실패 (Could not find package)"
- 인터넷 확인.
- `flutter clean` → `flutter pub get` 재시도.
- pubspec.yaml 의 `dependencies` 섹션 띄어쓰기 (YAML 들여쓰기 2칸).

### "`flutter doctor` 빨간 X / 노란 ! 가득"
- Chrome 빠른 iterate (1~5 단계) 만 할 거면 `[✓] Chrome` 까지로도 OK.
- Android 빌드 (6~7 단계) 가 목적이면 `[✓] Android toolchain` 까지 만들기 → 7-1 절 참조.
- iOS 관련 `[✗] Xcode` 는 무시 (Android 전용).

### "Android device 인식 안 됨"
- USB 케이블 데이터 전송 가능한지 (충전 전용 X).
- 폰 알림에서 "USB 사용 용도 → 파일 전송" 선택.
- `adb devices` 직접 실행해 `unauthorized` 면 폰에서 디버깅 허용 다이얼로그 다시 확인.
- Galaxy 는 "USB 디버깅(보안 설정)" 도 추가로 ON.

### "Hot reload 가 안 돼요"
- 터미널에 `q` 입력 후 다시 `flutter run`.
- `R` (대문자) 로 hot restart 시도.
- VSCode 재시작.

### "한국어가 □ 사각형으로 표시"
- web build 의 fallback 폰트 이슈. PoC 한정 무시 가능.
- 정식 빌드 시 `assets/fonts/NotoSansKR-Regular.ttf` 추가 + `pubspec.yaml` `flutter.fonts` 등록.

---

## 10. 일상 iteration 권장 흐름

```
[평일 개발]
flutter run -d chrome 켜둔 채로
  → VSCode 에서 lib/ 코드 수정 → Cmd+S → 0.5초 후 화면 갱신
  → 만족하면 git commit

[주말 / 마일스톤]
flutter run -d <폰>  ← 실기기로 1시간 정도 직접 플레이
  → 터치 반응·세션 길이·배터리 체감
  → 발견된 이슈 GitHub Issues / docs/tech/_reviews/ 기록

[2주마다 / GDD iterate]
flutter build apk --release
  → 본인 + 지인 1~2명 폰 sideload
  → 사용자 테스트 (GDD 8.1 검증 항목)
  → GDD v0 → v1 업데이트 인풋
```

---

## 11. 다음 작업 (PoC 검증 후)

1. **사용자 테스트**: 5~10명에게 APK 전달, GDD 8.1 의 8개 검증 항목 측정.
2. **GDD v0 → v1**: 측정 결과로 미확정 항목 결정 (`docs/design/02-gdd-v0.md` 메모 참조).
3. **아트 디렉션**: Phase 3 진입, placeholder 색상 블록 → SD 캐릭터 스프라이트 (`flame` 패키지 도입 검토).
4. **미니게임 추가**: 윷놀이 외 4종 (제기차기·떡 만들기·강강술래·씨름) 순차 구현.

---

## 메모

### PoC 한계 (의도적 제약)
- 자원: 2종 (도토리·신목재) — 정식은 4종.
- 시설: 2종 (도토리밭·신나무숲), 최대 레벨 3 — 정식은 7종, 최대 레벨 10.
- 미니게임: 윷놀이 1종 — 정식은 5종.
- 캐릭터: placeholder 색상 블록 — 정식은 SD 스프라이트.
- 네트워크·서버: 없음 (단말 1대 로컬 저장).
- 광고·결제·푸시: 없음.
- 다국어: 한국어 hardcode.

### 본 빌드 시 재검토 항목
- `lib/data/building_data.dart` 의 `kBuildingCatalog` 7종 확장 + 마을 회관 상한 적용.
- `lib/core/resource_manager.dart` 의 자원 cap (현재 100,000 고정) → 시설/영웅 레벨 기반 동적 cap.
- `lib/core/save_manager.dart` 의 단말 로컬 저장 → 클라우드 저장 + 위변조 방지 (Phase 5 LiveOps).
- `lib/screens/yutnori_screen.dart` 의 가중치 랜덤 → 윷 4개 독립 던지기 (등 개수 = 결과) 로 통계적 정확도 확보.
- 1초 tick `notifyListeners()` 가 widget 트리 전체 재빌드 → `Selector` 부분 watch 최적화.
- TMP_Text 한국어 폰트: 정식 빌드 전 NotoSansKR 추가 (`assets/fonts/`).
- Android Keystore 등록 (Play Console 업로드용).
- Firebase Analytics + Crashlytics 연동 (Phase 5 LiveOps).
- `flame` 패키지 도입 (스프라이트 애니메이션·게임 루프) — Phase 3 아트 디렉션 후.
