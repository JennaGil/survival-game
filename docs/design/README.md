# Phase 2 — Game Design

idle-survival-game 기획·캐릭터·UX 산출물 모음.

## 현재 장르 정의

**한국 도깨비 미니게임 컬렉션** (마리오 파티 스타일)

> 2026-04-26 v0 (방치형 + 미니게임 변주) 가 사용자에게 "기획·설정 이상하다" 평가받고 폐기 → 장르 재정의. 자원·시설·영웅·윷놀이 모두 제거. 미니게임 컬렉션이 본체.

한 줄 정의: "솔바람골에서 도깨비 친구들이 제안하는 작은 미션을 즐기는 캐주얼 미니게임 컬렉션"

## 산출물 인덱스

| # | 파일 | 담당 에이전트 | 상태 | 비고 |
|---|------|--------------|------|------|
| 01 | `01-requirements.md` | `game-designer` v2 | ✅ | F-CL/F-IP/NF-OF 재작성 (장르 재정의 정합) |
| 02 | `02-gdd-v0.md` | `game-designer` v0 | 📁 폐기 (이력 보존) | spec heavy 실패 사례 |
| 02a | `02a-poc-gdd.md` | `game-designer` v2 | ✅ | PoC 최소 spec (185줄) |
| 02b | `02b-full-gdd-backlog.md` | `game-designer` v2 | ✅ | 본 게임 backlog (79줄, 한 줄씩) |
| 03 | `03-character-ux/` | `character-ux-designer` | ✅ | 떡쇠·UX·AI prompt·무료 asset (4파일) |
| 04 | `04-minigames/` | `game-designer` v2 | ✅ | 미니게임 1page spec (떡 만들기 92줄) |

상태 표기: ⏳ 미작성 / 🚧 작성중 / ✅ 완료 / 📁 폐기 (이력 보존)

## 03-character-ux 하위

| 파일 | 내용 |
|------|------|
| `dokkaebi-personality.md` | 떡쇠 1page (표정 4종) + 까치 1page + 어르신 1단락 |
| `ux-motif.md` | 색 5색 hex + Pretendard + 인터랙션 3종 + SFX 톤 + Flutter theme.dart |
| `ai-image-prompts.md` | 떡쇠 4표정 + 까치 + 배경 2종 = 7개 prompt (SD/MJ/DALL-E 호환) |
| `free-asset-recommendations.md` | itch.io / Kenney / Freesound + SVG fallback 코드 |

## 04-minigames 하위

| 파일 | 상태 |
|------|------|
| `tteok-pounding.md` | ✅ PoC 1순위 (떡 만들기 — 박자 게임) |
| (도깨비 잡기 등 7종) | ⏳ Stage C backlog → PoC 통과 후 promote |

## 검토 로그 (`_reviews/`)

| 파일 | 라운드 | 결과 |
|------|--------|------|
| `game-designer-review-1.md` | v0 round 1 | ✅ (폐기 전 검토) |
| `game-designer-v2-review-1.md` | v2 round 1 + rework close | ✅ |
| `character-ux-designer-review-1.md` | round 1 | ✅ |
