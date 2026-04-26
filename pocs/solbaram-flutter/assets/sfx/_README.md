# SFX 채우는 방법

> 이 폴더에 mp3/wav 파일을 배치하면 자동으로 재생됩니다 (PoC v2 의 SFX 재생은 try-catch 처리되어 파일 없어도 무음으로 정상 동작).
> PoC 단계에서는 SFX 없이도 V-01~V-06 모두 측정 가능.

## 필요한 파일 (`docs/design/03-character-ux/ux-motif.md` §4.2)

| SFX ID | 파일명 (권장) | 사용처 | freesound.org 검색어 |
|--------|--------------|--------|---------------------|
| `SFX_TAP_TOK` | `tap_tok.mp3` | 탭 ripple | `wood tap`, `click ui short` |
| `SFX_TTEOK_KUNG` | `tteok_kung.mp3` | 떡 메 성공 탭 | `mortar pestle`, `wooden thud` |
| `SFX_DOKKAEBI_BELL` | `dokkaebi_bell.mp3` | 떡쇠 등장·Win | `small bell jingle`, `warm bell short` |
| `SFX_REWARD_PANG` | `reward_pang.mp3` | 보상 다이얼로그 | `success chime`, `reward pop` |
| `SFX_FAIL_AIGO` | `fail_aigo.mp3` | Miss 처리 | `cute fail`, `oops cartoon` |
| `SFX_KKACHI_KAAK` | `kkachi_kaak.mp3` | 까치 환호 (PoC 미사용) | `magpie call` |
| `SFX_FIRE_HUI` | `fire_hui.mp3` | 화면 전환 | `whoosh soft`, `magic transition` |

## 라이선스 주의

- Freesound.org: CC0 또는 CC-BY 필터 적용 후 사용
- Zapsplat: 무료 가입 + 출처 표기 권장
- CC-BY-NC 는 정식 출시 시 제거

## PoC 단계의 결정

PoC v2 코드는 SFX 재생 plugin (audioplayers 등) 을 미도입했습니다.
이유:
- (a) sound 가 PoC 검증 항목 V-01~V-06 의 1차 신호가 아님 (V-01 떡 만들기 fun, V-04 표정 charm 이 우선)
- (b) plugin 추가 시 web build 호환성 검증 추가 필요
- (c) 본 게임 단계에서 BGM 까지 함께 도입 결정 (`ux-motif.md` §4.1)

본 게임 단계에서 `audioplayers` 또는 `flame_audio` 추가 + 이 폴더 파일 사용.
