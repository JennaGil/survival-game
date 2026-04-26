# PoC Runbook — 솔바람골 (Unity 처음 사용자용)

> 작성일 2026-04-26 / 대상: Unity를 처음 사용하는 백엔드 개발자
>
> 이 문서대로 따라하면 약 30분 안에 PoC 게임이 화면에서 돌아갑니다.
> 메뉴 한 번 클릭으로 씬이 자동 생성됩니다 — 수동 셋업 필요 없음.

---

## 0. 사전 준비 (한 번만)

### 0.1 Unity Hub 설치
1. [unity.com/download](https://unity.com/download) 에서 Unity Hub Mac 버전 다운로드
2. 다운받은 .dmg 실행 → Applications 폴더로 드래그
3. Unity Hub 실행 → Unity 계정 로그인 (없으면 무료 가입)

### 0.2 Unity Editor 설치
1. Unity Hub → **Installs** 탭 → **Install Editor** 클릭
2. **Unity 6000.0 LTS** (또는 가장 최신 6.x LTS) 선택 → Install
3. 모듈 선택 화면에서 다음을 체크:
   - ✅ **Android Build Support**
     - ✅ OpenJDK (자동 선택)
     - ✅ Android SDK & NDK Tools (자동 선택)
4. Install 클릭 → 설치 5~15분 소요

### 0.3 IDE (선택)
- **JetBrains Rider** (유료, 가장 쾌적) 또는 **VSCode + C# Dev Kit 확장** (무료)
- Unity Editor에서 자동 감지됨

---

## 1. 프로젝트 열기

1. Unity Hub → **Projects** 탭 → **Add** → **Add project from disk**
2. 폴더 선택: `/Users/kwonjen/projects/idle-survival-game/pocs/solbaram-poc`
3. 목록에 추가된 항목 클릭 → 프로젝트 열기 (첫 임포트는 5~10분 소요)
4. Unity 창이 뜨면 준비 완료

> **참고**: Unity는 처음 프로젝트를 열 때 `Library/`, `Temp/` 등의 캐시 폴더를 자동 생성합니다. 정상 동작입니다 (`.gitignore`에 이미 제외됨).

---

## 2. TextMeshPro 필수 리소스 임포트 (한 번만)

씬에 한국어 텍스트를 표시하려면 TMP 리소스 임포트가 한 번 필요합니다.

1. Unity 상단 메뉴 → **Window** → **TextMeshPro** → **Import TMP Essential Resources**
2. 팝업이 뜨면 **Import TMP Essentials** 버튼 클릭 → 임포트 (10초 정도)
3. (선택) Examples & Extras도 임포트해두면 폰트 샘플이 추가됨

---

## 3. 씬 자동 생성 (메뉴 한 번 클릭)

1. Unity 상단 메뉴 → **솔바람골** → **전체 씬 자동 세팅**
2. "세팅 완료" 팝업이 뜨면 확인 클릭
3. 자동으로 BootScene이 열림

이 한 번의 클릭으로 다음이 모두 생성됩니다:
- `Assets/_Game/Scenes/BootScene.unity`
- `Assets/_Game/Scenes/MainVillageScene.unity`
- `Assets/_Game/Scenes/MiniGameScene.unity`
- Build Settings에 씬 3개 자동 등록
- 각 씬에 필요한 GameObject·Canvas·UI·Camera·EventSystem 모두 자동 배치
- 모든 매니저 컴포넌트(`GameManager`, `ResourceManager` 등) 자동 추가

> **TMP가 임포트되지 않은 경우**: 메뉴 실행 시 안내 팝업이 뜹니다. 2단계로 돌아가서 TMP를 먼저 임포트하세요.

---

## 4. 게임 실행

1. Unity 창 상단 중앙의 **▶ Play 버튼** 클릭
2. 게임이 시작됨:
   - BootScene → 자동으로 MainVillageScene으로 전환 (1초 이내)
   - 화면 상단에 자원 HUD (도토리 / 신목재) 표시
   - 화면 중앙에 시설 버튼 2개 (도토리밭 / 신나무숲)
   - 화면 하단에 빨간 "윷놀이 시작" 버튼
3. **확인할 것:**
   - 자원이 자동으로 늘어나는가? (처음엔 0이지만 시설 업그레이드 후 자동 누적)
   - 시설 버튼 클릭 → 자원이 충분하면 레벨업 → 생산 속도 증가
   - 윷놀이 버튼 → MiniGameScene 진입 → 윷 던지기 탭 → 도/개/걸/윷/모 결과 → 1바퀴 완주 시 식량 +100 → 마을 복귀
4. **▶ Play 버튼을 다시 누르면** 게임이 정지하고 에디터 모드로 돌아옴

---

## 5. 결과 확인 경로 비교

| 경로 | 소요 시간 | 용도 |
|------|----------|------|
| **Unity Editor Play** | 즉시 (수 초) | 개발 중 가장 빠른 iteration |
| **WebGL 빌드** | 5~15분 | 브라우저에서 확인 / URL 공유 |
| **Android APK** | 10~20분 | 실기기 체감 / 1차 테스터에 sideload |

---

## 6. WebGL 빌드 (브라우저에서 확인)

1. **File → Build Settings**
2. **Platform** 목록에서 **WebGL** 선택 → **Switch Platform** 클릭 (5~10분)
3. **Build And Run** 클릭 → 빌드 폴더 선택 (예: `pocs/solbaram-poc/Builds/WebGL/`)
4. 빌드 완료 시 자동으로 기본 브라우저에서 게임이 열림

---

## 7. Android APK 빌드 (실기기 체감)

### 7.1 빌드
1. **File → Build Settings**
2. **Platform** 목록에서 **Android** 선택 → **Switch Platform** 클릭
3. **Build** 클릭 → APK 파일 저장 위치 지정 (예: `Builds/Android/solbaram.apk`)
4. 빌드 5~15분 소요

### 7.2 폰에 설치 (sideload)
**방법 A — 파일 직접 이동 (가장 쉬움)**
1. 폰을 USB로 Mac에 연결 → "파일 전송" 모드 선택
2. APK 파일을 폰의 Download 폴더로 복사
3. 폰의 파일 관리자에서 APK 탭 → "출처를 알 수 없는 앱 설치" 허용 → 설치

**방법 B — adb 사용 (개발자용)**
1. 폰: 설정 → 휴대전화 정보 → 빌드번호 7번 탭 → 개발자 옵션 활성화
2. 개발자 옵션 → USB 디버깅 ON
3. 터미널: `adb install /path/to/solbaram.apk` (Unity가 설치한 adb 경로: `~/Library/Android/sdk/platform-tools/adb`)

---

## 8. 자주 발생하는 문제

### "솔바람골 메뉴가 안 보여요"
- Unity가 스크립트를 컴파일 중일 수 있음. 우측 하단 작업 표시줄이 사라질 때까지 대기 (1~2분)
- Console 창(Window → General → Console)에 빨간 에러가 있으면 컴파일 실패. 에러 메시지 확인.

### "TMP 리소스 없음 팝업이 떠요"
- 2단계로 돌아가서 **Window → TextMeshPro → Import TMP Essential Resources** 실행

### "Play 눌러도 화면이 검정색이에요"
- BootScene이 열려있는지 확인 (Project 창에서 `Assets/_Game/Scenes/BootScene.unity` 더블클릭)
- Hierarchy 창에 `GameManagers` 객체가 있는지 확인

### "Console에 빨간 에러가 떠요"
- 에러 메시지를 그대로 복사해서 알려주시면 됩니다.

---

## 9. 다음 작업 (PoC 검증 후)

1. **사용자 테스트** — 5~10명에게 PoC 빌드 전달, GDD 8.1의 8개 검증 항목 측정
2. **GDD v0 → v1** — 측정 결과로 미확정 항목 결정 (`docs/design/02-gdd-v0.md` 메모 섹션 참조)
3. **아트 디렉션** — Phase 3 진입, placeholder 색상 블록 → SD 캐릭터 스프라이트 교체
4. **미니게임 추가** — 윷놀이 외 4종(제기차기·떡 만들기·강강술래·씨름) 순차 구현

---

## 메모

### PoC 한계 (의도적 제약)
- 캐릭터·건물 아트: 단색 사각형 (placeholder)
- 미니게임: 윷놀이 1종만
- 네트워크·서버: 없음 (완전 오프라인)
- 광고·결제: 없음
- 다국어: 한국어만

### 본 빌드 시 재검토 항목
- Editor 자동 셋업 스크립트(`SolbaramSetup.cs`)는 PoC 전용. 본 빌드에서는 정식 Prefab + 씬 파일로 교체
- 매니저 싱글턴 패턴 → DI 컨테이너(Zenject/VContainer)로 교체
- JSON 로컬 저장 → 서버 클라우드 저장 + 위변조 방지
- TMP_Text 한국어 폰트: 기본 Liberation Sans Fallback. 본 빌드 전에 NotoSansKR로 교체
- Android Keystore 등록 (Play Console 업로드용)
- Firebase Analytics + Crashlytics 연동
