# solbaram-flutter (PoC v2)

> 솔바람골 - 도깨비 미니게임 컬렉션 PoC (Flutter).
> Phase 2 PoC v2. 장르 재정의 (방치 → 미니게임 컬렉션) 후 첫 빌드.
> **검증 가능성**이 목표 — 완성도 X.

## 검증 대상 (3 pillar 중 2개)

1. **쉬운 조작** — 떡 만들기 = 화면 어디든 탭 1회. 한 탭 원칙 준수.
2. **미니게임 변주** — 떡쇠 박자 게임 (`MINI_TTEOK`) 1종 + 떡쇠 표정 4종 charm 채널.
3. (방치형 성장은 PoC v2 에서 의도적으로 약화 — 점수·도감만)

## 빠른 실행 (가장 빠른 iteration)

```bash
cd pocs/solbaram-flutter
flutter pub get
flutter run -d chrome
```

- 첫 실행 ~10~30초, 이후 hot reload `r` 키 0.5초.
- Flutter SDK 미설치 시: `brew install --cask flutter` → `flutter doctor`.
- 자세한 단계 + AI sprite 생성 + 폰트 다운로드: [`docs/tech/poc-runbook.md`](../../docs/tech/poc-runbook.md).

## 사용자 다음 단계 (체크리스트)

| 우선순위 | 작업 | 시간 | 효과 |
|--------|------|------|------|
| 1 (선택) | 떡쇠 sprite 4장 생성 | 1~3시간 | SVG fallback → 일러스트 (V-04 측정 정확도 ↑) |
| 2 (선택) | Pretendard 폰트 다운로드 | 5분 | 시스템 폰트 → 게임 폰트 |
| 3 (필수) | `flutter run -d chrome` | 30초 | PoC 동작 확인 |

폰트·sprite 가 없어도 PoC 는 정상 실행됩니다.

### sprite 생성 (옵션)

`docs/design/03-character-ux/ai-image-prompts.md` §1 의 4개 prompt 를 그대로 복붙해 MJ / SD / DALL-E 3 에 입력. 같은 seed (`42`) 권장.
출력 PNG 4장을 `assets/sprites/dokkaebi/{idle,focus,win,lose}.png` 로 저장 → `flutter run` 재실행.
자세한 절차: `assets/sprites/dokkaebi/_README.md`.

### 폰트 다운로드 (옵션)

https://github.com/orioncactus/pretendard/releases → `Pretendard-Regular.otf` / `Pretendard-Bold.otf` 를 `assets/fonts/` 에 저장 → `pubspec.yaml` 의 `fonts:` 블록 주석 해제 → `flutter pub get` → hot restart `R`.
자세한 절차: `assets/fonts/_README.md`.

## 프로젝트 구조

```
solbaram-flutter/
├── pubspec.yaml              ← provider + shared_preferences + 폰트·assets 자리
├── analysis_options.yaml     ← flutter_lints
├── lib/
│   ├── main.dart             ← runApp()
│   ├── app.dart              ← MaterialApp + MultiProvider + fade transition 라우트
│   ├── theme/
│   │   └── app_theme.dart    ← UX 토큰 (색 5 + 보조 3, Pretendard, ThemeData)
│   ├── core/
│   │   ├── score_manager.dart      ← 점수·완료 미니게임·호감도 (ChangeNotifier)
│   │   ├── affection_manager.dart  ← 떡쇠 호감도 → 인사 대사 변주
│   │   └── save_manager.dart       ← shared_preferences 래퍼 (재활용)
│   ├── data/
│   │   ├── score_data.dart         ← 직렬화 (totalScore + completed + affection)
│   │   └── minigame_meta.dart      ← 미니게임 카탈로그 (available / coming_soon)
│   ├── screens/
│   │   ├── boot_screen.dart            ← 저장 로드 → 마을로 (오프라인 정산 X)
│   │   ├── village_menu_screen.dart    ← 마을 = 미니게임 메뉴
│   │   └── tteok_minigame_screen.dart  ← 떡 만들기 박자 게임
│   ├── widgets/
│   │   ├── dokkaebi_character.dart  ← 표정 4종 (sprite or SVG fallback)
│   │   ├── tteok_progress_bar.dart  ← 떡 완성도 진행 바
│   │   └── beat_indicator.dart      ← 박자 가이드 (수축 링)
│   └── utils/
│       └── time_utils.dart          ← Unix timestamp (재활용)
└── assets/
    ├── sprites/dokkaebi/
    │   └── _README.md       ← sprite 채우는 방법 (사용자 가이드)
    ├── sfx/
    │   └── _README.md       ← SFX 채우는 방법 (PoC 단계 미사용)
    └── fonts/
        └── _README.md       ← Pretendard 다운로드 가이드
```

## 동작 확인 체크리스트 (PoC 검증 항목 매핑)

| 단계 | 체크 | 매핑 검증 항목 |
|------|------|---------------|
| BootScreen | [ ] '솔바람골' 타이틀 + 로딩 인디케이터 잠시 표시 후 마을로 자동 전환 | — |
| VillageMenu | [ ] 떡쇠 캐릭터 + 말풍선 (호감도 따라 다른 인사) | V-04 |
| VillageMenu | [ ] 미니게임 카드 3개 — 떡 만들기 (활성) + "곧 추가" 2개 (비활성) | V-02 메타 이해도 |
| VillageMenu | [ ] 점수·호감도·떡 만든 횟수 stat strip 표시 | — |
| 떡 만들기 진입 | [ ] 카드 탭 → 페이드 전환 (0.4초) → 박자 게임 진입 < 1초 | V-02 |
| 떡 만들기 | [ ] 떡쇠 인사 말풍선 후 박자 시작 | V-04 |
| 떡 만들기 | [ ] 박자 링이 외→내로 수축. 가운데 zone (gold ring) 도달 시 탭 = Perfect | V-05 한 탭 |
| 떡 만들기 | [ ] 화면 어디든 탭 (button 아님) → 떡 메 한 번 | V-05 |
| 떡 만들기 | [ ] 진행 바가 Perfect/Good/Miss 따라 +12/+8/+3% 누적 | — |
| 떡 만들기 | [ ] Perfect 시 떡쇠 win 표정 + 콤보 카운터, Miss 시 lose 표정 + 땀방울 | V-04 |
| 떡 만들기 | [ ] 진행도 100% or 12박자 도달 시 결과 다이얼로그 | V-03 세션 길이 |
| 결과 화면 | [ ] 별 1~3 elasticOut 으로 등장 + "+N 점" + "한 판 더" 버튼 | V-06 재플레이 |
| 결과 화면 | [ ] "한 판 더" 누르면 같은 화면에서 즉시 재시작 | V-06 |
| 결과 화면 | [ ] "마을로" → 마을 메뉴에 호감도 +1, 떡 만든 횟수 +1 반영 | — |
| 저장 | [ ] 앱 재시작 후에도 점수·호감도·도감 유지 | — |
| 저장 | [ ] AppBar 의 새로고침 → "초기화" 다이얼로그 → 모두 리셋 | (디버그) |

## PoC 한계 (의도적 제약)

[`docs/tech/02-architecture.md`](../../docs/tech/02-architecture.md) 8장 PoC 한계 표 참조. v2 추가:
- 미니게임: 떡 만들기 1종 — 본 게임은 5종+ (까치 심부름·장승 수문장 등)
- 떡쇠 sprite: SVG fallback 또는 사용자 직접 생성 — 본 게임은 일관성 LoRA 또는 외주
- SFX: 미도입 (`audioplayers` plugin 없음) — 본 게임은 도입
- BGM: 미도입 — 본 게임은 대금 기반 (`ux-motif.md` §4.1)
- 캐릭터: 떡쇠 1명 — 본 게임은 까치·장승 등 추가
- 박자 zone 폭: 0.20s / 0.40s 시작값 — 사용자 테스트 후 튜닝 (`tteok-pounding.md` §7)

## 정식 빌드 시 재검토 항목

1. `lib/screens/tteok_minigame_screen.dart` 의 박자 zone 폭 → V-01 사용자 테스트 후 튜닝
2. `lib/screens/tteok_minigame_screen.dart` 의 BPM 100~140 → 너무 빠르면 80~120 으로 조정
3. `lib/widgets/dokkaebi_character.dart` SVG fallback → 정식은 일러 sprite 또는 Spine animation
4. `audioplayers` plugin 도입 + SFX 재생 — `ux-motif.md` §4.2 카탈로그 7종
5. `lib/core/save_manager.dart` 의 단말 로컬 저장 → 클라우드 저장 (Firebase) — Phase 5
6. 한국어 폰트 web fallback — Pretendard 적용 후에도 첫 로드 시 □ 표시 가능, NotoSansKR backup
