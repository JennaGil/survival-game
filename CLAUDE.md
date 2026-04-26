# Project: idle-survival-game (working codename)

## Overview
Mobile game inspired by Whiteout Survival.
Hybrid of idle/casual progression, light SLG elements, and event-driven mini-games.

## Owner
- Solo developer (kwonjen@lguplus.co.kr)
- Background: Backend engineer
- Approach: Use Claude Code subagents per role (research → design → dev → ops)

## Core Pillars
What the owner finds fun in the reference game and wants to preserve:
- 쉬운 조작 (one-tap / minimal input)
- 방치형 성장 루프
- 이벤트 미니게임으로 만드는 소소한 변주

## Phases
1. **Research & Benchmarking** — 시장조사, Whiteout 분해, 유저 sentiment, 경쟁작 매핑
2. **Game Design** — GDD, 시스템·밸런싱, 라이브옵스/미니게임, 수익화
3. **Visual & UX Design** — 아트 디렉션, UI/UX, 캐릭터·에셋, 사운드
4. **Development** — 아키텍처, 클라이언트, 백엔드, 미니게임 모듈, QA
5. **Launch & LiveOps** — ASO, CBT/마케팅, 분석, CS/커뮤니티

## Repository Layout
- `docs/research/` — Phase 1 산출물
- `docs/design/` — Phase 2~3 산출물 (GDD, 밸런싱, UI/UX, 아트)
- `docs/tech/` — Phase 4 산출물 (아키텍처, API 스펙, 데이터 모델)
- `.claude/agents/` — phase-specific subagent definitions (per-phase 추가)

## Conventions
- 기획·디자인 문서: 한국어
- 코드·식별자: 영어
- 커밋 메시지: 영어 subject (imperative), 필요 시 한국어 body
- 코드네임은 placeholder — 정식 이름 결정 시 디렉토리/메타 일괄 rename

## Multi-agent Workflow
- **메인 에이전트**: `project-lead` (`.claude/agents/project-lead.md`) — sub-agent 산출물 검토·승인, cross-cut 일관성 관리, phase 진행 상태 관리
- **워커 에이전트**: phase 별로 `.claude/agents/` 에 추가. Phase 1 은 `market-researcher`, `competitor-mapper`, `whiteout-deconstructor`, `user-sentiment-analyst` 4종
- **흐름**: 워커가 산출물 작성 → 메인 세션이 `project-lead` 호출해 검토 → ✅ Approve / 🔁 Rework. Approve 후 README 인덱스 상태 갱신, Rework 는 같은 파일에서 부분 수정 후 재검토
- **검토 로그**: `docs/<phase>/_reviews/<파일명>-review-<n>.md`

## Status
- **Current Phase: Phase 2 v2 완료 (장르 재정의 후 PoC v2 검증 단계 진입)**
- 완료: Phase 1 산출물 5종 ✅ / Phase 2 v2 산출물 ✅ (GDD 02a·02b / 미니게임 1page / 캐릭터·UX 4종 / Tech 03 + runbook)
- **장르 재정의**: 방치형+미니게임 변주 → **한국 도깨비 미니게임 컬렉션** (마리오 파티 스타일). v0 GDD 는 spec heavy 실패로 폐기, 02a/02b 분리 작성
- USP: "한국 도깨비/요괴 마을 키우기" / 마을명 placeholder: 솔바람골 (Solbaram Village)
- 기술 스택: **Flutter 3.x + Dart 3.x + Provider + shared_preferences** (2026-04-26 Unity → Flutter 전환, Agent autonomy 1차 기준)
- PoC v2: `pocs/solbaram-flutter/` — 떡 만들기 (박자 탭 게임) + 떡쇠 캐릭터 (4표정 sprite + SVG fallback) + 마을 메뉴 wrapper + 배경 2종 (Pollinations Flux 생성, AI 도깨비 시그니처는 chibi 한복 소년으로 표현 — V-04 결과 따라 LoRA 검토)
- 새 에이전트: `character-ux-designer` 추가 (사용자 명시 — fun 의 50% 는 캐릭터·UX). game-designer 도 v2 보강 (Stage A/B/C / Fun audit / Less-is-more / Turn-by-turn)
- 검토 사이클: game-designer v2 ✅ / character-ux-designer ✅ / prototype-builder v2 ✅ (rework 1줄 close)
- **Next**: 사용자 `flutter run -d chrome` 실행 → V-01~V-06 검증 (`docs/design/02a-poc-gdd.md` 6장) → 결과 보고 후 GDD iterate or 미니게임 2종 추가

## How to use this repo with Claude
- 새 세션 시작 시 이 파일이 자동 로드됨
- 작업 단계 진입 시 해당 phase 의 워커 에이전트를 `.claude/agents/` 에 추가
- 각 phase 산출물은 `docs/<phase>/` 에 markdown 으로 누적
- 워커 산출물은 항상 `project-lead` 검토를 거친 뒤 인덱스에 ✅ 로 표시
