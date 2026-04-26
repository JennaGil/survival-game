# solbaram-flutter (PoC)

> 솔바람골 - 한국 도깨비 마을 키우기 idle 게임 PoC (Flutter).
> Phase 2 PoC. **검증 가능성**이 목표 — 완성도 X.

## 검증 대상 (3 pillar 중 2개)
1. **방치형 성장 루프**: 자원(도토리·신목재) 자동 누적 + 시설(도토리밭·신나무숲) 업그레이드.
2. **미니게임 변주**: 윷놀이 1종 (탭 1회 = 윷 던지기, 20칸 트랙 1바퀴 → 식량 보너스).

## 빠른 실행 (가장 빠른 iteration)

```bash
cd pocs/solbaram-flutter
flutter pub get
flutter run -d chrome
```

- 첫 실행 ~10~30초, 이후 hot reload `r` 키 0.5초.
- Flutter SDK 미설치 시: `brew install --cask flutter` → `flutter doctor`.
- 자세한 단계: [`docs/tech/poc-runbook.md`](../../docs/tech/poc-runbook.md).

## 프로젝트 구조

```
solbaram-flutter/
├── pubspec.yaml                  ← provider + shared_preferences
├── analysis_options.yaml         ← flutter_lints
├── lib/
│   ├── main.dart                 ← runApp()
│   ├── app.dart                  ← MaterialApp + MultiProvider + 라우트
│   ├── core/                     ← service 계층 (ChangeNotifier)
│   │   ├── resource_manager.dart
│   │   ├── building_manager.dart
│   │   └── save_manager.dart
│   ├── data/                     ← 모델·enum·카탈로그
│   │   ├── resource_type.dart
│   │   ├── building_data.dart
│   │   └── game_save_data.dart
│   ├── screens/                  ← 화면 단위 widget
│   │   ├── boot_screen.dart      ← 저장 로드 + 오프라인 정산
│   │   ├── village_screen.dart   ← 메인 마을 (HUD + 시설)
│   │   └── yutnori_screen.dart   ← 윷놀이 미니게임
│   ├── widgets/                  ← 재사용 widget
│   │   ├── resource_hud.dart
│   │   ├── building_card.dart
│   │   └── yutnori_board.dart
│   └── utils/
│       └── time_utils.dart
└── test/                         ← (PoC v1 미구현)
```

## 동작 확인 체크리스트

- [ ] BootScreen 진입 시 로딩 인디케이터 잠시 표시 후 VillageScreen 으로 전환.
- [ ] 도토리·신목재 수치가 1초마다 자동 증가 (시설 레벨 1+ 일 때).
- [ ] 도토리밭/신나무숲 카드의 "업그레이드" 버튼 → 자원 충분하면 레벨 +1, 부족하면 비활성화.
- [ ] 시설 레벨 업 → 해당 자원의 초당 생산률 증가 (HUD 의 `+N/s` 표시 갱신).
- [ ] "윷놀이 가기" 버튼 → YutnoriScreen 진입.
- [ ] "윷 던지기" 탭 → 도/개/걸/윷/모 결과, 말이 트랙에서 이동, 윷·모면 한 번 더.
- [ ] 트랙 1바퀴 (20칸) 완주 → "식량 +100" 보상 다이얼로그 + 마을 복귀.
- [ ] 앱 재시작 후에도 자원·시설 레벨 유지 (shared_preferences 저장).
- [ ] 5분 이상 닫고 재실행 → 오프라인 보상 누적 확인 (BootScreen 다이얼로그).

## PoC 한계

[`docs/tech/02-architecture.md`](../../docs/tech/02-architecture.md) 8장 PoC 한계 표 참조.
요약: 서버 없음 / 단말 1대 로컬 저장 / placeholder 색상 블록 (스프라이트 X) / 영웅·BM·동맹·푸시 모두 미구현.

## 정식 빌드 시 재검토 항목

1. `lib/data/building_data.dart` 의 `kBuildingCatalog` — PoC 는 2종만, 정식은 7종 + 마을 회관 상한 적용.
2. `lib/core/resource_manager.dart` 의 자원 cap (현재 100,000 고정) — 시설/영웅 레벨에 따른 동적 cap 계산 필요.
3. `lib/core/save_manager.dart` 의 저장 시점 — 현재 lifecycle paused + 시설 업그레이드 때만. 30초 주기 auto-save 추가 권장.
4. `lib/screens/yutnori_screen.dart` 의 가중치 랜덤 — 정식은 윷 4개 독립 던지기 (등 개수 = 결과) 로 통계적으로 정확하게.
5. 1초 tick 의 `notifyListeners()` 가 widget 트리 전체를 재빌드 — 정식은 `Selector` 로 부분 watch 최적화.
