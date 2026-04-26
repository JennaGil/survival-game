# PoC 실행·확인 가이드 (03-poc-workflow)

> 작성일: 2026-04-26 | tech-architect
>
> 백엔드 개발자가 Unity 를 처음 열어 PoC 결과를 직접 확인하는 step-by-step 가이드.  
> "코드를 짜고 → 결과를 눈으로 본다" 사이클을 가능한 빠르게 돌리는 것이 목표.

---

## 0. Unity 설치 요구사항 체크리스트

PoC 시작 전 아래 항목을 순서대로 확인한다.

### 0-1. Unity Hub 설치
- [unityhub 다운로드](https://unity.com/download) 에서 Unity Hub 설치
- Unity Hub 는 Unity 버전·프로젝트를 통합 관리하는 런처

### 0-2. Unity 6 LTS 설치
```
Unity Hub 열기
→ 좌측 메뉴 "Installs"
→ 우상단 "Install Editor" 클릭
→ "Unity 6000.0.x LTS" 검색 및 선택
→ 모듈 선택 화면에서 아래 항목 체크:
   ✅ Android Build Support
   ✅ Android SDK & NDK Tools  (자동 포함됨)
   ✅ OpenJDK                  (자동 포함됨)
   ✅ (선택) WebGL Build Support  — 웹 빌드 원할 경우
→ Install 클릭 → 완료까지 대기 (약 10-20분)
```

### 0-3. IDE 설치
- **JetBrains Rider** (권장): [jetbrains.com/rider](https://www.jetbrains.com/rider/) 에서 설치
- 대안: [VSCode](https://code.visualstudio.com/) + C# Dev Kit 확장 + Unity 확장 설치

### 0-4. Android 기기 (APK 테스트 시에만)
- 테스트할 Android 폰
- USB 케이블 (데이터 전송 가능 타입)
- `adb` 명령어 — Android Build Support 설치 시 Unity 번들 adb 사용 가능

### 체크리스트 요약

| 항목 | 필수 여부 | 확인 |
|------|---------|------|
| Unity Hub 설치 | 필수 | ☐ |
| Unity 6000.0 LTS | 필수 | ☐ |
| Android Build Support 모듈 | APK 빌드 시 필수 | ☐ |
| WebGL Build Support 모듈 | 웹 빌드 시 필수 | ☐ |
| Rider 또는 VSCode | 코드 편집 시 필수 | ☐ |
| Android 폰 + USB | 실기기 테스트 시 필수 | ☐ |

---

## 1. 처음 프로젝트 여는 방법

Unity 프로젝트를 처음 열 때의 절차:

```
1. Unity Hub 실행
2. 좌측 메뉴 "Projects" 클릭
3. 우상단 "Open" 또는 "Add project from disk" 클릭
4. idle-survival-game 폴더 선택 (프로젝트 루트, Assets/ 폴더가 있는 폴더)
5. 프로젝트 목록에 추가됨
6. Editor Version 확인: 프로젝트 항목 옆 Unity 버전이 "6000.0.x" 인지 확인
   → 다른 버전이면 우측 점 세 개 메뉴 → "Change Editor Version" 으로 변경
7. 프로젝트 이름 클릭 → Unity Editor 가 열림 (첫 로딩은 5-10분 소요)
8. Editor 열리면 좌측 "Project" 탭에서 Assets/_Game/Scenes/ 폴더 확인
9. "BootScene" 또는 "MainVillageScene" 더블클릭 → Scene 뷰에 마을 화면 표시
```

---

## 2. 개발 중 가장 빠른 확인 방법 — Unity Editor Play Mode

**가장 빠른 iteration 방법이다.** 코드 수정 후 수 초 이내에 결과를 볼 수 있다.

```
1. Unity Editor 에서 작업할 씬 열기
   (예: Assets/_Game/Scenes/MainVillageScene 더블클릭)

2. 코드 수정 → 저장 (Cmd+S / Ctrl+S)
   → Unity 가 자동으로 스크립트 재컴파일 (Editor 하단에 로딩 바 표시)
   → 컴파일 완료될 때까지 대기 (보통 1-5초)

3. 상단 중앙 ▶ Play 버튼 클릭
   → Game 뷰로 전환되어 실제 게임 화면 표시
   → 마우스/키보드로 인터랙션 가능

4. 결과 확인 후 다시 ▶ 버튼 클릭 (또는 Cmd+P) → Play 중지
   → 코드 수정 → 다시 Play 반복
```

**팁: Domain Reload 끄면 더 빠르다**
```
Unity → Edit → Project Settings → Editor
→ "Enter Play Mode Settings" 체크
→ "Reload Domain" 체크 해제
→ "Reload Scene" 체크 해제
→ Play 재시작 속도가 ~1초로 단축됨
   (단, 정적 변수 초기화를 직접 관리해야 함 — PoC 에서는 큰 문제 없음)
```

**왜 가장 빠른가?**
- 빌드 과정 없이 에디터 안에서 바로 실행
- 코드 수정 → 재컴파일 → Play 전체 사이클이 보통 3-10초
- WebGL/APK 빌드 (수분)와 비교 불가능하게 빠름

---

## 3. 웹 빌드 (WebGL) — PC 브라우저에서 확인

**적합한 상황**: 다른 사람에게 링크 하나로 공유하고 싶을 때, 또는 Android 기기 없이 레이아웃을 확인할 때.

> **주의**: WebGL 모듈이 설치되어 있어야 한다 (0-2 체크리스트 참고).

```
1. Unity → File → Build Settings (Shift+Cmd+B / Shift+Ctrl+B)

2. 좌측 플랫폼 목록에서 "WebGL" 선택
   → 현재 플랫폼이 Android 등 다른 것이면 우하단 "Switch Platform" 클릭
   → 플랫폼 전환 대기 (1-2분)

3. "Add Open Scenes" 클릭 → 현재 씬이 빌드 목록에 추가됨
   → BootScene 을 0번으로, 나머지 씬을 순서대로 추가

4. 우하단 "Build and Run" 클릭
   → 빌드 출력 폴더 선택 (예: 프로젝트 루트 외부의 Build/WebGL/ 폴더 새로 만들기)
   → 빌드 시작 (5-15분 소요)
   → 완료 후 로컬 웹 서버 자동 실행 → 브라우저에서 자동으로 열림

5. 브라우저에서 게임 확인 (http://localhost:XXXX/)
```

**공유 방법 (선택)**
```
빌드된 Build/WebGL/ 폴더를 통째로 웹 호스팅에 올리면 URL 하나로 공유 가능:
- GitHub Pages (무료): 저장소 → Settings → Pages → 폴더 지정
- itch.io (무료): HTML5 game 업로드 → 비공개 URL 생성
- Netlify, Vercel (무료 플랜): 폴더 드래그앤드롭으로 즉시 배포
```

---

## 4. Android APK 빌드 — 실기기에서 확인

**적합한 상황**: 실제 터치 조작, 실제 Android 성능, 가로/세로 전환 등을 확인할 때.

### 4-1. Android Build Support 모듈 설치 확인
```
Unity Hub → Installs → Unity 6000.0.x 항목 옆 점 세 개 메뉴
→ "Add modules" 클릭
→ "Android Build Support" 체크 여부 확인
→ 미설치 시 체크 후 Install
```

### 4-2. Unity 빌드 설정 변경
```
1. Unity → File → Build Settings

2. 좌측 플랫폼 목록에서 "Android" 선택
   → "Switch Platform" 클릭 → 플랫폼 전환 대기 (1-3분)

3. Player Settings (좌하단 버튼) 에서:
   → Company Name / Product Name 입력 (앱 식별자에 사용됨)
   → Other Settings → Minimum API Level = "Android 7.0 (API level 24)"
   → Other Settings → Target API Level = "Android 14 (API level 34)"
   → Other Settings → Scripting Backend = "IL2CPP"
   → Other Settings → Target Architectures = "ARM64" + "ARMv7" 체크

4. Build Settings → "Add Open Scenes" 로 씬 추가

5. 빌드 방법 선택:
   A) APK (sideload 테스트용): "Build" 클릭 → .apk 파일 저장 위치 선택
   B) AAB (Play Console 업로드용): "Build App Bundle (Google Play)" 체크 후 "Build"
```

### 4-3. 기기에 APK 설치 (Sideload)

**방법 A: adb 명령어 (가장 확실)**

먼저 Android 기기에서 개발자 옵션을 활성화한다:
```
Android 기기에서:
설정 → 휴대전화 정보 → 빌드 번호 → 7번 탭 (화면에 "개발자가 되었습니다" 표시)
→ 설정 → 개발자 옵션 → USB 디버깅 켜기
→ USB 케이블로 PC 와 연결
→ 기기에서 "이 컴퓨터를 신뢰하시겠습니까?" 팝업 → 확인
```

PC 에서 adb 로 설치:
```bash
# Unity 번들 adb 경로 (macOS 예시)
# ~/Library/Unity/Hub/Editor/6000.0.x/PlaybackEngines/AndroidPlayer/SDK/platform-tools/adb

# 기기 연결 확인
adb devices
# 출력 예시: "RFXXXXXXXX    device" → 정상 연결

# APK 설치
adb install -r /path/to/your/build/game.apk
# -r 플래그: 기존 설치된 앱이 있으면 교체

# 설치 성공 시: "Success" 출력
```

**방법 B: 파일 직접 이동 (adb 없을 때)**
```
1. USB 연결 후 파일 전송 모드 선택
2. .apk 파일을 Android 기기의 Downloads 폴더에 복사
3. Android 기기에서 파일 관리자 앱 → Downloads → game.apk 탭
4. "이 출처에서 앱 설치 허용" 팝업 → 허용
5. 설치 완료
```

---

## 5. 확인 경로 비교 요약

| 확인 방법 | 소요 시간 | 적합한 상황 | 필요한 것 |
|----------|---------|------------|---------|
| **Editor Play Mode** | 3-10초 | 개발 중 일상 iteration | Unity Editor |
| **WebGL Build and Run** | 5-15분 | UI 레이아웃 확인, 타인 공유 | WebGL 모듈, 브라우저 |
| **Android APK** | 10-20분 | 실제 터치/성능 체감 | Android 모듈, 기기, USB |
| **Android aab → Play Console** | 30분+ | 공개 배포 직전 | Google Play Console 계정 |

**권장 워크플로우**
```
일상 코딩  →  Editor Play Mode (수 초)
기능 완성  →  Editor Play Mode 로 최종 확인
마일스톤   →  Android APK sideload 로 실기기 체감
공유·시연  →  WebGL 빌드 → itch.io 또는 GitHub Pages 링크
```

---

## 6. 이미지·아트 없이 PoC 시작하는 방법

PoC 단계에서는 정식 아트 없이도 게임 로직을 확인할 수 있다.

### Placeholder 스프라이트 사용
```
Unity → Window → 2D → Sprite Editor
→ 또는 프로젝트 창 우클릭 → Create → 2D → Sprites → Square/Circle
→ 색상만 다른 사각형으로 건물·캐릭터 표현 가능
```

### Unity Asset Store 무료 에셋
```
Unity → Window → Asset Store (브라우저로 열림)
→ "2D characters free" / "village tilemap free" 검색
→ 무료 에셋 다운로드 → 프로젝트에 import
→ PoC 용으로 사용 (라이선스 확인: 개인 프로젝트 OK 여부)
```

### AI 이미지 생성 프롬프트 예시
정식 아트 전 AI 이미지로 방향성 검토할 때:
```
도깨비 캐릭터:
"cute chibi goblin character, Korean dokkaebi, 2D game sprite, 
simple design, pastel colors, white background, 
idle animation pose, fantasy mobile game style"

마을 건물:
"Korean traditional village building, hanok style, 
2D game asset, top-down view, cute simple design, 
mobile idle game, pastel warm colors"

배경:
"Korean folklore village background, 2D mobile game, 
day time, cute art style, hanok buildings, 
nature elements, soft colors"
```

생성 도구: Midjourney, Adobe Firefly, DALL-E 3, Stable Diffusion (ComfyUI)  
생성 후 투명 배경 제거: remove.bg, Photoshop, GIMP

---

## 메모

### PoC 한계 — 인지하고 진행할 것
- Editor Play Mode 는 실제 모바일 성능을 반영하지 않는다. 60fps Editor ≠ 저사양 Android 30fps
- WebGL 빌드는 iOS Safari 에서 사운드·WebGL 제한이 있다. 안드로이드 Chrome 에서 확인 권장
- APK sideload 설치 시 Google Play Protect 경고가 뜨는 것은 정상. "무시하고 설치" 선택
- `Application.persistentDataPath` 저장 경로는 Android 에서 `/data/data/<패키지명>/files/` 이다. 개발자 옵션 활성화 기기에서 `adb shell` 로 접근 가능

### 본 빌드 시 반드시 재검토할 항목
- [ ] Google Play Console 개발자 계정 등록 ($25 일회성)
- [ ] AAB 빌드 → Internal Track 업로드 → 직접 테스트 (Play Console 내부 테스트 트랙)
- [ ] ProGuard / R8 난독화 설정 확인 (IL2CPP 기본 적용이지만 추가 설정 권장)
- [ ] Android 권한 선언 (`AndroidManifest.xml`): INTERNET (분석/광고), VIBRATE (피드백)
- [ ] Firebase Analytics + Crashlytics 연동 (사용자 행동 추적, 충돌 분석)
- [ ] 앱 아이콘·스플래시 화면 정식 아트로 교체 (Player Settings → Splash Image)
- [ ] Unity Personal 플랜 매출 한도 ($200K) 초과 여부 확인 후 Pro 업그레이드 시점 결정
- [ ] 클라우드 저장 (Firebase Realtime DB 또는 Playfab) 으로 로컬 JSON 교체
- [ ] minSDK API 24 가 타겟 유저 기기와 맞는지 Play Console 기기 호환성 리포트로 재확인
