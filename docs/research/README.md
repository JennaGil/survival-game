# Phase 1 — Research & Benchmarking

idle-survival-game 기획 의사결정의 근거가 될 1차 리서치 산출물 모음.

## 산출물 인덱스

| # | 파일 | 담당 에이전트 | 상태 |
|---|------|--------------|------|
| 01 | `01-market-overview.md` | `market-researcher` | ✅ |
| 02 | `02-competitor-map.md` | `competitor-mapper` | ✅ |
| 03 | `03-whiteout-deconstruction.md` | `whiteout-deconstructor` | ✅ |
| 04 | `04-user-sentiment.md` | `user-sentiment-analyst` | ✅ |
| 00 | `00-synthesis.md` | `project-lead` (통합) | ✅ |

상태 표기: ⏳ 미작성 / 🚧 작성중 / ✅ 완료

## 실행 방식

- 4개 에이전트는 **독립 병렬** 실행 (option A — 병렬 분담형)
- 4개 산출물이 모인 뒤, 통합본 `00-synthesis.md` 를 사람이 또는 별도 synthesizer 에이전트가 작성
- 각 산출물은 마지막 `## 메모` 섹션에 작업 중 발견한 후속 조사 거리·의사결정 후보를 즉시 기록

## 작성 규칙

- **언어**: 본문 한국어, 고유명사·코드네임 영어 원문
- **인용·수치**: 모두 출처 URL + 게시 연도 표기. 추정·불확실은 `(추정)` 명시
- **구조**: 각 섹션 5~10 bullet 이내, 결론·핵심부터
- **에이전트 정의 위치**: `.claude/agents/<agent-name>.md`

## 호출 방법

Claude Code 세션에서 Task tool 로 subagent 호출:

```
"Run market-researcher to draft 01-market-overview.md"
```

4개 병렬 호출:

```
"market-researcher, competitor-mapper, whiteout-deconstructor, user-sentiment-analyst 4개를 병렬로 실행"
```

## 검토 흐름 (project-lead)

각 sub-agent 의 산출물은 작성 완료 후 메인 에이전트 `project-lead` 의 검토를 받습니다.

1. worker (`market-researcher` 등) 가 산출물 작성·저장 → 메인 세션에 완료 보고
2. 메인 세션이 `project-lead` 호출 → 산출물을 읽고 ✅ Approve / 🔁 Rework 판정
3. Rework 시 worker 에게 지적사항만 전달 → 같은 파일 수정 → 재검토
4. Approve 시 `project-lead` 가 본 인덱스 상태를 ⏳ → ✅ 로 갱신
5. 4개 산출물 모두 ✅ → `project-lead` 가 `00-synthesis.md` 통합본 작성

검토 로그는 `_reviews/<파일명>-review-<n>.md` 에 누적됩니다 (재작업 추적용).

## 작업 원칙

산출 도중 알게 된 의사결정·할 일·새 가설은 작업 막판에 일괄 정리하지 말고 그때그때 해당 markdown 또는 본 README 에 기록합니다 (continuous documentation).
