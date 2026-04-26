# PoC 실행·확인 가이드 (03-poc-workflow)

> 작성일: 2026-04-26 (전면 재작성) | tech-architect
>
> 백엔드 개발자가 Flutter 를 처음 설치해 PoC 화면을 보는 step-by-step 가이드.
> 목적: "한 명령어 = 한 결과" 로 모호한 표현 0개. 4가지 실행 경로를 비교·선택하게 함.

---

## 0. 빠른 의사결정 표

| 목적 | 경로 | 1회 실행 시간 | iteration (hot reload) |
|------|-----|------------|----------------------|
| **개발 중 가장 빠르게 화면 보기** | (1) `flutter run -d chrome` | ~10초 (첫 실행) | **0.5초** ⭐ |
| Android 본 환경 미리보기 (실기기 없음) | (2) Android 에뮬레이터 | ~30초~1분 | 1~2초 |
| **본인 폰에서 실제 체감** | (3) USB 실기기 | ~30초 | 1~2초 |
| 베타 테스터·외부 공유 | (4) APK 빌드 + sideload | ~3~5분 | 매 빌드마다 반복 |

> **권장 1주차 워크플로우**: 평소엔 (1) Chrome 으로 빠르게 iterate → 주 1회 (3) 실기기로 터치 UX·세션 길이 검증 → 마일스톤 시 (4) APK 로 본인·지인 폰에 sideload.

---

## 1. 사전 셋업 (한 번만)

### 1-1. Flutter SDK 설치 (Mac)

#### 옵션 A: Homebrew (권장)
```bash
brew install --cask flutter
```
- PATH 자동 등록. 새 터미널에서 `flutter --version` 으로 확인.
- 업그레이드: `brew upgrade flutter`.

#### 옵션 B: 공식 git clone (Homebrew 미사용 시)
```bash
mkdir -p ~/development
cd ~/development
git clone https://github.com/flutter/flutter.git -b stable
echo 'export PATH="$HOME/development/flutter/bin:$PATH"' >> ~/.zshrc
source ~/.zshrc
flutter --version
```

#### 검증
```bash
flutter --version
```
**예상 출력 예** (버전은 시점에 따라 다름):
```
Flutter 3.24.x • channel stable • https://github.com/flutter/flutter.git
Framework • revision xxxxxx (n days ago)
Engine • revision xxxxxx
Tools • Dart 3.5.x • DevTools 2.37.x
```

---

### 1-2. `flutter doctor` 결과 해석

```bash
flutter doctor
```

**전형적 첫 실행 출력 예**:
```
Doctor summary (to see all details, run flutter doctor -v):
[✓] Flutter (Channel stable, 3.24.x, on macOS 15.x ...)
[!] Android toolchain - develop for Android devices
    ✗ Unable to locate Android SDK.
[✗] Xcode - develop for iOS and macOS
[!] Android Studio (not installed)
[✓] VS Code (version 1.94.x)
[✓] Connected device (1 available)   ← Chrome 만 있는 상태
[✓] Network resources
```

**해석 가이드**:
- `[✓]` — 통과. 무시.
- `[!] Android toolchain` — Android 빌드를 하려면 SDK 필요. 1-3 단계로 해결.
- `[✗] Xcode` — iOS 빌드용. **현재 Android 전용이므로 무시**.
- `[!] Android Studio (not installed)` — 옵션 B (실기기/에뮬레이터) 갈 거면 1-3.

**규칙**: Android 빌드 (경로 2·3·4) 가 목적이면 `[✓] Android toolchain` 까지 만들기. Chrome 빠른 iterate (경로 1) 만 할 거면 `[✓] Chrome` 까지로도 충분.

---

### 1-3. Android Studio + Android SDK 설치

> 경로 (2) 에뮬레이터, (3) 실기기, (4) APK 빌드 중 하나라도 쓸 거면 필수.

#### 설치
```bash
brew install --cask android-studio
```
- 또는 공식 다운로드: https://developer.android.com/studio

#### 첫 실행 시
1. Android Studio 실행 → "More Actions" 또는 환영 화면 → "SDK Manager"
2. 다음 컴포넌트 체크 후 설치:
   - **Android SDK Platform 34** (또는 최신 안정)
   - **Android SDK Command-line Tools (latest)** ← `flutter doctor` 가 요구
   - **Android SDK Build-Tools 34**
   - **Android Emulator** (경로 2 만 필요)
   - **Android SDK Platform-Tools** (=`adb` 포함)

#### Android 라이선스 동의
```bash
flutter doctor --android-licenses
```
`y` 를 여러 번 입력해 모든 라이선스 동의.

#### 재검증
```bash
flutter doctor
```
이제 `[✓] Android toolchain` 이 나와야 함.

---

### 1-4. VSCode + Flutter 확장 설치

#### VSCode 자체 설치
```bash
brew install --cask visual-studio-code
```

#### 확장 2개 설치
VSCode 실행 → 좌측 Extensions 아이콘 (`Cmd+Shift+X`) → 검색·설치:
- **Flutter** (publisher: Dart Code) — 자동으로 Dart 확장도 함께 설치됨
- **Dart** (publisher: Dart Code)

#### 검증
- VSCode 명령 팔레트 (`Cmd+Shift+P`) → "Flutter: New Project" 가 자동완성에 나타나면 성공.

---

### 1-5. 프로젝트 생성 (1회)

```bash
cd ~/projects
flutter create --org com.kwonjen --project-name idle_survival_game idle_survival_game
cd idle_survival_game
flutter pub get
```
- `--org com.kwonjen` → Android package id 가 `com.kwonjen.idle_survival_game` 로 생성.
- `flutter pub get` = `mvn install` 의존성 fetch.

> 실제 PoC 프로젝트 디렉토리는 `/Users/kwonjen/projects/idle-survival-game/` (현 repo) 안에 둘지, 별도 폴더로 둘지 결정 필요 — 메모 참조.

---

## 2. 경로 (1) — Chrome (가장 빠른 iteration)

### 사전 요구
- Chrome 브라우저 설치 (Mac 기본 포함되어 있을 가능성 높음. 없으면 `brew install --cask google-chrome`)
- Flutter SDK 만 있으면 됨 (Android 셋업 불필요)

### 실행
```bash
cd ~/projects/idle_survival_game
flutter run -d chrome
```
- 첫 실행: ~10~30초 (web 컴파일 + Chrome 자동 실행)
- 이후: 코드 변경 → VSCode 에서 `Cmd+S` 저장 → 자동 hot reload 0.5초

### 터미널 단축키 (실행 중)
| 키 | 동작 |
|----|------|
| `r` | hot reload (state 보존, UI만 갱신) |
| `R` | hot restart (state 초기화, 처음부터) |
| `q` | 실행 종료 |
| `h` | 단축키 도움말 |

### 예상 소요
- 첫 실행: 10~30초
- 이후 iteration: 0.5~1초

### 트러블슈팅
- **에러**: `Chrome not found`
  → `flutter config --enable-web` 한 번 실행 후 재시도.
- **에러**: 한국어 폰트가 □ 로 표시
  → web build 의 한국어 fallback 폰트 이슈. PoC 단계는 무시 가능. 정식 빌드 시 `assets/fonts/` 에 NotoSansKR 추가.
- **자원 카운트가 안 늘어남**
  → `Timer.periodic` 이 시작 안 됐을 가능성. `ResourceManager.start()` 호출 위치 확인.

---

## 3. 경로 (2) — Android 에뮬레이터

### 사전 요구
- 1-3 (Android Studio + SDK) 완료
- `flutter doctor` 에서 `[✓] Android toolchain` 표시
- 디스크 여유 ~10GB (시스템 이미지 + 에뮬레이터 인스턴스)

### 에뮬레이터 생성 (1회)
1. Android Studio 실행 → "More Actions" → "Virtual Device Manager"
2. "Create Device" → 모델 예: **Pixel 6** 선택 → Next
3. 시스템 이미지: **API 34 (Android 14)** 선택 (없으면 다운로드)
4. AVD 이름 예: `Pixel_6_API_34` → Finish

### 에뮬레이터 실행
```bash
flutter emulators
```
**예상 출력**:
```
2 available emulators:

Id                  • Name                • Manufacturer • Platform
-------------------------------------------------------------------
Pixel_6_API_34      • Pixel 6 API 34      • Google       • android
```

```bash
flutter emulators --launch Pixel_6_API_34
```
에뮬레이터 창이 열림 (~30초~1분).

### 앱 실행
```bash
cd ~/projects/idle_survival_game
flutter run
```
- `-d` 옵션 없이 실행 시 연결된 device 가 1개면 자동 선택.
- 여러 개면 `flutter devices` 로 id 확인 후 `flutter run -d emulator-5554`.

### 예상 소요
- 첫 빌드: ~1~2분
- 이후 iteration (hot reload): 1~2초
- 에뮬레이터 부팅: ~30초~1분 (1회)

### 트러블슈팅
- **에뮬레이터가 매우 느림**
  → Android Studio Virtual Device Manager 에서 Edit → "Graphics" 를 "Hardware - GLES 2.0" 으로 변경.
- **에러**: `HAXM is not installed` (Intel Mac)
  → SDK Manager → "Intel x86 Emulator Accelerator (HAXM installer)" 설치. Apple Silicon Mac 은 HAXM 불필요 (자동 ARM 가속).
- **앱이 검은 화면으로 멈춤**
  → 첫 빌드 시 정상. 1~2분 기다리거나 터미널 로그 확인.

---

## 4. 경로 (3) — Android 실기기 (USB)

### 사전 요구
- 본인 Android 폰 (Galaxy/Pixel 등)
- USB 케이블 (데이터 전송 가능. 충전 전용 케이블 X)
- 1-3 (Android SDK + Platform-Tools = `adb`) 완료

### 폰 설정 (1회)
1. 폰 → 설정 → "휴대폰 정보" → "소프트웨어 정보" → "빌드 번호" 7회 탭
   → "개발자 모드를 사용 중" 토스트 메시지
2. 설정 → "개발자 옵션" → **USB 디버깅 ON**
3. (Galaxy 일부 모델) "USB 디버깅(보안 설정)" 도 ON 권장

### 연결 확인
```bash
flutter devices
```
**예상 출력 (성공)**:
```
2 connected devices:

SM_S921N (mobile) • R5CT70xxxxx        • android-arm64  • Android 14 (API 34)
Chrome (web)      • chrome             • web-javascript • Google Chrome 130.x
```
폰을 USB 로 처음 연결하면 폰 화면에 "USB 디버깅을 허용하시겠습니까?" 다이얼로그 → "허용" + "이 컴퓨터에서 항상 허용" 체크.

### 앱 실행
```bash
flutter run -d R5CT70xxxxx
```
- device id 는 `flutter devices` 출력에서 복사.
- 또는 `flutter run` 만 입력 후 메뉴에서 폰 선택.

### 예상 소요
- 첫 빌드 + 설치: ~1~2분
- 이후 iteration (hot reload): 1~2초
- 한 번 설치되면 USB 분리 후에도 `idle_survival_game` 앱 아이콘으로 실행 가능 (단 hot reload 는 USB 연결 중에만)

### 트러블슈팅
- **`flutter devices` 에 폰이 안 나타남**
  - USB 케이블이 데이터 전송 가능한지 확인 (충전 전용이면 안 됨)
  - 폰 알림 패널에서 "USB 사용 용도" → "파일 전송" 또는 "MTP" 선택
  - `adb devices` 직접 실행해서 `unauthorized` 가 나오면 폰에서 디버깅 허용 다이얼로그 다시 확인
- **에러**: `INSTALL_FAILED_USER_RESTRICTED`
  → Galaxy 폰의 "USB 디버깅(보안 설정)" 도 ON 필요.
- **에러**: `Gradle build failed` 첫 실행 시
  → 첫 빌드는 Gradle 의존성 다운로드로 5~10분 걸릴 수 있음. 인내. 두 번째부터 빠름.

---

## 5. 경로 (4) — APK 빌드 + sideload (베타 공유)

### 사전 요구
- Android SDK 완료 (1-3)
- 본인 또는 베타 테스터 폰

### Debug APK 빌드
```bash
cd ~/projects/idle_survival_game
flutter build apk --debug
```
- 출력 위치: `build/app/outputs/flutter-apk/app-debug.apk`
- 디버그 빌드는 sideload 즉시 실행 가능. 서명·release 키 불필요.

### Release APK 빌드 (베타·시연 권장)
```bash
flutter build apk --release
```
- 출력 위치: `build/app/outputs/flutter-apk/app-release.apk`
- 서명 키 미설정 시 Flutter 가 임시 debug 키로 서명 (Play Store 업로드는 불가, sideload 는 가능).
- 빌드 시간: ~3~5분 (첫 빌드), 이후 ~1~2분.

### sideload (본인 폰)
**옵션 A**: USB 연결 + adb
```bash
adb install -r build/app/outputs/flutter-apk/app-release.apk
```
- `-r` = 기존 설치 덮어쓰기.

**옵션 B**: 파일 공유
1. APK 파일을 Google Drive/Dropbox/카카오톡 "나에게" 등으로 폰에 전송
2. 폰 파일 매니저에서 APK 실행
3. "출처를 알 수 없는 앱" 허용 (설정 → 보안 → 처음 설치 시 1회 안내됨)

### 예상 소요
- Debug APK: ~1~2분
- Release APK: ~3~5분 (첫 빌드 5~8분)

### 트러블슈팅
- **에러**: `Execution failed for task ':app:lintVitalRelease'`
  → `android/app/build.gradle` 에 다음 추가 (PoC 한정):
  ```gradle
  android {
    lintOptions {
      checkReleaseBuilds false
    }
  }
  ```
- **APK 크기가 너무 큼 (>50MB)**
  → 정상. Flutter engine 자체가 ~15MB. 추후 `flutter build appbundle` (AAB) 로 Google Play 업로드 시 자동 split 으로 ~20MB 수준.
- **베타 테스터가 APK 설치 못 함**
  → 폰 보안 정책. "출처를 알 수 없는 앱 설치" 허용 안내 필수.

---

## 6. 일상 iteration 권장 흐름

```
[월~금 평일 개발]
flutter run -d chrome 켜둔 채로
  → VSCode 코드 수정 → Cmd+S → 0.5초 후 화면 갱신
  → 화면 보면서 즉시 자원 수치·UI 조정
  → 만족스러우면 git commit

[주말 / 마일스톤]
flutter run -d <폰>  ← 실기기로 1시간 정도 직접 플레이
  → 터치 반응·세션 길이·배터리 체감
  → 발견된 이슈는 GitHub Issues 또는 docs/tech/_reviews/ 기록

[2주마다 / GDD iterate 시점]
flutter build apk --release
  → 본인 + 지인 1~2명 폰에 sideload
  → 사용자 테스트 (GDD 8.1 검증 항목)
  → 결과를 GDD v0 → v1 업데이트 인풋으로
```

---

## 7. iOS 옵션 (별도 비고)

> Phase 5 LiveOps 단계에서 결정. **현재 PoC 스코프 외**.

요약:
- iOS 빌드는 macOS + Xcode 필수 (= 현재 사용자 환경 가능)
- Apple Developer Program 등록 필요 = **연 \$99**
- 사이드로드 (Ad-hoc) 는 등록한 Apple ID 와 폰을 연결한 provisioning profile 필요
- App Store 출시 시 별도 심사 (~7일)
- **Flutter 코드는 변경 불필요** — 동일 Dart 코드가 iOS·Android 양쪽 빌드. 차이는 빌드 toolchain 만.

결정 기준:
- Android 출시 후 retention·매출 데이터를 보고 iOS 확장 여부 결정.
- Phase 5 LiveOps 진입 시 `04-ios-build.md` 별도 작성 예정.

---

## 8. 자주 쓸 명령어 cheat sheet

```bash
# 환경 검증
flutter --version
flutter doctor
flutter doctor -v             # 상세

# 의존성
flutter pub get               # 의존성 설치 (= mvn install)
flutter pub upgrade           # 의존성 최신
flutter pub outdated          # 오래된 패키지 확인

# 디바이스
flutter devices               # 연결된 device 목록
flutter emulators             # 사용 가능 에뮬레이터
flutter emulators --launch <id>

# 실행
flutter run                   # 자동 device 선택
flutter run -d chrome         # 강제 web
flutter run -d <id>           # 특정 device
flutter run --release         # release 모드 실행 (성능 측정용)

# 빌드
flutter build apk --debug
flutter build apk --release
flutter build appbundle --release   # AAB (Play Store 업로드용, Phase 5)

# 프로젝트 정리
flutter clean                 # 빌드 캐시 삭제 (이상 동작 시)
flutter pub get               # 의존성 재설치

# 분석/포맷
flutter analyze               # lint (= mvn verify)
dart format lib/              # 자동 포맷
```

---

## 메모

### 검증 거리
- `flutter doctor` 출력은 사용자 Mac (Apple Silicon vs Intel) 에 따라 다름. 사용자가 처음 실행했을 때 막히는 항목이 무엇인지 보고 본 문서 1-2 / 1-3 절 보강 필요.
- Galaxy / Pixel 외 폰 (Xiaomi 등) 의 USB 디버깅 활성화 단계가 다를 수 있음. 사용자 폰 모델 확정 시 보강.
- Apple Silicon Mac 에서 Android Studio 첫 실행 시 Rosetta 요구하는 경우 있음 (Android Emulator). 발생 시 1회 안내 추가.

### 후속 작업
- **프로젝트 위치 결정**: 현재 repo (`/Users/kwonjen/projects/idle-survival-game/`) 는 docs 만 있음. Flutter 프로젝트를 어디 둘지:
  - 옵션 A: 같은 repo 안에 `app/` 서브 디렉토리로 (mono-repo)
  - 옵션 B: 별도 repo `idle-survival-game-app` (docs repo 와 분리)
  - **권장**: 옵션 A (1인 개발 단계는 통합이 편함). 본 문서 1-5 절은 별도 폴더 가정으로 썼으므로, 결정 후 경로 보정 필요.
- **Git ignore**: Flutter 프로젝트의 `.gitignore` 는 `flutter create` 가 자동 생성. `build/`, `.dart_tool/`, `.flutter-plugins`, `*.iml` 등 포함됨.
- **VSCode launch.json**: 디버그 실행 구성. PoC 1차 통과 후 보강.
- **베타 테스터 채널**: APK sideload 는 ad-hoc. 정식 베타는 Google Play Internal Testing track 사용 (Phase 5 LiveOps).

### 단계별 우선순위 재확인
1. (Day 1) Flutter 설치 + Chrome 으로 hello world 화면 확인
2. (Day 2~5) `lib/` 구조 만들고 PoC 코어 (자원 누적·시설 업그레이드) 구현 — 전부 Chrome iterate
3. (Day 6) 윷놀이 미니게임 추가
4. (Day 7) Android 에뮬레이터로 첫 모바일 확인
5. (Week 2) 실기기 USB 연결 + APK 빌드 + 본인 폰 sideload
6. (Week 2~) 사용자 테스트 5~10명 → GDD iterate
