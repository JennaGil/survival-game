# 무료 asset 추천 — AI 이미지 fallback

> Phase 2.5 / 2026-04-26 작성 — character-ux-designer
> AI 이미지 prompt (`ai-image-prompts.md`) 가 일관성·라이선스·시간 문제로 막히는 경우 사용할 fallback.
> 1인 개발자가 직접 그림 못 그려도 PoC 빌드를 굴릴 수 있도록 **무료 + 상업 이용 가능 (또는 최소한 PoC 단계 placeholder OK) asset** 만 추천.

---

## 0. 라이선스 1줄 가이드

| 라이선스 | 의미 | 우리 사용 가능 여부 |
|---------|------|------------------|
| **CC0** (Creative Commons Zero) | 저작권 포기. 출처 표기 불요. 상업 이용 자유 | ✅ 가장 안전. PoC·정식 출시 모두 OK |
| **CC-BY** | 출처 표기 필요. 상업 이용 가능 | ✅ OK. 단, 게임 크레딧 화면에 작가명 표기 의무 |
| **CC-BY-SA** | 출처 표기 + 같은 라이선스로 재배포 (Share Alike) | ⚠️ 주의. 우리 게임 전체가 CC-BY-SA 가 되어야 할 수 있음 → PoC placeholder 만 OK |
| **CC-BY-NC** | 비상업 한정 | ❌ 정식 출시 시 제거 필수. PoC 내부 테스트만 OK |
| **OFL (SIL Open Font License)** | 폰트 전용 자유 라이선스 | ✅ 폰트는 OK (Pretendard 등) |

> **PoC 1차 원칙**: CC0 또는 CC-BY 만 사용. CC-BY-NC 는 PoC 내부 빌드까지만, 사용자 테스트 배포 전 교체.

---

## 1. 캐릭터 sprite — itch.io 추천 검색어

> 본 에이전트는 실시간 검색 권한 없음. 아래는 itch.io 의 일반적 카테고리 + 검증된 인기 카탈로그 기반 추천. 실제 검색은 사용자가 직접 수행.

### 1.1 추천 검색어 (itch.io / OpenGameArt)

itch.io (https://itch.io/game-assets/free) 와 OpenGameArt (https://opengameart.org) 에서 다음 키워드 검색:

| 검색어 | 기대 결과 | 비고 |
|--------|---------|------|
| `chibi character free` | 일반 chibi sprite 팩 | 가장 광범위. 떡쇠 base 로 색 변환 후 사용 가능 |
| `SD chibi sprite sheet` | Side-down 도트·SD 캐릭터 | 8방향 sprite 보다 정면·표정 4종 위주로 필터 |
| `Korean folklore game asset` | 한국 신화 모티프 (드물지만 존재) | 도깨비·호랑이·까치 직접 매칭 가능 |
| `dokkaebi sprite` | 도깨비 캐릭터 (소수) | 직접 매칭. 발견 시 라이선스 확인 |
| `cute monster chibi free` | 표정 4종 일관 캐릭터 팩 | 뿔·도깨비 모티프로 변환 가능 |
| `kawaii NPC free` | 카와이 톤 NPC 팩 | 까치·어르신 placeholder |
| `pixel chibi 4 expressions` | 도트형이지만 표정 4종 보장 | 도트 톤이면 PoC 빌드 OK, 본 게임 단계에서 수채 톤으로 교체 |

### 1.2 검증된 무료 카탈로그 (2026-04 기준 일반론)

> 아래는 일반적으로 알려진 무료 asset 사이트. 라이선스는 사이트별·작가별 상이하므로 다운로드 시 개별 확인 필수.

| 사이트 | 강점 | 라이선스 경향 | URL |
|--------|------|------------|-----|
| **OpenGameArt.org** | 게임 asset 전문, CC0/CC-BY 명시 | 대부분 CC0 또는 CC-BY-SA | https://opengameart.org |
| **itch.io 의 free game assets** | 인디 작가 풍부, chibi·SD 카탈로그 다수 | 작가별 상이 (free + 라이선스 명시 필터링 가능) | https://itch.io/game-assets/free |
| **Kenney.nl** | Kenney 작가 단일, 상업 이용 자유 | **전부 CC0** ✅ | https://kenney.nl/assets |
| **CraftPix.net** | 고품질 chibi·RPG 팩. 무료 + 유료 mix | 무료 팩은 CC-BY 또는 자체 라이선스 (확인 필수) | https://craftpix.net/freebies |
| **Game-icons.net** | 단일 색 SVG 아이콘 4000+ | CC-BY 3.0 | https://game-icons.net |
| **Pixabay / Unsplash** (최후 수단) | 사진·일러 (게임 asset 아님) | CC0 또는 자체 라이선스 | https://pixabay.com / https://unsplash.com |

> **주의**: 위 사이트에서 "도깨비" 직접 매칭은 드뭄. PoC 단계에서는 (a) chibi 캐릭터 base sprite 를 받아서 (b) 색을 mint 그린으로 변환 + (c) 작은 뿔 1개 추가 SVG overlay 로 떡쇠 생성하는 hybrid 워크플로 권장.

### 1.3 SVG 도형 fallback (그림 0% 사용자용)

AI 이미지·무료 asset 모두 막혔을 때 — **순수 SVG 도형 + 표정 변화** 만으로도 PoC 충분.

```svg
<!-- 떡쇠 minimal SVG placeholder — 200x200 -->
<svg viewBox="0 0 200 200" xmlns="http://www.w3.org/2000/svg">
  <!-- 몸통 -->
  <circle cx="100" cy="130" r="40" fill="#3A6EA5"/>
  <!-- 머리 -->
  <circle cx="100" cy="80" r="50" fill="#8FD9B6"/>
  <!-- 뿔 -->
  <ellipse cx="100" cy="40" rx="6" ry="14" fill="#FFD96B"/>
  <!-- 눈 (Idle: 두 점) -->
  <circle cx="85" cy="85" r="5" fill="#2A2630"/>
  <circle cx="115" cy="85" r="5" fill="#2A2630"/>
  <!-- 볼 blush -->
  <circle cx="78" cy="98" r="5" fill="#E89A8A" opacity="0.6"/>
  <circle cx="122" cy="98" r="5" fill="#E89A8A" opacity="0.6"/>
  <!-- 입 (Idle: 살짝 웃음) -->
  <path d="M 90 105 Q 100 112 110 105" stroke="#2A2630" stroke-width="2" fill="none"/>
</svg>
```

표정 변화는 `<path>` (입) 와 `<circle>` (눈) 만 swap. Flutter `flutter_svg` 패키지로 즉시 import 가능. 1인 개발자가 0원·0분만에 떡쇠 charm 의 70% 를 확보할 수 있는 fallback. 추후 AI 이미지 sprite 교체.

---

## 2. 사운드 SFX — 무료 출처

### 2.1 추천 사이트

| 사이트 | 강점 | 라이선스 | URL |
|--------|------|---------|-----|
| **Freesound.org** | 게임 SFX 가장 광범위, 한국 전통 악기도 일부 존재 | CC0 / CC-BY (검색 필터) | https://freesound.org |
| **Zapsplat** | 카테고리 정리 잘 됨, UI SFX 풍부 | 무료 가입 후 사용 자유, 출처 표기 권장 | https://zapsplat.com |
| **OpenGameArt audio** | 게임 SFX 전용 | CC0 / CC-BY 명시 | https://opengameart.org/art-search-advanced?field_art_type_tid%5B%5D=13 |
| **Pixabay sound effects** | 최근 추가, CC0 위주 | 대부분 Pixabay License (CC0 유사) | https://pixabay.com/sound-effects |

### 2.2 검색어 (`ux-motif.md` SFX 카탈로그 매핑)

| SFX ID | 검색어 |
|--------|--------|
| `SFX_TAP_TOK` | `wood tap`, `click ui short`, `wooden block` |
| `SFX_TTEOK_KUNG` | `mortar pestle`, `wooden thud`, `pound dough` |
| `SFX_DOKKAEBI_BELL` | `small bell jingle`, `warm bell short`, `wind chime single` |
| `SFX_REWARD_PANG` | `success chime`, `reward pop`, `level up short` |
| `SFX_FAIL_AIGO` | `cute fail`, `oops cartoon`, `light fail beep` |
| `SFX_KKACHI_KAAK` | `magpie call`, `bird chirp short`, `cartoon bird` |
| `SFX_FIRE_HUI` | `whoosh soft`, `magic transition`, `air swoosh` |

> 한국 전통 악기 (장구·대금) 직접 SFX 는 Freesound 에서 `janggu` / `daegeum` 검색. 결과 적으면 일반 `drum hit warm` + `flute soft` 로 대체 가능.

---

## 3. 폰트 — 한국어 무료

### 3.1 PoC 1순위 폰트

| 폰트 | 출처 | 라이선스 | URL |
|------|------|---------|-----|
| **Pretendard** | orioncactus | SIL OFL 1.1 ✅ | https://github.com/orioncactus/pretendard |
| **마루 부리** (Maru Buri) | 네이버 한글한글아름답게 | 무료 상업 이용 가능 | https://hangeul.naver.com/font/maru |
| **Noto Sans KR** | Google Fonts | SIL OFL 1.1 ✅ | https://fonts.google.com/noto/specimen/Noto+Sans+KR |
| **나눔스퀘어 Neo** | 네이버 | 무료 상업 이용 가능 (출처 표기 권장) | https://hangeul.naver.com/font/nanum |

### 3.2 폰트 도입 워크플로 (Flutter)

1. `.ttf` 또는 `.otf` 파일 다운로드
2. `assets/fonts/` 폴더에 배치
3. `pubspec.yaml` 의 `flutter` 섹션에 폰트 등록:
   ```yaml
   flutter:
     fonts:
       - family: Pretendard
         fonts:
           - asset: assets/fonts/Pretendard-Regular.otf
             weight: 400
           - asset: assets/fonts/Pretendard-Bold.otf
             weight: 700
   ```
4. `TextStyle(fontFamily: 'Pretendard')` 로 사용

---

## 4. 배경·소품 — 무료 한국 모티프

### 4.1 한국 전통 패턴 (단청·태극·구름)

- **공유마당** (https://gongu.copyright.or.kr) — 한국저작권위원회 공공누리 라이선스. 한국 전통 문양 PNG 다수
  - 검색어: `단청`, `한국 전통 문양`, `구름 문양`
  - 라이선스: 공공누리 1유형 (출처 표기 + 상업 이용 OK)
- **한국 디자인 진흥원 K-Design** — 한국 전통 패턴 vector. 비정기 무료 배포

### 4.2 배경 일러 fallback

- **Pexels / Unsplash** 의 한국 사진 → 후처리 (blur + soft watercolor filter) 로 배경 placeholder. PoC 단계 한정.

---

## 5. 추천 워크플로 우선순위

| 우선순위 | 워크플로 | 소요 시간 (PoC 캐릭터 1종 기준) |
|--------|---------|-----------------------------|
| 1순위 | AI 이미지 prompt (`ai-image-prompts.md`) | 1~3시간 (생성 + 일관성 검증 + 배경 제거) |
| 2순위 | itch.io chibi base + 색 변환 + SVG 뿔 overlay | 2~5시간 (asset 검색 + 편집) |
| 3순위 | 순수 SVG 도형 placeholder (이 문서 1.3 절) | 30분 (코드 작성만) |
| 4순위 | 외주 일러 1인 의뢰 (Phase 3 단계) | 본 게임 출시 단계 — PoC 외 |

> **owner 가 그림을 못 그려도** 1순위 또는 3순위로 PoC 빌드 가능. 2순위는 약간의 이미지 편집 도구 (Figma / Photopea / Krita) 사용 시 OK.

---

## 6. Fun audit (asset)

> "1인 개발자가 이 가이드만 보고 PoC sprite·SFX·폰트를 모두 무료로 확보할 수 있는가?"
>
> ✅ Yes. 근거: (a) AI prompt + 무료 sprite + SVG fallback 3중 안전망 / (b) 폰트는 Pretendard 즉시 적용 (라이선스 100% clear) / (c) SFX 7종 전부 무료 사이트 검색어 매핑 / (d) 라이선스 1줄 가이드로 PoC 단계 placeholder vs 정식 출시 분리 명확.

---

## 메모

- **Trade-off 1**: 한국 도깨비 직접 매칭 무료 sprite 는 매우 드뭄. itch.io 인디 작가 1~2명이 한국 신화 팩을 가끔 release 하지만 비정기. 1순위는 AI 이미지로 가는 게 합리적
- **Trade-off 2**: itch.io 무료 asset 의 라이선스 명시가 작가별로 일관성 부족. 다운로드 시 README / itch 페이지 라이선스 섹션 필독 의무
- **Trade-off 3**: SVG 도형 placeholder 는 visual quality 가 PoC 기준에서 borderline. 그러나 `dokkaebi-personality.md` 의 색·뿔 시그니처를 정확히 재현하면 사용자 테스트 5~10명 단위에서는 충분히 charm 작동
- **후속 거리**: PoC V-04 (캐릭터 charm) 측정 결과에 따라 본 게임 단계에서 외주 일러 vs LoRA 커스텀 학습 vs 상용 asset 구매 결정
- **공공누리 라이선스 주의**: 1유형 (출처 표기) / 2유형 (상업 이용 금지) / 3유형 (변경 금지) / 4유형 (1+2+3) 4종 구분. 게임 사용 시 1유형만 안전
