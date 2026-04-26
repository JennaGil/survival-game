# 떡쇠 sprite 채우는 방법

> 이 폴더에 4장 PNG 를 배치하면 자동으로 표시됩니다.
> 비어 있어도 앱은 정상 실행 — SVG-style 도형 fallback 으로 떡쇠가 보입니다.

## 필요한 파일

| 파일명 | 표정 ID | 사용처 |
|--------|---------|--------|
| `idle.png` | `EXPR_IDLE` | 마을 메뉴, 미니게임 시작 전 인사 |
| `focus.png` | `EXPR_FOCUS` | 박자 가이드 진행 중 (집중) |
| `win.png` | `EXPR_WIN` | Perfect 콤보 / 결과 화면 |
| `lose.png` | `EXPR_LOSE` | Miss 직후 (격려 톤, 슬픔 X) |

- 권장 크기: 512x512 또는 1024x1024 PNG (transparent 배경 권장)
- aspect ratio: 1:1
- 4장 모두 같은 캐릭터 일관성 유지 — `dokkaebi-personality.md` §1.3 외형 시그니처 참조

## 옵션 1 — AI 이미지 prompt 로 생성 (1순위)

`docs/design/03-character-ux/ai-image-prompts.md` §1 에 4장 prompt 가 복붙 가능 형태로 있습니다.

1. Midjourney / Stable Diffusion / DALL-E 3 / Flux 중 하나에 prompt 입력
2. 같은 seed (예: `42`) 로 4장 생성하면 캐릭터 일관성 ↑
3. 배경 제거 (remove.bg / Photoroom) → transparent PNG
4. 이 폴더에 `idle.png` / `focus.png` / `win.png` / `lose.png` 로 저장
5. `flutter run` 재실행 (hot reload `r` 만으로는 asset 변화 미반영, hot restart `R` 필요)

## 옵션 2 — itch.io / OpenGameArt 무료 sprite 변환 (2순위)

`docs/design/03-character-ux/free-asset-recommendations.md` §1.1 검색어 참조.
도깨비 직접 매칭은 드물어 chibi 캐릭터 base 를 mint 그린 (`#8FD9B6`) 으로 색 변환 + 작은 뿔 1개 SVG overlay 워크플로 권장.

## 옵션 3 — SVG fallback (그림 0% 사용자, 자동)

이 폴더에 PNG 가 하나도 없어도 게임은 동작합니다.
`lib/widgets/dokkaebi_character.dart` 의 `_DokkaebiPainter` 가 도형으로 떡쇠를 그립니다.
PoC 1차 사용자 테스트는 SVG fallback 으로도 V-04 (캐릭터 charm) 측정 가능.

## 라이선스 주의

- AI 생성 이미지: MJ Pro / SD 모델별 약관 확인 (PoC placeholder 는 OK, 정식 출시 전 라이선스 정리)
- 무료 asset: CC0 / CC-BY 만 사용 (CC-BY-NC 는 정식 출시 시 제거)
