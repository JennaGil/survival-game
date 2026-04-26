# UX motif — 색·폰트·인터랙션·사운드 톤 가이드

> Phase 2.5 / 2026-04-26 작성 — character-ux-designer
> PoC 빌드에 즉시 사용 가능한 spec. 모든 토큰은 코드 식별자로 그대로 옮겨 쓸 수 있는 형태.
> 톤 좌표: **카카오프렌즈의 단순 도형 + Cooking Mama 의 따뜻한 색조 + 마리오 파티의 vivid 보상**.

---

## 1. 색 팔레트 (5색 hex)

| 토큰 | hex | 역할·의미 | 출처·근거 |
|------|-----|-----------|----------|
| `COLOR_BG_CREAM` | `#F5E6C8` | **배경** — 따뜻한 cream. 한지 톤, 전연령 친화 | Cooking Mama 의 부엌 톤 + 한국 한지 색 |
| `COLOR_NATURE_PINE` | `#6FA38A` | **자연** — 솔바람골의 솔잎 그린. 마을·숲 배경 액센트 | 한국 소나무 색 + 도깨비 mint (`#8FD9B6`) 와 family 톤 |
| `COLOR_ACCENT_GOLD` | `#FFD96B` | **강조** — 보상·별·sparkle. Win 표현 | 마리오 파티의 vivid 노랑 보상 패턴 + 한국 단청 노랑 |
| `COLOR_TEXT_INK` | `#2A2630` | **텍스트** — 따뜻한 검정 (순검정 X). 가독성 + 잉크 톤 | 한국 먹 색 + WCAG AA 대비 충족 (cream 배경 위) |
| `COLOR_FAIL_PEACH` | `#E89A8A` | **실패·경고** — 부드러운 peach (빨강 X). Lose 표시 | 빨강 = 위협감 → 전연령 위반. peach = "다음 한 번 더" 격려 톤 |

### 1.1 보조 토큰 (자주 쓰이는 secondary)

- `COLOR_DOKKAEBI_MINT` `#8FD9B6` — 떡쇠 피부 (캐릭터 spec 과 동기화)
- `COLOR_HANBOK_NAVY` `#3A6EA5` — 한복 시그니처 (Focus 표정 강조 시)
- `COLOR_DOKKAEBI_FIRE` `#9DD6FF` — 도깨비불 효과 (화면 전환 시)

### 1.2 색 사용 원칙

- 한 화면에 5색 모두 사용 X — 배경 1색 + 캐릭터 (`COLOR_DOKKAEBI_MINT`) + 강조 1색 (3색 룰)
- 그라디언트 최소. 사용 시 같은 색 family 내에서만 (cream → 살짝 어두운 cream)
- 다크 모드 미지원 (전연령·따뜻함 톤 우선)

### Fun audit (색)

> ✅ "사용자가 첫 화면을 보자마자 따뜻함을 느끼는가" — cream 배경 + mint 떡쇠 + gold sparkle = 카카오프렌즈·Cooking Mama 의 검증된 따뜻함 패턴 정렬.

---

## 2. 폰트 (1~2종)

### 2.1 본문·UI 폰트 — `Pretendard`

- **출처**: https://github.com/orioncactus/pretendard (오픈소스)
- **라이선스**: SIL Open Font License 1.1 (상업 이용·재배포 자유)
- **특징**: 한국어 + 영문·숫자 통합. 둥근 sans-serif, 가독성 ↑, 무료 게임에서 가장 많이 채택
- **사용처**: 모든 UI 텍스트 (메뉴·점수·말풍선)
- **weight**: `Regular` (400) + `Bold` (700) 두 종만 (용량 절감)

### 2.2 강조·타이틀 폰트 — `마루 부리` (선택, 옵션)

- **출처**: 네이버 한글한글아름답게 (https://hangeul.naver.com/font)
- **라이선스**: 무료 상업 이용 가능 (네이버 정책 명시)
- **특징**: 손글씨 톤 부리체. 따뜻한 한국 정서. "솔바람골" 타이틀·미니게임 이름에 사용
- **사용처**: 타이틀 / 미니게임 진입 화면 / 결과 화면 큰 텍스트만
- **선택 옵션**: PoC 단계에선 Pretendard Bold 만 써도 충분. 마루 부리는 본 게임 단계에서 도입 결정

### 2.3 폰트 사용 원칙

- 한 화면 내 폰트 종류 ≤ 2
- 영문 폰트 별도 사용 X — Pretendard 가 영문도 처리
- weight 변화 + 크기 변화로 hierarchy 표현 (색은 강조용 1회만)

---

## 3. 마이크로 인터랙션 3종

### 3.1 탭 ripple (`INTERACTION_TAP_RIPPLE`)

- **트리거**: 모든 버튼·캐릭터·미니게임 영역 탭
- **시각**: 탭 포인트에서 반투명 원이 0.3초간 외곽으로 확산 (반지름 0 → 48px, opacity 0.4 → 0)
- **색**: `COLOR_ACCENT_GOLD` `#FFD96B` 50% opacity
- **Flutter spec**: `InkWell` 위젯 + `splashColor: Color(0xFFFFD96B).withOpacity(0.4)` 표준 사용. Material 기본 ripple 곡선 (`Curves.easeOut`) 그대로
- **SFX 동기**: 탭 순간 짧은 "톡" SFX (50ms 이하)

### 3.2 보상 등장 (`INTERACTION_REWARD_POP`)

- **트리거**: 떡 완성 / 별 획득 / 도감 stamp 추가 시
- **시각**: 보상 sprite 가 화면 중앙에서 0.3초간 통통 튀는 scale 애니메이션
  - 0.0초: scale 0.0
  - 0.15초: scale 1.2 (오버슈트)
  - 0.25초: scale 0.95
  - 0.3초: scale 1.0 (정착)
- **Flutter spec**:
  ```dart
  TweenAnimationBuilder<double>(
    tween: Tween(begin: 0.0, end: 1.0),
    duration: Duration(milliseconds: 300),
    curve: Curves.elasticOut, // 통통 튀는 느낌
    builder: (context, value, child) => Transform.scale(scale: value, child: child),
    child: RewardSprite(),
  )
  ```
- **부속 효과**: 보상 sprite 주변에 `COLOR_ACCENT_GOLD` sparkle 3개가 0.6초간 fade out
- **SFX 동기**: 0초에 "팡" + 0.3초에 짧은 종 "딩"

### 3.3 화면 전환 (`INTERACTION_SCREEN_FADE`)

- **트리거**: 마을 화면 ↔ 미니게임 화면 ↔ 결과 화면 전환
- **시각**: 도깨비불 fade — `COLOR_DOKKAEBI_FIRE` `#9DD6FF` 반투명 원이 화면 가운데서 외곽으로 확산하며 다음 화면 페이드 인
  - 0.0~0.3초: 도깨비불 원 scale 0 → 1.5, opacity 0.6 → 0
  - 0.2~0.5초: 다음 화면 opacity 0 → 1
  - 총 길이 0.5초
- **Flutter spec**:
  ```dart
  PageRouteBuilder(
    transitionDuration: Duration(milliseconds: 500),
    pageBuilder: (_, __, ___) => NextScreen(),
    transitionsBuilder: (_, animation, __, child) =>
      FadeTransition(opacity: animation, child: child),
  )
  ```
  + 별도 `Stack` 위에 `DokkaebiFireOverlay` 위젯으로 도깨비불 원 그리기
- **SFX 동기**: 도깨비불 등장 시 짧은 "휘잉" + 도착 시 방울 짤랑

### 3.4 인터랙션 사용 원칙

- 인터랙션 ≤ 0.5초. 길어지면 답답함 ↑
- 동시 트리거 시 우선순위: ripple < reward pop < screen fade (큰 인터랙션이 작은 것 덮음)
- 탭 입력 → 반응 latency ≤ 16ms (60fps 기준 1프레임 안)

### Fun audit (인터랙션)

> ✅ "탭 1회에 즉각 반응이 오는가" — ripple 0.3초 + reward pop 0.3초 + screen fade 0.5초 모두 sub-second. 본능적 fun 충족.

---

## 4. 사운드 톤

### 4.1 전체 oscillator 톤

- **베이스 톤**: 따뜻한 mid-range 단순 oneshot SFX 위주. 음악 BGM 은 **선택적** (PoC 단계에서는 무음 + SFX 만으로 시작 가능)
- **권장 악기 조합**:
  - **장구** (떡 박자) — woody, mid-low, "둥… 둥…" 패턴
  - **방울** (도깨비 시그니처) — warm bell, mid-high, 짤랑
  - **대금** (배경 멜로디, 옵션) — soft flute, low-mid, 페이드 인 평온
- **금지 악기**: 신디 lead, 일렉 기타, 거친 percussion, 8비트 lo-fi (전연령 친화 + 한국 정서 정렬 위반)

### 4.2 SFX 카탈로그 (PoC 빌드 즉시 사용)

| SFX ID | 톤 묘사 | 길이 | 사용처 |
|--------|---------|------|--------|
| `SFX_TAP_TOK` | "톡" — wood block 짧은 mid | 50ms | 탭 ripple |
| `SFX_TTEOK_KUNG` | "쿵!" — 떡 메 절구 내려치는 mid-low thud | 200ms | 떡 만들기 탭 성공 |
| `SFX_DOKKAEBI_BELL` | 짤랑 — warm bell 250~500Hz | 300ms | 떡쇠 등장·Win |
| `SFX_REWARD_PANG` | "팡" + "딩" — 작은 폭죽 + 종 | 600ms | 보상 등장 |
| `SFX_FAIL_AIGO` | "아이고…" + 가벼운 "삐릭" | 400ms | Lose 표정 |
| `SFX_KKACHI_KAAK` | 짧은 "까악" mid-range | 200ms | 까치 환호 |
| `SFX_FIRE_HUI` | "휘잉~" 부드러운 wind | 500ms | 화면 전환 도깨비불 |

### 4.3 사운드 사용 원칙

- 모든 SFX 볼륨 ≤ -6dB (시끄러움 회피)
- 동시 SFX ≤ 2 (mixing 충돌 회피)
- BGM 도입 시 -18dB 이하 + 미니게임 중에는 fade out

---

## 5. 금지 톤 (전연령 위반 시그널)

> **다크 fantasy 색조 / sharp gradient / 시끄러운 효과음 / 빨강 dominant / 사실적 묘사 / 작은 글씨 (≤12pt) / 무음 long delay 모두 금지.** 전연령·단순귀엽심플 톤 위반 1개라도 발견 시 그 화면은 reject.

---

## 6. 토큰 매핑 cheatsheet (개발자용)

```dart
// theme.dart 시작 코드 — Pretendard 적용 + 색 토큰
class GodaeTheme {
  static const Color bgCream      = Color(0xFFF5E6C8);
  static const Color naturePine   = Color(0xFF6FA38A);
  static const Color accentGold   = Color(0xFFFFD96B);
  static const Color textInk      = Color(0xFF2A2630);
  static const Color failPeach    = Color(0xFFE89A8A);
  static const Color dokkaebiMint = Color(0xFF8FD9B6);
  static const Color hanbokNavy   = Color(0xFF3A6EA5);
  static const Color dokkaebiFire = Color(0xFF9DD6FF);

  static TextStyle title  = TextStyle(fontFamily: 'Pretendard', fontWeight: FontWeight.w700, fontSize: 24, color: textInk);
  static TextStyle body   = TextStyle(fontFamily: 'Pretendard', fontWeight: FontWeight.w400, fontSize: 16, color: textInk);
  static TextStyle bubble = TextStyle(fontFamily: 'Pretendard', fontWeight: FontWeight.w700, fontSize: 18, color: textInk);
}
```

---

## 메모

- **Trade-off**: BGM 을 PoC 단계에서 미도입 결정. SFX 만으로도 충분히 charm 작동 + 사용자 테스트 시 SFX 인지율 측정 분리 가능. 본 게임 단계에서 대금 BGM 도입 결정
- **폰트 후보 추가 검토**: `IBM Plex Sans KR` / `Noto Sans KR` 도 무료 + 라이선스 자유. Pretendard 가 게임 사용 빈도 압도적이라 1순위
- **색 대비 검증**: `COLOR_TEXT_INK` (`#2A2630`) on `COLOR_BG_CREAM` (`#F5E6C8`) = WCAG AA 통과 (대비비 약 11:1). 노년 사용자 가독성 확보
- **후속 거리**: PoC 사용자 테스트 후 인터랙션 길이 (0.3초 / 0.5초) 가 답답한지 vs 적정인지 측정. 답답하면 0.2초로 단축
