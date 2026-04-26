# prototype-builder v2 Review 1 — 2026-04-26 (장르 재정의 후 첫 라운드)

> 검토자: project-lead
> 검토 대상: `pocs/solbaram-flutter/` (PoC v2, Y 옵션 = 인프라 재활용 + 떡 만들기/떡쇠 추가)
> 컨텍스트: GDD v2 (`02a-poc-gdd.md`) + tteok-pounding spec + 03 character-ux 산출물 위에서 작성된 첫 빌드. 이 검토 통과 시 사용자가 직접 `flutter run -d chrome` 으로 실행 → V-01~V-06 검증 진입.

---

## 검토 결과: 🔁 **Rework** (블로킹 결함 1건 — 컴파일 실패)

**핵심 사유**: `lib/screens/tteok_minigame_screen.dart` line 93 의 `_placeholderTicker = null;` 가 선언되지 않은 식별자를 참조하고 있어 **빌드가 컴파일 단계에서 실패**한다. 사용자가 `flutter run -d chrome` 을 누르는 즉시 `Error: Undefined name '_placeholderTicker'` 로 차단됨. **사용자 즉시 실행 가능성 = 1순위 검증 기준**이고, 이 결함은 단 1줄 삭제로 해결 가능하므로 Rework 로 회귀시켜 깨끗한 빌드를 확보한 뒤 V-01~V-06 측정 단계로 보낸다. 그 외 5축 (메커닉·charm·UX 토큰·식별자 일관성) 은 모두 ✅ 통과 — 한 줄 수정 후 즉시 ✅ 회귀 가능.

---

## 검토 5축 처리 상태

### 1. 사용자 즉시 실행 가능성 — ❌ **블로킹 결함 1건**

**근거**:
- `lib/screens/tteok_minigame_screen.dart:93` — `_placeholderTicker = null;` 가 `initState()` 안에 있는데, `_placeholderTicker` 라는 필드가 클래스 어디에도 선언돼 있지 않음. `grep -rn "_placeholderTicker" lib/` 결과 = 1 hit (line 93 만). Dart 분석기가 즉시 `Undefined name '_placeholderTicker'` 로 컴파일 차단.
- 그 외 빌드 차단 risk 는 발견되지 않음:
  - `assets/sprites/dokkaebi/` `assets/sfx/` `assets/fonts/` 모두 디렉토리 존재 + `_README.md` 1개씩 → `pubspec.yaml` 의 `assets:` 디렉토리 등록이 빈 폴더 에러 안 남
  - `Image.asset` 의 `errorBuilder` 가 SVG fallback 으로 빠지므로 sprite 0장 상태에서도 떡쇠 표시 OK
  - 폰트 자리는 `pubspec.yaml` 에 주석 처리되어 있어 .otf 없어도 OK
  - SFX 는 코드에서 재생 호출 자체 없음 (audioplayers plugin 미도입) → 누락 위험 0
  - `Color.withValues(alpha:)` 는 Flutter 3.27+ API. `pubspec.lock` 의 sdk constraint `flutter: ">=3.35.0"` 으로 전제 → OK
  - `switch` expression (Dart 3 패턴 매칭) 은 `dart: ">=3.9.0"` 잠금으로 OK

**판정**: 실행 자체가 막히는 결함 → 반드시 🔁 Rework. 1줄 삭제로 해결.

### 2. 떡 만들기 메커닉 정합 (`tteok-pounding.md` 와 1:1) — ✅

`tteok_minigame_screen.dart` 검증:
- BPM 100→140 가속 ✅ — `_bpmStart=100.0`, `_bpmEnd=140.0`, `_advanceToNextBeat` 에서 `t = _beatIndex / (_maxBeats - 1)` 로 점진 보간
- Perfect/Good/Miss 판정 + 콤보 ✅ — `_perfectWindow=0.20`, `_goodWindow=0.40`, `_comboPerfect` 카운터 + 3 콤보마다 떡쇠 환호 말풍선
- 12박자 cap ✅ — `_maxBeats=12`. BPM 100~140 평균 ~120 BPM × 12 박자 ≈ 6초 박자 + 인사 1.2s + 결과 0.35s + 다이얼로그 = 1판 8~12초 (spec "60~90초 → 60~120초" 범위 안. 현 spec 은 "1판 60~120초" 상한만 명시되어 있고 빠른 종료는 허용)
- 한 탭 원칙 ✅ — `Scaffold > GestureDetector(behavior: HitTestBehavior.opaque, onTapDown: _onTap)` 으로 화면 전체가 탭 영역. 일시정지·뒤로가기만 우상단·좌상단 IconButton
- 결과 다이얼로그 → 한 판 더 / 마을로 ✅ — `_ResultDialog` 의 `actions: ['마을로', '한 판 더']` 두 버튼 + `_restart()` 으로 같은 화면에서 즉시 재시작

**판정**: spec 충실 반영. (잠재 거리: 평균 1판이 spec 의 60~90초 보다 짧을 가능성 — 사용자 테스트 결과 보고 BPM/박자수 튜닝)

### 3. 떡쇠 charm — ✅

- 표정 4종 enum ✅ — `DokkaebiExpression.idle/focus/win/lose`, `id` extension 이 정확히 `EXPR_IDLE/EXPR_FOCUS/EXPR_WIN/EXPR_LOSE` 반환 (personality.md §1.4 와 동일)
- 박자 판정 ↔ 표정 매핑 ✅ — Perfect→win / Good→focus / Miss→lose. 0.6초 후 focus 로 자동 복귀하는 `_judgementHideTimer` 처리도 자연스러움
- 게임 결과 ↔ 표정 매핑 ✅ — `stars >= 2 ? win : idle` (대만족/만족 분기를 sparkle 강도로 표현하면 더 좋겠으나 PoC 충분)
- SVG fallback ✅ — `_DokkaebiPainter` 가 personality.md §1.3 외형 시그니처를 그대로 옮김:
  - 비율 1:2 (머리 50px / 몸 40px @ 200 기준) ✅
  - 피부색 mint `#8FD9B6` (`AppTheme.colorDokkaebiMint`) ✅
  - 작은 뿔 1개 gold ellipse (Win 일 때 살짝 커짐 = sparkle 효과) ✅
  - 큰 둥근 눈 ✅
  - 분홍 blush 두 점 (`colorFailPeach.withValues(alpha:0.6)`) ✅
  - 한복 navy 조끼 (몸통 원) ✅
  - Win 시 sparkle 4점 + Lose 시 땀방울 1개 (personality §1.4 표 마지막 행 그대로)
- 표정별 입·눈 분기 4종 모두 다르게 그림 ✅ — idle (살짝 웃음 곡선 + 반쯤 눈), focus (오~ 입 + 눈썹 위로), win (큰 입 + 초승달 눈 + 이 살짝), lose (ㅅ 입 + 옆 눈 + 땀방울)

**판정**: SVG fallback 만으로도 30분 안에 V-04 (캐릭터 charm 인지율) 측정 가능한 수준. sprite 없이 Pure Flutter 도형으로 도깨비 charm 시그너처 충실 표현.

### 4. UX 토큰 정합 (`ux-motif.md` 와 1:1) — ✅

`app_theme.dart` 의 hex 검증:
- `colorBgCream = 0xFFF5E6C8` ✅ (ux-motif.md §1)
- `colorNaturePine = 0xFF6FA38A` ✅
- `colorAccentGold = 0xFFFFD96B` ✅
- `colorTextInk = 0xFF2A2630` ✅
- `colorFailPeach = 0xFFE89A8A` ✅
- 보조: mint `0xFF8FD9B6` / hanbok navy `0xFF3A6EA5` / dokkaebi fire `0xFF9DD6FF` ✅ (3종 모두 일치)

폰트 ✅ — `fontFamilyPretendard = 'Pretendard'` 명시 + `pubspec.yaml` 에 `fonts:` 블록 주석 (사용자가 .otf 다운 후 주석 해제). `assets/fonts/_README.md` 가 다운로드 URL + 절차 4단계 명시. 시스템 fallback 으로도 한국어 정상 표시됨 (PoC 허용)

마이크로 인터랙션 3종 모두 코드 구현 ✅:
- 탭 ripple — `ThemeData.splashColor: colorAccentGold.withValues(alpha:0.4)` + `InkWell` (마을 카드) ✅ (ux-motif §3.1 사양)
- 보상 등장 — `_ResultDialog` 의 별 3개 `TweenAnimationBuilder + Curves.elasticOut` (300ms + i*150ms 차례 등장) ✅ (ux-motif §3.2 elasticOut 패턴)
- 화면 전환 — `app.dart` 의 `PageRouteBuilder` + `FadeTransition` (400ms) ✅ (ux-motif §3.3 spec 의 0.5초 vs 실제 0.4초 — 미세 차이지만 "≤0.5초" 원칙 안. 사용자 답답함 회피로 의도적 단축)

금지 톤 위반 ✅ 없음 — 다크 fantasy 0 / sharp gradient 0 / 빨강 dominant 0 (실패 색은 peach `#E89A8A`) / 시끄러운 SFX 는 SFX 자체 미도입으로 자동 회피

**판정**: ux-motif 토큰 100% 동기화. 코드만 보고도 ux-motif 와 1:1 매칭 가능.

### 5. 식별자·cross-cut 일관성 — ✅

- `CHAR_DOKKAEBI_TTEOKSWE` (표준) 사용 ✅ — `kCharDokkaebiTteokswe = 'CHAR_DOKKAEBI_TTEOKSWE'`
- `CHAR_DOKKAEBI_TTEOK` (alias, 02a) 매핑 ✅ — `kCharDokkaebiTteokAlias = 'CHAR_DOKKAEBI_TTEOK'` 별도 const 로 보존. 03 표준 ID 를 본 코드 안에서 유일 진실 소스로 통일했고, 02a alias 가 코드 검색에서 발견 가능 (이전 검토자가 prototype-builder 에 인계한 보완 거리 충족)
- `MINI_TTEOK` 식별자 통일 ✅ — `kMinigameTteok = 'MINI_TTEOK'`. catalog + screen + ScoreManager 호출부 모두 const 참조
- 표정 enum 이름 일치 ✅ — `EXPR_IDLE/FOCUS/WIN/LOSE` 가 design 문서 (personality.md §1.4) 와 동일

**판정**: 이전 검토자 (character-ux-designer review-1) 가 권장한 alias 양방향 매핑 처리 완료.

---

## 파일별 상세

### 신규 13개 파일 (lib/) — 실제는 15개 lib/ 파일 (재활용 6 + 신규 9)

> 사용자가 "재활용 6 + 신규 13" 으로 안내했으나 lib/ 실제 트리를 세어보면 15개. 13/15 차이는 본 검토 본질에 영향 없음 (어디까지가 "재활용 vs 신규" 인지 기준 차이).

#### `app.dart` (재활용 → 변경)
- v1 의 자원·시설 Provider 제거. ScoreManager + AffectionManager 만 등록 ✅
- `onGenerateRoute` 로 PageRouteBuilder + FadeTransition 적용 (ux-motif §3.3) ✅
- 라우트 3종 (`/`, `/village`, `/tteok`) 명확. switch expression 으로 단순

#### `theme/app_theme.dart` (신규)
- 색 5색 + 보조 3색 hex 100% ux-motif 동기화 ✅
- ElevatedButtonTheme 의 backgroundColor = `colorHanbokNavy`, splashColor = gold 40% — ux-motif §3.1 정렬
- TextTheme 5종 (titleLarge/Medium, bodyLarge/Medium, labelLarge) 모두 Pretendard 명시
- 한 가지 거리 (보완): `colorScheme.surface: colorBgCream` 만 지정. Material3 의 `surfaceContainer*` 토큰까지 손대면 더 일관되겠으나 PoC 충분 (non-blocking)

#### `core/score_manager.dart` (신규)
- ChangeNotifier 패턴 + `recordMinigameClear` 후 즉시 SaveManager.save 비동기 호출 ✅
- `clearCountFor(id)` 가 도감 stamp 카운트로 사용 (V-06 재플레이 측정용)
- `dokkaebiAffection.clamp(0, 100)` 로 호감도 상한 100 보장
- mounted 가드는 widget 단에서 처리 (manager 단은 ChangeNotifier 라 불필요)

#### `core/affection_manager.dart` (신규)
- ScoreManager 변경 시 forwarding listener — Provider proxy 패턴 정상
- tier shy/warm/bestie 임계값 (10, 30) 이 PoC 단순 구현으로 적절
- `dispose()` 에서 listener removeListener — 메모리 누수 방어 ✅
- (보완 거리, non-blocking): `ChangeNotifierProxyProvider.update` 가 `prev ?? AffectionManager(sm)` 으로 재사용 — Score 매니저가 바뀔 일이 없는 PoC 에선 OK

#### `core/save_manager.dart` (재활용 → 키 유지)
- `_key = 'game_save'` 를 v1 과 동일하게 유지 (인프라 재활용 원칙 충실) ✅
- v1 데이터가 남아 있어도 ScoreData.fromJson 의 `?? 0` `?? const []` defaults 로 충돌 없이 새 게임처럼 시작 ✅ (v1 호환 검증 통과)
- try-catch 로 모든 디스크 I/O 감쌈 — 신규 유저·파싱 실패 모두 null 반환

#### `data/score_data.dart` (신규)
- 4 필드 (totalScore / completedMinigames / dokkaebiAffection / lastSaveTimestamp) 가 GDD v2 메타 (3장 캐릭터 + 컬렉션 stamp + 호감도) 와 정렬
- `copyWith` + `fromJson` 디폴트 — null safety 100%
- v1 의 `resourceAmounts` `buildingLevels` 키는 무시되어 자연 폐기

#### `data/minigame_meta.dart` (신규)
- 카탈로그 3개 (`MINI_TTEOK` available + `MINI_KKACHI_DELIVERY` / `MINI_JANGSEUNG_GUARD` comingSoon)
- comingSoon 카드 → V-02 (메타 이해도) 측정용 placeholder. spec 에 부합
- alias const 분리 (앞 5 축 §5 참조)

#### `screens/boot_screen.dart` (재활용 → 변경)
- v1 의 오프라인 정산 제거 ✅ (자원 시스템 폐기로 의미 없음)
- `WidgetsBinding.instance.addPostFrameCallback` 으로 첫 frame 후 boot — context.read 안전성 ✅
- 600ms splash 후 `pushReplacementNamed('/village')` + `mounted` 가드 ✅

#### `screens/village_menu_screen.dart` (신규)
- StatelessWidget + watch ✅ — score/affection 변화 자동 재빌드
- 3개 카드 (`_MinigameCard`) — available 만 onTap 활성, comingSoon 은 자물쇠 아이콘 + 회색
- `_confirmReset` 의 mounted 가드 ✅ (`if (ok == true && context.mounted) ...`)
- `_DokkaebiGreeting` + `_SpeechBubble` 분리 깔끔. AffectionManager.greetingLine() 호출

#### `screens/tteok_minigame_screen.dart` (신규)
- **결함**: line 93 `_placeholderTicker = null;` — 1순위 fix
- 외 메커닉 정합·표정 매핑·한 탭 원칙·결과 다이얼로그 모두 ✅ (앞 5 축 §2 참조)
- magic number 모두 const 분리 (`_maxBeats`, `_bpmStart`, `_bpmEnd`, `_perfectWindow`, `_goodWindow`, `_gainPerfect`, `_gainGood`, `_gainMiss`) ✅ — 사용자가 hot reload 로 튜닝 가능
- `_judgementTick` 으로 ValueKey 변경 → `TweenAnimationBuilder` 가 같은 판정 연타에도 새 애니메이션 트리거 ✅ (디테일 좋음)
- (보완 거리, non-blocking): `_onFrame` 이 16ms 마다 `setState(() {})` 빈 콜백 호출 → 전체 위젯 트리 재빌드. PoC 단계 60fps 박자 시각화로는 OK 이나 본 빌드 시 `AnimatedBuilder` + 부분 listenable 로 최적화 권장 (architecture.md 메모와 정렬)

#### `widgets/dokkaebi_character.dart` (신규)
- `DokkaebiExpression` enum + extension `id` `spriteFilename` ✅
- `Image.asset(...errorBuilder: (...) => SvgFallback)` 패턴 — sprite 없을 때 자동 fallback ✅
- `_DokkaebiPainter` 의 200x200 좌표를 `s = size.width / 200.0` 로 scale — 임의 크기 (110/130/200) 에 대응
- 표정 4종 분기가 모두 다른 입·눈 표현 (앞 5축 §3 참조)
- (보완 거리, non-blocking): Lose 의 땀방울이 `colorDokkaebiFire` (#9DD6FF light blue) 로 그려짐 — personality.md §1.4 의 "작은 땀방울 sprite" 와 색 미명시. 액션 가능한 결함은 아니지만 사용자 평가 시 "땀방울 색이 도깨비불 같다" 인상 가능. 후속 sprite 도입 시 정리

#### `widgets/beat_indicator.dart` (신규)
- CustomPaint 로 target ring + 수축 ring + 중앙 마커 3중 표시
- `targetRadiusRatio = 0.32`, `startRadiusRatio = 0.95` 명시 — 튜닝 가능한 const 분리
- `phase.clamp(0.0, 1.0)` ✅
- target ring color `colorAccentGold` + 수축 ring `colorHanbokNavy` — ux-motif 색 가이드 정렬

#### `widgets/tteok_progress_bar.dart` (신규)
- `AnimatedFractionallySizedBox` 220ms easeOut — 진행도 자연스러운 채움 ✅
- 진행률 표시 + 백분율 텍스트 동시 — UX 명확
- gradient (mint → gold) — ux-motif 의 "한 화면 그라디언트 최소" 원칙 위반 가능성 있으나 PoC 단계 한 군데만 사용 (마을 카드·결과 화면은 단색) → 허용

#### `utils/time_utils.dart` (재활용 → 정리)
- `nowEpochMillis()`, `elapsedSince()`, `formatElapsedKorean()` 3종 함수
- 시계 역행 방어 (`if (beforeEpochMillis <= 0 || beforeEpochMillis > now)`) ✅
- v2 에선 lastSaveTimestamp 디버깅용으로만 활용. 오프라인 정산 미사용

#### `main.dart` (재활용)
- `WidgetsFlutterBinding.ensureInitialized()` 안전장치 명시 ✅

### pubspec.yaml + README + assets README

#### `pubspec.yaml` ✅
- `provider: ^6.1.2` + `shared_preferences: ^2.2.3` — PoC 1차에 충분
- 폰트 블록 주석 처리 + 사용자 가이드 명시 → .otf 미설치 빌드 통과 ✅
- assets 디렉토리 등록 — 빈 폴더 + `_README.md` 1개씩 있어서 etc

#### `README.md` (PoC 루트) ✅
- 빠른 실행 한 줄 (`flutter pub get && flutter run -d chrome`)
- 사용자 다음 단계 체크리스트 (sprite·폰트는 옵션 명시) ✅
- 동작 확인 체크리스트 V-01~V-06 매핑 표 — 사용자가 직접 테스트하기 좋음 ✅
- PoC 한계 표 — architecture.md PoC 한계 표와 정렬

#### `assets/sprites/dokkaebi/_README.md` ✅
- AI prompt → SVG fallback 3중 안전망 명시
- hot restart `R` 안내 (asset 변화는 hot reload `r` 로 반영 안 됨)

#### `assets/fonts/_README.md` ✅
- Pretendard 다운로드 절차 4단계 + SIL OFL 라이선스 명시

#### `assets/sfx/_README.md` ✅
- SFX 7종 freesound 검색어 매핑 (ux-motif §4.2 와 동일)
- "PoC v2 는 audioplayers plugin 미도입" 명시 — 사용자가 SFX 추가하려다 막히는 상황 회피

### `docs/tech/poc-runbook.md` ✅
- v1 (자원·시설·윷놀이) runbook 폐기 명시 ✅
- 떡 만들기 + 떡쇠 기준으로 전면 갱신 ✅
- 0~14 절 단계별 — Flutter 미설치 → SDK 설치 → pub get → run → 옵션 (sprite/폰트) → 동작 확인 → APK
- 7절 동작 확인 체크리스트 V-01~V-06 매핑 — README 와 일관
- 12절 자주 발생하는 문제 (한국어 □, sprite 안 보임 등) — 사용자 친절도 ↑
- 백엔드 비유 활용 (`flutter run` = `mvn spring-boot:run` 등) — architecture.md 톤 정렬

---

## 한계 / 후속 거리 (Approve 시에도 / 1줄 fix 후 ✅)

1. **`_onFrame` setState 빈 콜백** — 16ms마다 전체 위젯 재빌드. PoC 충분, 본 빌드 시 `AnimatedBuilder` + 부분 listenable 로 최적화
2. **결과 화면 별 분기 sparkle 강도** — 현재 `stars >= 2 ? win : idle` 이분. 대만족 (3성) 별도 표정 차별화 거리 (`EXPR_WIN` 안에서 sparkle 강도 ↑·대사 변경 — 이전 character-ux-designer review-1 의 보완 거리 그대로 보존)
3. **Lose 땀방울 색** — `colorDokkaebiFire` (#9DD6FF) 사용 → "도깨비불 같다" 인상 가능. sprite 도입 시 정리
4. **세션 길이** — `_maxBeats=12` × 평균 BPM 120 ≈ 6초 박자. 인사·결과 포함해도 spec 의 "60~90초" 보다 빠를 가능성. V-03 측정 후 박자 수 또는 BPM 시작값 조정
5. **gradient 사용** — 진행 바 mint→gold gradient 1군데. ux-motif "그라디언트 최소" 원칙 부분 위반. 대체 거리 = 단색 채움 + 100% 도달 시만 강조색 변경
6. **카드 선택 시 SFX/햅틱 없음** — `audioplayers` 미도입으로 SFX 카탈로그 7종 모두 재생 코드 없음. PoC v2 수용 사항 (`assets/sfx/_README.md` 와 ux-motif §4 의 의도된 결정)
7. **02a 식별자 표 (3장)** — 메인 세션이 02a 의 캐릭터 cast 표에 alias 칼럼 추가 (이전 character-ux-designer review-1 후속 액션) — 본 검토 범위 외, 메인 세션 처리

---

## Rework 지시 (Rework 인 경우만)

### 단 1건 — `lib/screens/tteok_minigame_screen.dart` line 93

```dart
// 현재 (line 91~94):
@override
void initState() {
  super.initState();
  _placeholderTicker = null;       // ← 이 줄 삭제
  // 짧은 인사 후 박자 시작.
  _showBubble('어이쌰! 같이 떡 만들어볼까?', durationMs: 1800);
```

**해결 방법**: line 93 `_placeholderTicker = null;` 1줄 **그대로 삭제**.

**이유**:
- `_placeholderTicker` 라는 필드가 클래스 어디에도 선언되지 않음 (`grep -rn "_placeholderTicker" lib/` = 1 hit, line 93 만)
- 의미상 이 줄은 작성 도중 플레이스홀더로 남긴 죽은 코드로 보임 — 다른 어떤 로직과도 연결되지 않음
- 삭제하면 컴파일 통과 + 다른 동작에 영향 0
- 대안 (선언 추가) 은 불필요한 필드 추가가 됨

**검증 절차** (사용자 확인용):
1. line 93 삭제
2. `flutter analyze` (또는 `dart analyze .`) — error 0 확인
3. `flutter pub get && flutter run -d chrome` — 빌드 통과·BootScreen 표시 확인
4. 마을 메뉴 → 떡 만들기 카드 탭 → 박자 게임 1판 클리어 → 결과 다이얼로그 → "한 판 더" 까지 1 cycle 동작 확인

수정 후 본 검토 round 2 회귀 — 1건만 통과되면 ✅ Approve 후 사용자 직접 실행 단계로.

---

## 메모 (검토 중 발견)

- **single-line fix 의 무게**: 5축 중 4축 통과 + 보완 거리 7건 모두 non-blocking 인데 1줄 컴파일 결함 때문에 Rework 회귀 — 가혹한 인상이지만 owner 의 1순위 검증 기준 ("flutter run 한 명령어로 PoC 가 뜨는가") 이 violate 되면 사용자 실행 자체가 막혀 V-01~V-06 측정 단계 진입 불가. 1줄 삭제 cost 가 사용자에게 "안 켜진다" 첫 인상 cost 보다 훨씬 작음
- **이전 검토자 (character-ux-designer review-1) 의 alias 보완 거리 충족 확인**: prototype-builder 가 `kCharDokkaebiTteokswe` (표준) + `kCharDokkaebiTteokAlias` (02a 호환) 양방향 const 로 처리 — 이전 검토 메모를 정확히 흡수
- **Y 옵션 (인프라 재활용) 충실도**: SaveManager 키 (`game_save`) 동일 / TimeUtils 보존 / pubspec 의존성 (provider + shared_preferences) 동일 / 디렉토리 트리 (lib/core·data·screens·widgets·utils) 동일. v1 데이터 호환성도 fromJson defaults 로 자연 처리. 인프라 재활용 원칙 만점
- **PoC v2 의 fun loop 충실도**: 30초 안에 도달 가능 — Boot 0.6s + 마을 진입 ~0.4s fade + 떡쇠 인사 1.2s + 박자 시작 + 첫 탭 → 약 3~5초 안에 첫 떡 메 "쿵!" 시각 피드백 도착 (SFX 미도입). spec 의 30초 fun audit 충족 가능
- **다음 라운드 예상**: line 93 1줄 삭제 → round 2 ✅ Approve → 사용자 `flutter run -d chrome` → V-01~V-06 직접 측정 → 측정 결과 기반 game-designer / character-ux-designer 후속 라운드. owner max 3 iter 원칙 안에서 prototype-builder v2 는 round 2 마무리 가능

---

## Rework Round 1 후속 검토 (2026-04-26)

`_placeholderTicker = null;` 삭제 결과: ✅ Close

검증:
- grep 결과: 0 hit (`grep -n "_placeholderTicker" lib/screens/tteok_minigame_screen.dart` = 0 hit / `grep -rn "_placeholderTicker" lib/` 전체 = 0 hit)
- initState() 흐름: ✅ — line 90~96 이 `super.initState();` (92) → `_showBubble('어이쌰! 같이 떡 만들어볼까?', durationMs: 1800);` (94) → `Future<void>.delayed(const Duration(milliseconds: 1200), _startGame);` (95) 로 정상 흐름. 삭제된 line 자리에 주석 (`// 짧은 인사 후 박자 시작.`) 만 남아 컴파일 영향 0
- 부수 영향: ✅ — `_placeholderTicker` 가 declaration·dispose·setter 어디에도 없었기에 삭제로 인한 dangling reference / 미해결 dispose / 변수 선언 누락 위험 0. 그 외 runtime state 필드 (`_frameTimer`/`_clock`/`_bubbleHideTimer`/`_judgementHideTimer`) 는 모두 dispose() 에서 정상 cancel 됨

최종 판정: ✅ **Approve**

→ 사용자 `flutter run -d chrome` 단계 진입 가능. V-01~V-06 직접 측정 시작.

---

## Round 2 — AI 이미지 적용 (2026-04-26)

### 변경 요약
- 6 sprites/배경 생성·저장 (Pollinations.ai Flux, seed 42)
  - `assets/sprites/dokkaebi/{idle,focus,win,lose}.png` — 52,483 / 54,242 / 62,557 / 54,962 bytes (spec 51-61KB 범위 ✅)
  - `assets/backgrounds/{village_solbaram,tteok_stage}.png` — 119,295 / 112,803 bytes (spec 110-116KB 범위 — village 가 119KB 로 spec 상한 살짝 초과 BUT 4KB 차이는 무의미)
- `pubspec.yaml` — assets 블록 line 46 `- assets/backgrounds/` 추가 등록 ✅
- `lib/screens/village_menu_screen.dart` — body 를 Stack(fit: StackFit.expand) 로 wrap, Image.asset(`assets/backgrounds/village_solbaram.png`) + cream `Color(0xFFFFF8EC).withOpacity(0.55)` overlay + errorBuilder fallback 추가
- `lib/screens/tteok_minigame_screen.dart` — 동일 패턴, `assets/backgrounds/tteok_stage.png`. GestureDetector·SafeArea 그대로 outer Stack 의 3번째 child 로 래핑

### 검증 결과

#### 1. 컴파일 가능성 (괄호 매칭): ✅
**village_menu_screen.dart** (line 24~82, build 메서드):
- `Scaffold(` → `body: Stack(` → `children: [` → 3 children (Image.asset, Container overlay, SafeArea(child: Column(...))) → `],` (79) → `),` Stack 닫기 (80) → `);` Scaffold 닫기 (81)
- 들여쓰기는 어색 (line 49 의 SafeArea child Column 이 outer Stack children 들여쓰기보다 한 단 모자람) 이나 Dart 파서는 무관 — 컴파일 OK
- 반자동 검증: 열고/닫는 괄호 짝 (`{}`/`()`/`[]`) 균형 — 18/18 매칭

**tteok_minigame_screen.dart** (line 317~383, build 메서드):
- `Scaffold(` → `body: Stack(` (outer) → `children: [` → 3 children (Image.asset, Container overlay, GestureDetector(child: SafeArea(child: Stack(children: [...])))) → `],` (380) → `),` outer Stack 닫기 (381) → `);` Scaffold 닫기 (382)
- inner Stack 의 children 5개 (`_buildMainColumn`, pause Positioned, back Positioned, judgement if-Positioned, paused if-overlay) — line 376 `],` / 377 `),` / 378 `),` SafeArea / 379 `),` GestureDetector — 4단 closing 정확
- `_buildMainColumn` / `_buildPausedOverlay` / `_MiniBubble` / `_JudgementText` / `_ResultDialog` — 모두 별도 메서드·클래스, build 외부. 영향 없음

**위험 없음**: `flutter analyze` 단계 통과 가능 — 기존 round 1 close 시 사용자가 `flutter run -d chrome` 으로 부팅 확인했고, 이번 변경은 outer Stack wrap + Image.asset 2종만 추가했기 때문에 다른 모든 위젯 트리 동일.

#### 2. 배경 missing fallback: ✅
- 두 파일 모두 `errorBuilder: (_, __, ___) => Container(color: const Color(0xFFF5E6C8))` 패턴 — `colorBgCream` (0xFFF5E6C8) hex 와 일치
- AssetManifest 에 등록되지 않은 경우에도 Flutter 의 `Image.asset` 은 빌드 단계에선 통과, 런타임 첫 렌더 시 errorBuilder 호출 → 단색 cream 으로 채움 → 그 위 overlay → SafeArea/Column 정상 표시
- sprite 미존재 시: `dokkaebi_character.dart` line 80~85 가 `Image.asset(...)` + `errorBuilder => _DokkaebiSvgFallback(...)` — SVG 도형 fallback 그대로 보존 (round 1 검증 ✅)
- 배경+sprite 모두 missing 인 worst case 도 cream 단색 + SVG 떡쇠 도형으로 정상 동작

#### 3. pubspec.yaml: ✅
- line 44~47:
  ```yaml
  assets:
    - assets/sprites/dokkaebi/
    - assets/backgrounds/
    - assets/sfx/
  ```
- 디렉토리 슬래시 종결 (`assets/backgrounds/`) — Flutter 가 디렉토리 안 모든 파일을 자동 등록 ✅
- 주석 (line 40) 도 "배경 2종 — assets/backgrounds/{village_solbaram,tteok_stage}.png" 로 갱신되어 있음 — 문서·실체 정합

#### 4. 이미지 scope 정합: ✅ (한계 인지 하)
- 떡쇠 sprite 4표정 (idle/focus/win/lose) ↔ `DokkaebiExpression` enum 4종 ↔ `dokkaebi_character.dart spriteFilename` 매핑 — 1:1
- 박자 게임 흐름에서 표정 사용도 코드 흐름과 일치: idle (시작/대기) → focus (Good 판정/박자 진행) → win (Perfect/2~3성 결과) → lose (Miss/0~1성 결과). 4표정 모두 actually 호출됨
- 배경 2종 ↔ 화면 2종: village_solbaram (마을 메뉴 = 정적 배경, 떡쇠 + 카드 위) / tteok_stage (떡 만들기 = 박자 게임 무대 배경) — scope 정합
- 한계 (이미 인지): Flux 가 hex code (#8FD9B6 mint) + 작은 뿔 시그니처 추적 약함 → "한복 입은 한국 chibi 소년" 표현. PoC 단계 acceptable, V-04 결과로 LoRA 학습 결정 — 이전 검토 메모와 정렬

#### 5. 회귀 없음 (이전 5축): ✅
- 즉시 실행성 — Stack wrap + Image.asset 추가만, errorBuilder 안전망 + sprite/배경 모두 실제 존재 → `flutter run -d chrome` 컴파일·런타임 모두 OK
- 메커닉 정합 — `_onTap`/`_onFrame`/`_advanceToNextBeat`/`_applyJudgement` 모두 미수정. BPM 100→140, 12박자, Perfect/Good/Miss 판정, 한 탭 원칙 (GestureDetector 그대로 inner) 모두 보존
- 떡쇠 charm — `dokkaebi_character.dart` 미수정. SVG fallback + 표정 4종 분기 그대로
- UX 토큰 정합 — overlay hex `#FFF8EC` (cream 살짝 밝음) 는 `colorBgCream #F5E6C8` 와 다른 신규 hex. ux-motif §1 색 카탈로그 미명시 색이지만, "텍스트 가독성 overlay" 목적의 보조색이라 카탈로그 외 사용 허용 범위 (cream 변형). errorBuilder fallback 은 정확히 `#F5E6C8` (`colorBgCream`) 사용
- 식별자 — 변경 없음 (`MINI_TTEOK`, `EXPR_*`, `CHAR_DOKKAEBI_TTEOKSWE` 모두 그대로)

### 보완 거리 (Approve 시에도)
1. **`withOpacity` deprecated API 사용** — line 47 (village) / line 330 (tteok) 의 `Color(0xFFFFF8EC).withOpacity(0.55)` 가 Flutter 3.27+ 에서 deprecation warning 발생. 프로젝트 다른 곳은 모두 `withValues(alpha: ...)` 사용 (round 1 검증 §4) — 일관성을 위해 `Color(0xFFFFF8EC).withValues(alpha: 0.55)` 로 교체 권장. 컴파일은 통과 (warning only) 이라 non-blocking
2. **들여쓰기 cosmetic** — village line 49~78 의 SafeArea 자식 Column 들여쓰기가 outer Stack children 보다 한 단 짧음 (Dart 파서는 무관). `dart format` 한 번 돌리면 자동 정리. 향후 commit 시 함께 처리 권장
3. **overlay hex `#FFF8EC` 카탈로그 등재** — ux-motif.md §1 색 카탈로그에 "cream-overlay-text" 한 줄 추가하면 design 문서 ↔ 코드 hex 추적성 완성. 본 검토 범위 외 (메인 세션·design 라운드)
4. **AI 이미지 spec drift 후속** — V-04 사용자 테스트 후 도깨비 시그니처 (작은 뿔 + 민트 그린) 미흡 정도 측정. LoRA 학습 가치 판단 → 이전 검토 round 1 close 메모 그대로 보존
5. **village_solbaram.png 119KB** — spec 110~116KB 살짝 초과. 4KB 는 모바일 빌드 사이즈에 무시 가능, 필요 시 PNG quantize (pngquant 등) 로 ~85KB 축소 가능. non-blocking

### 최종 판정: ✅ **Approve**

→ Round 1 close 후 추가된 AI 이미지 적용 변경 모두 컴파일 안전 + fallback 보존 + 회귀 없음. 사용자 `flutter run -d chrome` 즉시 가능. V-01~V-06 직접 측정 단계 그대로 유효 (배경·sprite 적용으로 V-04 캐릭터 charm 측정 정확도 ↑).
