# character-ux-designer Review 1 — 2026-04-26 (첫 라운드)

> 검토자: project-lead
> 검토 대상: `docs/design/03-character-ux/` 4종 (`dokkaebi-personality.md` / `ux-motif.md` / `ai-image-prompts.md` / `free-asset-recommendations.md`)
> 컨텍스트: character-ux-designer 신규 에이전트 첫 산출물. 다음 단계는 prototype-builder (떡 만들기 PoC + 떡쇠 통합).

---

## 검토 결과: ✅ **Approve** (보완 거리 2건 — non-blocking, prototype-builder 진행 가능)

핵심 사유: 4축 (charm / 톤 / 실행 가능성 / PoC 정합) 모두 통과. 색 hex·SFX·대사·표정 4종이 02a / tteok-pounding 1page 와 1:1 매칭. AI prompt 7개가 Positive + Negative + Output ratio 3블록 표준 형식, Flutter 코드 토큰·인터랙션 spec 까지 포함되어 prototype-builder 가 즉시 빌드 시작 가능. 식별자 alias 처리 안내 등 일부 보완 거리는 후속 라운드 또는 prototype-builder 가 수용 가능한 수준이라 Rework 까지 회귀시키지 않음.

---

## character-ux 4축 처리 상태

### 1. Character charm — ✅
- 떡쇠 외형 시그니처 ("둥근 mint 실루엣 + 큰 눈 + 분홍 blush + 작은 뿔 1개 + 한복 조끼") 가 카카오프렌즈 (라이언) + 한국 USP 시그니처를 한 캐릭터에 동시 주입. "사용자가 보자마자 미소" 기준 통과
- 표정 4종 (`EXPR_IDLE` / `EXPR_FOCUS` / `EXPR_WIN` / `EXPR_LOSE`) 모두 (a) 묘사 / (b) 미세 애니메이션 / (c) 매칭 대사 / (d) SFX 톤 4축 완비
- Lose 표정 톤 원칙 ("실망 ≠ 슬픔, 다시 한 번 가보자 격려 톤") 명시 — 전연령 정렬 강함
- 까치 보조 캐릭터 외형 일관성 (떡쇠와 동일 눈 스타일) 으로 cast 통일감 확보

### 2. 단순귀엽심플 톤 — ✅
- 다크 fantasy / 빨강 dominant / sharp gradient / 사실 묘사 모두 negative prompt 와 ux-motif `## 5 금지 톤` 양쪽에서 명시 차단
- 색 5종 모두 cream·pine·gold·peach·warm-ink 의 따뜻한 mid-tone — 전연령 친화 검증
- 다크 모드 미지원 명시 = 톤 일관성 의도적 결정. owner "단순귀엽심플" 요구사항 정렬

### 3. 1인 개발자 실행 가능성 — ✅
- AI prompt 7종 모두 "Positive / Negative / Output ratio" 3블록 자기완결. MJ niji v6 / SD / DALL-E 3 도구별 사용법 차이 명시
- 일관성 risk (4표정 캐릭터 동일성) 에 대해 seed 고정 + same prompt skeleton + 후순위 LoRA 학습 옵션까지 mitigation 단계 명시
- **3중 안전망**: AI 이미지 → itch.io chibi + 색 변환 → 순수 SVG 도형 placeholder. 그림 0% 사용자도 30분 안에 PoC 떡쇠 확보 가능
- ux-motif.md 가 Flutter `theme.dart` 코드 토큰 + `InkWell` / `TweenAnimationBuilder` / `PageRouteBuilder` 스니펫까지 제공 → prototype-builder 가 read 후 즉시 옮겨쓸 수 있는 수준

### 4. PoC scope 정합 — ✅
- 02a cast 3종 (떡쇠 필수 / 까치 옵션 / 어르신 옵션) 정확히 매칭. 본 게임 backlog 캐릭터 (호돌·두꺼 등) 는 등장 X
- 떡쇠 표정 4종이 tteok-pounding 1page 의 0~30초 시뮬레이션 액션 (대기·집중·완성·실패) 과 1:1
- 어르신은 PoC 등장 미정 사실을 명시하고 1단락 spec 만 — 누수 없음

---

## 파일별 상세

### `dokkaebi-personality.md`
- **잘된 점**:
  - 외형 시그니처 9개 항목 (비율·피부색·뿔·눈·볼·복장·소품·머리) 모두 visualization 가능한 구체 단어. "추상어 금지" 원칙 100% 준수
  - 표정 4종 표 형식 — 묘사·애니메이션·대사·SFX 4축이 한 행에 모여 있어 prototype-builder 의 spec 읽기 부담 최소
  - Trade-off 메모 (피부색 mint 결정 근거 / 뿔 1개 결정 근거 / 까치 색 dark navy 결정 근거) 가 후속 의사결정 추적 가능
- **지적 사항**:
  - (보완) 02a 의 식별자 (`CHAR_DOKKAEBI_TTEOK` / `CHAR_MAGPIE_HELPER` / `CHAR_VILLAGE_NARRATOR`) 를 본 spec 이 (`CHAR_DOKKAEBI_TTEOKSWE` / `CHAR_KKACHI` / `CHAR_ELDER`) 로 변경. personality.md 안에 alias 표기는 있으나 **양방향 매핑표** 가 없어 02a 를 정답으로 보는 사용자가 검색 시 miss 가능. 후속 라운드에서 02a 를 02 spec 표에 alias 칼럼 추가하거나, 본 문서 상단에 "02a alias → 본 spec 표준 ID" 표로 정리 권장 (non-blocking)
  - (보완) tteok-pounding.md 시뮬레이션의 떡쇠 표정 전이 (Idle → Focus → 만족 → 대만족) 의 "대만족" 이 본 spec 의 `EXPR_WIN` 안에 통합되었는데, "Perfect 비율" 분기 표시는 02a 4.4·`MINI_TTEOK` spec 5장 / 본 spec 1.5절에만 흩어져 있음. prototype-builder 가 "WIN 표정 1종으로 만족·대만족 분기를 어떻게 줄 것인가" 를 직접 결정하게 됨. 후속에서 `EXPR_WIN` 행에 "Perfect 비율 ≥ 80% 시 sparkle 강도 ↑ + 대사 변경" 같은 분기 spec 1줄 추가 권장 (non-blocking)

### `ux-motif.md`
- **잘된 점**:
  - 5색 hex + 보조 토큰 3종 (mint / hanbok navy / dokkaebi fire) 분리 — primary palette 와 캐릭터 family 색을 구조적으로 분리한 점 명확
  - WCAG AA 대비비 (textInk on bgCream ≈ 11:1) 직접 검증한 메모 — 노년 사용자 가독성까지 고려
  - 마이크로 인터랙션 3종이 모두 `Curves.elasticOut`, `Duration(milliseconds: 300)` 같은 Flutter 코드 단위로 spec → prototype-builder 가 그대로 옮길 수 있음
  - `theme.dart` cheatsheet 가 paste-ready 형태로 마지막에 정리됨. read once → copy 가능
- **지적 사항**:
  - (보완) 인터랙션 동시 트리거 우선순위 (`ripple < reward pop < screen fade`) 는 명시되어 있으나 충돌 시 "작은 인터랙션 즉시 cancel vs 후순위로 queue" 처리 정책이 빠져 있음. PoC 수준에서는 큰 문제 아니나 prototype-builder 가 임의 결정 가능 (non-blocking)

### `ai-image-prompts.md`
- **잘된 점**:
  - prompt 7종 모두 Positive / Negative / Output ratio 3블록 자기완결. 변수 치환 없이 그대로 복붙 가능
  - "DALL-E 3 는 Negative prompt 미지원" 같은 도구별 차이까지 0절 사용 가이드에 명시
  - seed 고정 + 같은 skeleton 재사용 가이드로 4표정 일관성 risk mitigation 명시
  - 색 hex (`#8FD9B6`, `#3A6EA5`, `#FFD96B`, `#A0703B`) 가 personality.md 와 100% 일치. cross-cut OK
  - 5단계 워크플로 (생성 → 배경 제거 → 일관성 검증 → import → swap) + 6절 iteration 팁이 prompt 1차 실패 시 fallback 까지 제공
- **지적 사항**:
  - (사소) 까치 표정 2종 중 `EXPR_CHEER` (환호) prompt 가 빠짐. 2.1 절은 `EXPR_IDLE_BLINK` 만 작성. 까치는 PoC "옵션" 이라 critical 은 아니지만 personality.md 2.4절은 표정 2종 spec 했으므로 누락이 의도된 것인지 누락된 것인지 모호. 후속 라운드 또는 prototype-builder 가 까치 환호를 켤 시 prompt 추가 (non-blocking — IDLE_BLINK 만으로 미니게임 박자 cue 보조 역할은 충분)

### `free-asset-recommendations.md`
- **잘된 점**:
  - 라이선스 1줄 가이드 (CC0 / CC-BY / CC-BY-SA / CC-BY-NC / OFL) 와 "PoC vs 정식 출시" 사용 분리 원칙 명확
  - SVG 도형 placeholder (1.3절) 가 실제 동작하는 SVG 코드. 색 토큰까지 personality.md 와 동기화 (mint `#8FD9B6` / navy `#3A6EA5` / gold `#FFD96B` / peach `#E89A8A` / ink `#2A2630`). 1인 개발자가 30분 안에 떡쇠 placeholder 확보 가능
  - 우선순위 표 (1순위 AI / 2순위 itch + 색 변환 / 3순위 SVG / 4순위 외주) 로 시간·예산별 의사결정 즉시 가능
  - SFX 7종 검색어 매핑이 ux-motif SFX 카탈로그와 1:1 — Freesound / Zapsplat 검색 단계 0
- **지적 사항**:
  - (사소) 1.2 절에서 "본 에이전트는 실시간 검색 권한 없음" 메타 노출 — 사용자에게는 약간 거슬릴 수 있으나 솔직성·재현성 측면에서는 유용. 정리 시 "검색은 사용자 직접 수행" 으로 톤 통일 권장 (non-blocking)
  - (보완) 공공누리 라이선스 4유형 분류는 메모에만 있고 본문 4.1 절은 "공공누리 1유형" 만 언급. 4유형 변별 표가 본문에 들어가면 사용 시 실수 방지 (non-blocking)

---

## 일반 기준 (5~10번 축) 처리 상태

| # | 기준 | 결과 | 근거 |
|---|------|------|------|
| 5 | 02a 미니게임과 1:1 매칭 | ✅ | 떡쇠 4표정 IDLE/FOCUS/WIN/LOSE ↔ tteok-pounding 0~30초 시뮬 액션 (대기·집중·완성·실패) 1:1. 대사 "어이쌰! 같이 떡 만들어볼까?" / "오! 잘하네!" / "어..? 다음 박자!" 모두 02a, tteok-pounding spec 과 일치 |
| 6 | AI prompt 표준 형식 준수 | ✅ | 7개 prompt 전부 Positive + Negative + Output ratio 3블록. character-ux-designer.md spec (line 84~93) 의 표준 100% 준수 |
| 7 | UX 톤의 구체성 | ✅ | 색 hex + 폰트 라이선스 (Pretendard SIL OFL) + 인터랙션 Flutter 코드 + SFX ID + dB 레벨까지 모두 spec. prototype-builder 가 임의 결정할 거리가 거의 없음 |
| 8 | 표정 묘사 구체성 | ✅ | "둥근 볼·작은 뿔·웃음 주름" 수준 모두 통과. "초승달 모양 눈", "ㅅ 자 입", "오~ 모양 입" 등 visualization 가능한 단어. 추상어 ("귀엽다") 발견 0건 |
| 9 | 레퍼런스 정렬 | ✅ | 마리오 파티 (vivid 보상 gold sparkle) + 카카오프렌즈 (둥근 mint 실루엣 + 큰 눈 + blush) + Cooking Mama (표정 4종 보상 채널) + 한국 도깨비 시그니처 (작은 뿔 + 한복 조끼 + 짚신) 4축 교집합이 떡쇠 외형에 명시 반영 |
| 10 | Cross-cut 일관성 | ⚠️ Mostly OK (보완 1건) | 색 hex 100% 동기화 ✅. 식별자만 02a 와 03 사이 변경 (alias 명시는 됨) — 후속 라운드 또는 메인 세션이 02a 표 갱신 시 정렬 |

---

## Cross-cut 일관성 점검

### 식별자 통일성
- 떡쇠: 02a `CHAR_DOKKAEBI_TTEOK` → 03 `CHAR_DOKKAEBI_TTEOKSWE` (alias 명시 됨)
- 까치: 02a `CHAR_MAGPIE_HELPER` → 03 `CHAR_KKACHI` (alias 명시 됨)
- 어르신: 02a `CHAR_VILLAGE_NARRATOR` → 03 `CHAR_ELDER` (alias 명시 됨)
- **판정**: 03 산출물 자체는 alias 처리 OK. 그러나 prototype-builder 가 02a 를 reference 로 잡고 search 할 경우 miss 가능 — **메인 세션이 02a 표에 alias 칼럼 1줄 추가하는 후속 작업 권장**. character-ux-designer 에게 다시 돌리지 않음 (이미 alias 명시했고, 02a 수정은 game-designer 영역)

### 색 hex 동기화 — ✅ 완전 일치
| 색 | personality.md | ux-motif.md | ai-image-prompts.md | free-asset (SVG) |
|----|---------------|-------------|--------------------|------------------|
| mint (떡쇠 피부) | `#8FD9B6` | `#8FD9B6` (DOKKAEBI_MINT) | `#8FD9B6` | `#8FD9B6` |
| navy (한복) | `#3A6EA5` | `#3A6EA5` (HANBOK_NAVY) | `#3A6EA5` | `#3A6EA5` |
| gold (강조) | `#FFD96B` | `#FFD96B` (ACCENT_GOLD) | `#FFD96B` | `#FFD96B` |
| brown (떡 메) | `#A0703B` | (보조 미명시) | `#A0703B` | (해당 없음) |
| peach (실패) | (해당 없음) | `#E89A8A` (FAIL_PEACH) | `#E89A8A` | `#E89A8A` |
| ink (텍스트) | (해당 없음) | `#2A2630` (TEXT_INK) | (해당 없음) | `#2A2630` |
| cream (배경) | (해당 없음) | `#F5E6C8` (BG_CREAM) | `#F5E6C8` | (해당 없음) |
| dokkaebi-fire | (해당 없음) | `#9DD6FF` (DOKKAEBI_FIRE) | `#9DD6FF` (3.1, 4.1 절 prompt 안 사용) | (해당 없음) |
| 까치 검정 | `#1F1F2A` | (보조 미명시) | `#1F1F2A` | (해당 없음) |
| 까치 흰 | `#F8F4E6` | (보조 미명시) | `#F8F4E6` | (해당 없음) |
| 까치 부리 | `#F2A33D` | (보조 미명시) | `#F2A33D` | (해당 없음) |

→ 4개 파일 모두 동일 hex. 충돌 0건.

### 표정 ID 통일성 — ✅
- personality.md 표정 4종 ID = `EXPR_IDLE` / `EXPR_FOCUS` / `EXPR_WIN` / `EXPR_LOSE`
- ai-image-prompts.md 4종 prompt 헤딩 = 동일 ID 사용
- ux-motif SFX 카탈로그 매핑 = `SFX_DOKKAEBI_BELL` (Idle/Win), `SFX_TTEOK_KUNG` (Win), `SFX_FAIL_AIGO` (Lose) — 표정 ID 와 SFX ID 분리되어 있어 prototype-builder 가 매핑 표를 직접 만들어야 함. 단, personality.md 1.4 절 표에 SFX 가 표정 행마다 명시되어 있으므로 추적 가능

### 대사·SFX 동기화 — ✅
- "어이쌰! 같이 떡 만들어볼까?" → 02a + tteok-pounding + 03 personality 모두 동일
- "오! 잘하네!" → tteok-pounding + 03 동일
- 도깨비 방울 짤랑·"쿵!"·장구 "둥…" → 02a + tteok-pounding + 03 동일

---

## 후속 액션

### 메인 세션 처리 (Rework 아님 — 후속 보완 거리)
1. **02a 캐릭터 cast 표 (3장)** 의 식별자 칼럼에 03 표준 ID 를 alias 로 추가하거나, 02a 를 03 표준으로 정렬 — game-designer 또는 메인 세션이 일괄 처리
2. README 인덱스 (`docs/design/README.md` 가 있다면) 03 character-ux 섹션 ✅ 로 갱신
3. prototype-builder 호출 시 본 검토 로그 link + "식별자는 03 표준 (`CHAR_DOKKAEBI_TTEOKSWE` 등) 사용" 명시 입력 권장

### character-ux-designer 직접 후속 (PoC 진행 후 measurement-driven)
- V-04 (캐릭터 charm 인지율) 측정 결과에 따라 표정 6종 확장 / LoRA 학습 / 까치 환호 prompt 추가 결정
- 어르신 prompt 작성 시점 결정 (V-02 메타 이해도 측정 결과 의존)
- BGM 도입 시점 결정 (PoC 후)

### prototype-builder 가 즉시 사용 가능한 산출물 점검 — ✅
- 색 토큰 → `theme.dart` paste 가능 ✅
- 인터랙션 spec → Flutter 코드 스니펫 paste 가능 ✅
- 캐릭터 sprite → AI prompt 7개 복붙 또는 SVG placeholder 30분 ✅
- SFX → 검색어 매핑 7개 + 무료 사이트 4종 ✅
- 폰트 → Pretendard 다운로드 + pubspec.yaml 등록 워크플로 4단계 ✅
- 표정·대사 매핑 → personality.md 1.4 절 표 1개에 모두 모임 ✅

→ **prototype-builder 즉시 빌드 시작 가능** 판정.

---

## 메모 (검토 중 발견)

- **검토 인사이트**: character-ux-designer 의 1차 산출물이 game-designer v2 검토 후 만들어진 만큼 02a / tteok-pounding 의 캐릭터·SFX·대사 spec 을 거의 100% 흡수했다. 두 sub-agent 사이의 입력→출력 흐름이 정상 작동하는 첫 사례로 기록할 가치 있음
- **소요 거리**: 본 검토는 round 1 에서 ✅ 종료. round 2 회귀 없이 prototype-builder 진입 가능 — owner 의 max 3 iter 원칙 안에서 1회만 사용
- **prototype-builder 호출 시 입력**: (a) 03 산출물 4종 / (b) 02a-poc-gdd.md / (c) 04-minigames/tteok-pounding.md / (d) 본 검토 로그 / (e) 식별자 표준 = 03 (CHAR_DOKKAEBI_TTEOKSWE 등). 색 + 인터랙션 + 캐릭터 spec 모두 03 단일 출처
