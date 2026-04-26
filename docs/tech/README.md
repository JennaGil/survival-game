# Phase 2 — Tech Architecture

idle-survival-game 기술 스택·아키텍처·PoC 워크플로우 산출물 모음.

## 현재 스택

**Flutter 3.x + Dart 3.x + Provider + shared_preferences**

> 2026-04-26 Unity → Flutter 전환. 사유: Agent autonomy(코드만으로 100% 작성 가능) + 백엔드 출신의 학습 곡선 + 핫 리로드 속도. 이력은 `_reviews/tech-architect-review-1.md` (Unity), `tech-architect-review-2.md` (Flutter) 로 보존.

## 산출물 인덱스

| # | 파일 | 담당 에이전트 | 상태 |
|---|------|--------------|------|
| 01 | `01-stack-decision.md` | `tech-architect` | ✅ Flutter |
| 02 | `02-architecture.md` | `tech-architect` | ✅ Flutter |
| 03 | `03-poc-workflow.md` | `tech-architect` | ✅ Flutter |
| 04 | `poc-runbook.md` | `prototype-builder` | ✅ Flutter |

상태 표기: ⏳ 미작성 / 🚧 작성중 / ✅ 완료

## 검토 로그 (`_reviews/`)

| 파일 | 라운드 | 결과 | 비고 |
|------|--------|------|------|
| `tech-architect-review-1.md` | round 1 | ✅ | Unity 기반 (폐기) |
| `tech-architect-review-2.md` | round 2 | ✅ | Flutter 전환 |
| `prototype-builder-review-1.md` | round 1 | ✅ | Flutter PoC 코드 |

## PoC 위치

`pocs/solbaram-flutter/` — 12개 Dart 파일 + 4개 프로젝트 메타.
실행: `cd pocs/solbaram-flutter && flutter pub get && flutter run -d chrome`
