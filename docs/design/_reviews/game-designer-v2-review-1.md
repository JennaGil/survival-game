# game-designer v2 Review 1 — 2026-04-26 (장르 재정의 후 첫 라운드)

## 검토 결과: 🔁 Rework (경미)

> 4축 보강 원칙은 모두 통과. 단 `01-requirements.md` 의 **2.3 오프라인 기능 (NF-OF-01·02)** 가 v0 의 자원·건설 시스템 잔재로 남아 새 장르와 직접 모순. 부분 수정 1건만 처리하면 Approve 전환. 다음 단계 (character-ux-designer) 차단 사유는 아니지만, 요구사항 ↔ GDD cross-cut 일관성을 위해 같은 라운드에서 정리.

---

## v2 보강 원칙 4축 처리 상태

### 1. Fun-first 1차 필터: ✅
- `02a-poc-gdd.md` 1.1 / 1.2 / 2.2 / 3 / 4.3 / 5 / 6 모든 design 결정에 "Fun audit: ✅ + 1줄 근거" 형태로 답변 존재
- `tteok-pounding.md` 5절 Fun audit 가 (a)~(e) 5개 근거 + 잠재 위험 2건까지 명시 — 4축 중 가장 충실
- `02b-full-gdd-backlog.md` 는 한 줄 backlog 성격이라 Fun audit 면제 (game-designer 가이드와 정합)

### 2. Less is more (분량 cap): ✅
| 파일 | 실제 줄 수 | cap | 상태 |
|------|----------|-----|------|
| `02a-poc-gdd.md` | 185 | 200~400 | ✅ (cap 하단 안. 오히려 thin 으로 양호) |
| `02b-full-gdd-backlog.md` | 79 | ~100 | ✅ |
| `04-minigames/tteok-pounding.md` | 92 | 80~150 | ✅ |
| `01-requirements.md` | 185 | (해당 없음 — 부분 갱신) | — |

- `02b` 모든 항목 한 줄 원칙 준수. 9장 미해결 거리 4개 항목도 한 줄씩 ✅
- v0 (실패 사례) 의 spec heavy 패턴 — 2장에서 3장으로 펼친 자원·시설·영웅·시즌 카탈로그 — 가 이번 v1 에선 완전히 사라짐

### 3. Turn-by-turn simulation: ✅
- `tteok-pounding.md` 3절에 `0~5s` / `5~12s` / `12~20s` / `20~30s` / `30~90s` 5개 구간으로 plays through
- 입력 → 피드백 → 결과 묘사가 각 구간에 포함 (탭 → "쿵!" SFX → 떡쇠 표정 → 진행도 변화)
- 한국 정서 (도깨비 방울소리, 장구 SFX, 까치 NPC) 가 시뮬에서도 명시 — USP 신호 작동 확인
- 시뮬 자체에서 "재미없네" 직감 trigger 되는 구간 없음. 박자 단조로움 위험은 5절 잠재 위험으로 self-flag

### 4. 3 pillar 정량: ✅
- `02a` 1.1 / 2.2 / 3 / 4.3 모든 주요 spec 옆 (●●●/●●/●) 표기
- `tteok-pounding.md` 6절에 pillar별 강도 + 근거 표 단독 섹션 존재
- `02a` 7장 메모에 평균 ●● 선언 + "방치형 성장 약화는 owner 명시 승인" cross-link — owner 직관 1차 필터 원칙과 정합
- `02b` 는 backlog 성격이라 pillar 정량 면제 (가이드와 정합)

---

## 파일별 상세

### `02a-poc-gdd.md` — ✅
- **강점**:
  - 1.1 한 줄 정의가 Stage A 입력과 정확 일치 ("솔바람골 / 도깨비 친구들 / 작은 미션 / 캐주얼 미니게임 컬렉션")
  - 1.2 1분 fun loop 표가 0~10s / 10~30s / 30~60s 3구간으로 친절. "유쾌함 + 성취감" 정서 명시
  - 2.3 v0 와의 차이 비교표가 회피 패턴을 명문화 — 회귀 방지 장치로 우수
  - 5장 레퍼런스 비교표가 마리오 파티 / 카카오프렌즈 / Cooking Mama 3개 + 우리 좌표 한 행 = 가이드 100% 준수
  - 6장 검증 항목 V-01~V-06 가 PoC 실측 가능 (만족도 / 도달률 / 세션 길이 / charm / 입력 / 재플레이)
  - 7장 trade-off 4건 + Fun audit 자기검사 + 후속 검토 거리 (a)(b)(c) — 의사결정 추적성 확보
- **보완 (Approve 후에 자율 반영)**:
  - 3장 캐릭터 cast 표가 character-ux-designer 인풋으로 **충분**. 떡쇠 표정 4종 (기대/만족/실망/대만족) 명시 + 까치는 옵션 보조 — 다음 단계 차단 사유 없음
  - (선택) 3장에 "외형 placeholder = SD chibi" 외에 색조·실루엣 1줄 가이드 있으면 character-ux-designer 가 더 빠름. 본 라운드 필수 아님

### `02b-full-gdd-backlog.md` — ✅
- **강점**:
  - 9개 미니게임 후보가 모두 한국 신화 모티브 (도깨비/호랑이/까치/구미호/별자리/도깨비불/떡국). USP 일관성 ✅
  - **윷놀이 항목 0건** — v0 에서 솔로 재미없다고 판정된 패턴 회피 검증 ✅
  - 영웅 시스템(3장) 이 "도입 여부 미정 + 도입 시 P2W 금지" 한 문단으로 요약됐고, BM-VIP_BLACKLIST 와 cross-cut 일관 ✅
  - 시즌 4종이 한국 명절 (설/단오/추석/동지) 로 정렬 — `01-requirements` LO-01 과 일치
  - 9장 미해결 거리에 PoC `MINI_TTEOK` V-06 (재플레이 의향) 결과로 메타 깊이 결정한다는 cross-cut 명시 — 의사결정 흐름 추적 가능
- **보완**: 없음

### `04-minigames/tteok-pounding.md` — ✅
- **강점**:
  - 1절 한 줄 컨셉이 "한 탭 / 한 박자 / 한 보상" 으로 USP·Less-is-more·One-tap 3원칙 압축 표현
  - 2절 입력 메커닉이 박자 zone 폭 (0.2초 Perfect / 0.4초 Good) 까지 구체화 — PoC 빌드 직진 가능
  - 3절 turn-by-turn 30초 plays through 가 4축 중 가장 모범적 — `5~12s` 구간 "링이 적정 zone 진입 → 첫 탭 → 화면 흔들림 + 쿵 SFX + 진행도 0→12%" 까지 캐릭터·SFX·시각 단위로 묘사
  - 4절 성공 기준 6항목이 모두 정량 (≥4/5, ≤3회, ≥70%) — V-01~V-06 와 매핑 가능
  - 5절 Fun audit 근거 (a)~(e) + 잠재 위험 2건 + 튜닝 방안까지 명시 — Phase 4 (Development) 인계 시 디자이너 의도 보존
  - 6절 pillar 정렬 표 + 평균 ●● 자기 선언 — Less-is-more 원칙과 owner 명시 승인 cross-link
- **보완**: 없음

### `01-requirements.md` — 🔁 Rework (1건)

- **강점**:
  - 1.1 (F-CL) 6항목이 자원·시설·영웅 4축 루프 삭제하고 마을 메뉴→미니게임→결과→복귀 1축 wrapper 로 전환 — 장르 재정의 정확 반영
  - 1.2 (F-IP) 의도적 약화 표기 + "본 게임에서 도감/시즌 패스/일일 미션 light 도입 검토" cross-cut to `02b` 5장 — 의사결정 추적성 ✅
  - 1.3 (F-MG) F-MG-01~10 이 PoC 1종 + Stage C 백로그 1순위 + 1판 1~2분 + One-tap + 표정 4종 + 솔로 80% 모두 일관
  - 4장 BM 단순화 (BM-04: P2W 구조적 불가능 / BM-05: 가챠 금지) — 사용자 명시 product 요구사항과 정합
  - 메모 섹션이 "Rev 2026-04-26 장르 재정의 반영" 으로 변경 이력 추적 우수
- **결함 (Rework 1건)**:
  - **2.3 오프라인 기능 NF-OF-01 / NF-OF-02 가 v0 잔재**:
    - `NF-OF-01: 코어 루프 자원 누적: 완전 오프라인에서도 타임스탬프 기반으로 복귀 시 정산` — **자원 시스템이 부재**한 새 장르와 직접 모순. 1.2 F-IP 와 BM-04 ("자원·시설·영웅 시스템 자체 부재") 모두 위배
    - `NF-OF-02: 건설·연구 큐 진행: 오프라인 중에도 완료` — **건설/연구 큐가 부재**. 1.1 F-CL-01 ("자원·시설·영웅 트리 없음") 위배
  - **수정 지시**:
    - NF-OF-01 → "자동 자원 누적 시스템 부재로 오프라인 정산 대상 없음. 본 게임에서 light 메타 (도감·시즌 패스) 도입 시 정산 정책 재정의" `[Phase 5 LiveOps 후 결정]`
    - NF-OF-02 → "건설·연구 큐 시스템 부재. 본 항목 폐기 또는 backlog 이관" `[해당 없음]`
    - NF-OF-03 그대로 유지 (미니게임 온라인 필수 — 새 장르와 정합)
    - 메모 섹션에 "Rev 2026-04-26: NF-OF 잔재 항목 정리" 1줄 추가 권장

---

## Rework 지시 (요약)

`01-requirements.md` **2.3 오프라인 기능** 섹션만 수정:
- NF-OF-01 / NF-OF-02 의 자원·건설 큐 전제 삭제
- NF-OF-03 (미니게임 온라인 필수) 유지
- NF-OF-04 (계정 복원) 유지
- 메모 섹션에 잔재 정리 사실 1줄 추가

**예상 수정 분량**: 4~6줄. 5분 내 처리 가능.

---

## Cross-cut 일관성 점검 (보너스)

- `02a` 1.1 한 줄 정의 ↔ `01-requirements` F-CL-01 ↔ `02b` 5장 메타 ↔ `tteok-pounding` 1절 컨셉: **일치 ✅**
- `02a` 1.2 1분 fun loop ↔ `tteok-pounding` 3절 turn-by-turn: **일치 ✅** (둘 다 0~30초에 첫 탭→첫 피드백→첫 콤보 도달)
- `02a` 3장 캐릭터 cast (떡쇠 / 어르신 / 까치) ↔ `tteok-pounding` 3절 NPC 등장 (떡쇠 / 까치): **일치 ✅** — 어르신은 옵션이라 tteok 시뮬에 부재 정합
- `02a` 6장 V-01~V-06 ↔ `01-requirements` F-MG-07 ↔ `tteok-pounding` 4절 성공 기준: **일치 ✅**
- `02b` 시즌 4종 ↔ `01-requirements` LO-01: **일치 ✅** (설/단오/추석/동지)
- `01-requirements` BM-04 (P2W 구조적 불가능) ↔ `02b` 6장 BM_VIP_BLACKLIST: **일치 ✅**

---

## 다음 단계 (character-ux-designer) 차단 여부

- **차단 X**. `02a` 3장에서 PoC 캐릭터 cast 가 명확:
  - `CHAR_DOKKAEBI_TTEOK` (떡쇠) — **필수**, 표정 4종 (기대/만족/실망/대만족), 의성어 ("어이쌰!", "와!"), SFX 채널 명시
  - `CHAR_MAGPIE_HELPER` (까치) — 옵션, 박자 비주얼 시그널 (날개 깜빡임)
  - `CHAR_VILLAGE_NARRATOR` (솔바람골 어르신) — 옵션, 튜토리얼 검증용
- character-ux-designer 가 떡쇠를 1순위로, 까치·어르신을 2~3순위로 작업하면 됨
- `01-requirements.md` 2.3 잔재 수정은 character-ux-designer 작업과 무관 (오프라인 정책은 캐릭터/UX 영역 아님). **병행 가능**

---

## 후속 액션

- `01-requirements.md` 2.3 NF-OF 섹션 부분 수정 후 본 review 의 "검토 결과" 를 ✅ Approve 로 갱신 (review-2 불필요. 같은 파일에서 재검토 cycle close)
- character-ux-designer 작업은 본 Rework 와 병행 진행 가능 — 4축 보강 원칙은 모두 통과했고, 잔재 수정은 캐릭터 영역에 영향 없음
- Approve 확정 후 메인 세션이 README 인덱스 일괄 갱신

---

## Rework Round 1 후속 검토 (2026-04-26)

NF-OF-01·02 수정 결과: ✅ Close

수정 내용 확인:
- **NF-OF-01**: "미니게임 컬렉션 메뉴 + 진행 데이터(점수·완료 미니게임 목록·캐릭터 호감도): 완전 오프라인 동작. 자원·건설 시스템 부재 (장르 재정의 v1) — 본 게임 light 메타 도입 시 재정의" → 자원 누적·건설 큐 전제 표현 제거 ✅. "자원·건설 시스템 부재" 는 negation 명시 (장르 재정의 신호) 로 잔재 아님. 새 장르 정합: 진행 데이터 3종 (점수 / 완료 목록 / 호감도) 이 미니게임 컬렉션 핵심과 일치 ✅
- **NF-OF-02**: "(보류) 본 게임 light 메타 (마을 visual 진척·일일 도전 등) 도입 결정 후 오프라인 정산 spec 재작성. PoC v1 단계는 미니게임별 점수 누적만" → 건설·연구 큐 표현 폐기 ✅. light 메타 이월 명확 (`[Phase 3 UX 후 결정]` 게이트 + PoC v1 범위 한정) ✅
- **NF-OF-03·04**: 변경 없음. NF-OF-03 (미니게임 온라인 필수), NF-OF-04 (계정 복원 가능) 그대로 유지 ✅

Cross-cut 정합 재확인:
- NF-OF-01 ↔ `02a-poc-gdd.md` 1.1 (마을 메뉴→미니게임→결과 1축 wrapper) ↔ `01-requirements` F-CL-01 (자원·시설·영웅 트리 없음): 일치 ✅
- NF-OF-02 ↔ `02b-full-gdd-backlog.md` 5장 (메타 깊이 PoC V-06 결과로 결정): 일치 ✅ — light 메타 의사결정 게이트 추적 가능

최종 판정: ✅ Approve

> game-designer v2 산출물 4종 (`01-requirements.md` / `02a-poc-gdd.md` / `02b-full-gdd-backlog.md` / `04-minigames/tteok-pounding.md`) 전부 Approve close. 메인 세션이 README 인덱스에서 ✅ 표기, character-ux-designer 병렬 작업 결과 합류 시점에 cross-cut 재검토 1회만 추가 진행.
