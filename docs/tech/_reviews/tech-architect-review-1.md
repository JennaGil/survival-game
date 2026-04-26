# tech-architect Review 1 — 2026-04-26

## 검토 결과: ✅ Approve

---

## 파일별 상세

### 01-stack-decision.md

**강점**
- 평가 매트릭스가 정량(가중 합계) 기반으로 잘 정리되어 있음. 7개 기준·3개 후보·가중치가 모두 표에 명시됨
- Unity 선택 근거 4개 항목(학습 곡선·toolchain·Asset Store·PoC 속도) 각각 구체적 수치와 이유 제시
- **Android minSDK(API 24) / targetSDK(API 34) / IL2CPP / AAB** 가 표 형태로 명확히 명시됨 — 검토 기준 2 충족
- Unity 라이선스 논란(2023 Runtime Fee) 이력을 솔직히 기록하고 재확인 필요성을 메모에 남긴 점이 신뢰성 높음
- Personal 플랜 $200K 매출 한도 + Pro 업그레이드 시점을 명시해 실용적 지침 제공
- `## 메모` 섹션 존재하고 PoC 단계 제약(DOTS 미사용 등)과 **재검토 항목** 기록됨

**경미한 보완 의견 (Approve 에 영향 없음)**
- Godot 4 Vulkan Android 호환 이슈를 "2025 기준 일부 구형 Android 7.x 기기"로 서술하고 있으나, 이미 잘 알려진 한계이므로 현재 수준으로 충분
- iOS 확장 옵션 기준(가중치 5% → 0%)이 매트릭스에서 아예 제외됨 — 단 CLAUDE.md 에서 iOS 낮음으로 명시되어 있으므로 일관성 문제는 없음

---

### 02-architecture.md

**강점**
- 문서 최상단에 "PoC 수준 아키텍처이다. 완성 게임의 프로덕션 아키텍처가 아님" 을 명시해 독자 기대치를 명확히 설정
- 백엔드 개발자용 Unity 개념 비유표(Scene=URL 경로, MonoBehaviour=생성자+Update 등)가 실용적이고 정확함
- **ScriptableObject 기반 데이터 모델** 상세히 정의됨 — magic number 없이 config 파일로 분리 (검토 기준 4 충족). BuildingData, CharacterData, ResourceConfig 모두 코드 시그니처 포함
- 디렉토리 구조가 `Assets/_Game/` 언더스코어 네이밍으로 최상단 정렬되어 있고, Scenes/Prefabs/Sprites/Animations/Audio/Fonts 전체 구조가 명시됨
- 6개 매니저(Resource/Building/Character/MiniGame/Save/UI) 각각 역할·C# 시그니처·흐름 설명
- **PoC 한계 표** (7절) 가 항목별 "PoC 구현 vs 본 빌드 필요 사항" 으로 명확히 정리됨 — 검토 기준 6 충족
- 싱글턴 패턴 코드 예시(DontDestroyOnLoad)를 직접 제공해 첫 구현자가 복사해 바로 사용 가능
- `## 메모` 섹션에 **재검토 항목(DI 컨테이너·암호화·Addressables)** 명시됨

**경미한 보완 의견 (Approve 에 영향 없음)**
- `MiniGameManager.Instance.PrepareAndEnter("fishing_game")` 시그니처가 3-4절 `EnterMiniGame(string miniGameId)` 와 이름이 다름 — `PrepareAndEnter` vs `EnterMiniGame` 불일치. 본 빌드 시 통일 필요 (메모에 추가 권장)
- `ResourceConfig` 의 `ResourceTypeConfig[]` 가 `ResourceConfig.cs` 와 같은 파일에 중첩 정의되어 있는데, 파일 분리 여부는 본 빌드 시 결정해도 무방

---

### 03-poc-workflow.md

**강점**
- 0절 설치 체크리스트 → 1절 프로젝트 열기 → 2절 Play Mode → 3절 WebGL → 4절 Android APK 의 흐름이 논리적이고 완결적임
- **Editor Play Mode · WebGL · APK sideload 3경로 모두 포함** (검토 기준 5 충족). 각 경로별 "적합한 상황"까지 명시
- Domain Reload 비활성화 팁 처럼 숙련자가 놓치기 쉬운 속도 최적화를 명시함
- adb 경로(macOS 예시 `~/Library/Unity/Hub/...`)를 직접 제공해 실용적
- 방법 B(파일 직접 이동)를 adb 대안으로 제공한 것이 Android 입문자에게 친화적
- AI 이미지 프롬프트 예시(도깨비·마을 건물·배경 3종)가 USP(도깨비/요괴 마을)와 일관됨
- `## 메모` 섹션에 **PoC 한계 4개** 와 **본 빌드 재검토 항목 체크리스트** 명시됨 (검토 기준 6 충족)
- Play Console Internal Track 경로도 요약표(5절)에 포함 — 4개 경로 완비

**경미한 보완 의견 (Approve 에 영향 없음)**
- WebGL 빌드 시 모바일 Chrome vs Safari 차이를 메모에서 언급했는데, "안드로이드 Chrome 에서 확인 권장" 으로만 되어 있고 실제 iOS 미지원 사유(Safari WebGL 제한)는 2절 본문이 아닌 메모에서만 다룸 — 현재 수준으로 충분하나 2절 주의 박스에 한 줄 추가 권장
- 수익화·analytics Firebase 연동은 본 빌드 재검토 항목에 적절히 분류됨 (PoC 에 포함 안 해도 무방)

---

## 종합 평가

세 파일 모두 검토 기준 6개를 충족한다.

| 검토 기준 | 01 | 02 | 03 |
|----------|----|----|-----|
| 1. 스택 결정 근거 명확 + trade-off 기록 | ✅ | — | — |
| 2. Android 빌드 타겟 명시 (minSDK/targetSDK/IL2CPP) | ✅ | ✅ | ✅ |
| 3. 아키텍처 단순성 (PoC 수준, 과잉 설계 없음) | ✅ | ✅ | — |
| 4. ScriptableObject/config 분리 | — | ✅ | — |
| 5. PoC 워크플로우 완결성 (3경로 포함) | — | — | ✅ |
| 6. PoC 한계 기록 | ✅ | ✅ | ✅ |

지적 사항은 모두 "경미한 보완 의견" 수준이며 즉시 Rework 를 요구할 결함은 없다.  
특히 백엔드 개발자 기준 "Play 누르면 보임" 수준의 step-by-step 안내가 03 에서 충실히 구현된 점,  
ScriptableObject 기반 데이터 분리가 02 에서 완성도 있게 정의된 점,  
Android 빌드 타겟 전 항목이 01과 02 모두에서 명시된 점을 강점으로 평가한다.

## Rework 지시

해당 없음 (✅ Approve).
