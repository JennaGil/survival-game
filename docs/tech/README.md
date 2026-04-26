# Phase 2 — Tech Architecture

idle-survival-game 기술 스택·아키텍처·PoC 워크플로우 산출물 모음.

## 현재 스택

**Flutter 3.x + Dart 3.x + Provider + shared_preferences**

> 2026-04-26 Unity → Flutter 전환 (Agent autonomy 1차 기준).

## 현재 PoC

`pocs/solbaram-flutter/` — **Flutter PoC v2** (장르 재정의 후)
- 떡 만들기 미니게임 (박자 탭 게임, BPM 100~140 가속)
- 떡쇠 캐릭터 (4표정 enum + sprite/SVG fallback)
- 마을 화면 = 미니게임 메뉴 wrapper
- 점수·캐릭터 호감도 누적, shared_preferences 저장

실행: `cd pocs/solbaram-flutter && flutter pub get && flutter run -d chrome`

## 산출물 인덱스

| # | 파일 | 담당 에이전트 | 상태 |
|---|------|--------------|------|
| 01 | `01-stack-decision.md` | `tech-architect` | ✅ Flutter |
| 02 | `02-architecture.md` | `tech-architect` | ✅ Flutter |
| 03 | `03-poc-workflow.md` | `tech-architect` | ✅ Flutter |
| 04 | `poc-runbook.md` | `prototype-builder` v2 | ✅ 떡 만들기 + 떡쇠 |

상태 표기: ⏳ 미작성 / 🚧 작성중 / ✅ 완료

## 검토 로그 (`_reviews/`)

| 파일 | 라운드 | 결과 | 비고 |
|------|--------|------|------|
| `tech-architect-review-1.md` | round 1 | ✅ | Unity 기반 (폐기) |
| `tech-architect-review-2.md` | round 2 | ✅ | Flutter 전환 |
| `prototype-builder-review-1.md` | round 1 | ✅ | Flutter PoC v1 (자원·시설·윷놀이) — 장르 재정의로 부분 폐기 |
| `prototype-builder-v2-review-1.md` | v2 round 1 + rework close | ✅ | Flutter PoC v2 (떡 만들기 + 떡쇠) |
