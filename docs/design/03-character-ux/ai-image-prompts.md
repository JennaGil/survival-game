# AI 이미지 prompt — 복붙 가능한 캐릭터·배경 spec

> Phase 2.5 / 2026-04-26 작성 — character-ux-designer
> Stable Diffusion / Midjourney / DALL-E 3 / Flux 호환 일반 prompt. 사용자가 그대로 복붙해서 sprite 받을 수 있도록 작성.
> 톤 좌표: cute SD chibi + soft watercolor + Korean folktale + warm cream palette.
> 캐릭터 visual signature 는 `dokkaebi-personality.md` 와 100% 동기화.

---

## 0. 사용 가이드

- **복붙 단위**: 각 prompt 의 `Positive` / `Negative` / `Output ratio` 3 블록을 그대로 복사
- **Midjourney 사용 시**: Positive 뒤에 `--ar 1:1 --niji 6 --stylize 250` 추가 (chibi 톤에 niji v6 가 가장 잘 맞음)
- **Stable Diffusion 사용 시**: 모델 추천 = `Anything V5` / `MeinaMix` / `CounterfeitV3` 같은 anime/chibi 계열. Negative 를 그대로 입력
- **DALL-E 3 사용 시**: Positive 만 입력. Negative 는 "Avoid: ..." 형태로 본문에 붙여서 입력
- **반복 시 seed 고정**: 떡쇠 4표정 4장은 같은 seed 로 변주해야 일관성 유지. SD `seed=42` / MJ `--seed 42` 권장
- **출력 후 작업**: 배경 제거 (remove.bg / Photoroom) → PNG transparent 로 게임에 import

---

## 1. 떡쇠 표정 4종 prompt

### 1.1 떡쇠 `EXPR_IDLE` (대기)

**Positive prompt**:
```
cute SD chibi style, soft watercolor illustration, Korean folktale character,
a friendly young Dokkaebi (Korean goblin) boy with one small rounded horn on forehead,
mint green skin (#8FD9B6), short messy black hair, big round black eyes with single highlight,
pink blush circles on cheeks, gentle relaxed smile with eyes half-closed,
wearing simple traditional hanbok-style vest (navy blue #3A6EA5 with white collar) and short brown pants, straw sandals,
holding a wooden rice cake mallet (warm brown #A0703B) resting on shoulder,
standing pose, both feet planted, calm friendly idle stance,
warm cream background (#F5E6C8) with soft pine green (#6FA38A) accent,
2D illustration, clean line art, flat color with soft shading, child-friendly, kawaii,
character full body shot centered
```

**Negative prompt**:
```
dark, scary, horror, evil, demonic, sharp teeth, fangs, blood, weapon, sword,
realistic, photorealistic, 3d render, photograph,
multiple horns, two horns, large horns, devil horns,
adult body, muscular, sexy, mature,
dark colors, black background, gradient sky, sharp gradient,
text, watermark, signature, multiple characters, crowd,
deformed, extra limbs, low quality, blurry
```

**Output ratio**: `1:1 square`, transparent or solid cream `#F5E6C8` background

---

### 1.2 떡쇠 `EXPR_FOCUS` (집중)

**Positive prompt**:
```
cute SD chibi style, soft watercolor illustration, Korean folktale character,
a friendly young Dokkaebi (Korean goblin) boy with one small rounded horn on forehead,
mint green skin (#8FD9B6), short messy black hair, big round black eyes,
pink blush circles on cheeks, mouth slightly rounded in concentration "oh" shape, eyebrows raised in focus,
wearing navy blue (#3A6EA5) hanbok vest with white collar, short brown pants, straw sandals,
holding a wooden rice cake mallet (warm brown) raised above head with both hands gripping firmly, ready to strike pose,
slight forward lean, focused intense but cute expression,
warm cream background (#F5E6C8), motion lines around mallet (subtle),
2D illustration, clean line art, flat color soft shading, child-friendly, kawaii,
character full body shot centered, dynamic ready-to-pound pose
```

**Negative prompt**:
```
dark, scary, horror, evil, angry frown, aggressive, hostile, sharp teeth,
realistic, photorealistic, 3d render, photograph,
multiple horns, two horns, devil horns, adult body, muscular, sexy,
dark colors, black background, sharp gradient,
text, watermark, signature, multiple characters,
deformed, extra limbs, low quality, blurry
```

**Output ratio**: `1:1 square`, transparent or solid cream background

---

### 1.3 떡쇠 `EXPR_WIN` (성공)

**Positive prompt**:
```
cute SD chibi style, soft watercolor illustration, Korean folktale character,
a friendly young Dokkaebi (Korean goblin) boy with one small rounded horn on forehead,
mint green skin (#8FD9B6), short messy black hair, big round black eyes curved into happy crescent moon shape,
pink blush circles on cheeks, big bright open-mouth smile showing slight teeth, joyful expression,
wearing navy blue hanbok vest with white collar, short brown pants, straw sandals,
both arms raised up in cheering pose "banzai" gesture, wooden mallet held in one hand triumphantly,
slight upward jump motion (feet just leaving ground),
yellow gold sparkles (#FFD96B) around the horn tip and around the character,
warm cream background (#F5E6C8) with subtle gold sparkle particles,
2D illustration, clean line art, flat color soft shading, child-friendly, kawaii, celebration mood,
character full body shot centered
```

**Negative prompt**:
```
dark, scary, horror, evil, sad, crying, tears, frown,
realistic, photorealistic, 3d render, photograph,
multiple horns, two horns, devil horns, adult body, muscular, sexy,
dark colors, black background, sharp gradient,
text, watermark, signature, multiple characters,
deformed, extra limbs, low quality, blurry
```

**Output ratio**: `1:1 square`, transparent or solid cream background

---

### 1.4 떡쇠 `EXPR_LOSE` (실패, 격려 톤)

**Positive prompt**:
```
cute SD chibi style, soft watercolor illustration, Korean folktale character,
a friendly young Dokkaebi (Korean goblin) boy with one small rounded horn on forehead,
mint green skin (#8FD9B6), short messy black hair, big round black eyes glancing sideways with mild surprise,
pink blush circles on cheeks, mouth in small downward "v" shape (tiny pout, not sad), small sweat drop sprite floating above head,
wearing navy blue hanbok vest with white collar, short brown pants, straw sandals,
shoulders slightly shrugged in "oops" posture, wooden mallet held loosely in one hand pointing down,
expression is gently embarrassed but cheerful (not crying, not actually sad — this is a "let's try again" face),
warm cream background (#F5E6C8) with soft peach (#E89A8A) accent (not red),
2D illustration, clean line art, flat color soft shading, child-friendly, kawaii, encouraging mood,
character full body shot centered
```

**Negative prompt**:
```
dark, scary, horror, evil, deeply sad, crying tears, sobbing, depressed, anguish, despair,
red dominant, blood, angry, aggressive,
realistic, photorealistic, 3d render, photograph,
multiple horns, two horns, devil horns, adult body, muscular, sexy,
dark colors, black background, sharp gradient,
text, watermark, signature, multiple characters,
deformed, extra limbs, low quality, blurry
```

**Output ratio**: `1:1 square`, transparent or solid cream background

> **주의**: Lose 표정은 "다시 해보자" 격려 톤. 진짜 슬픔 X. Negative 에 `crying tears, sobbing, despair` 명시 필수.

---

## 2. 까치 idle prompt

### 2.1 까치 `EXPR_IDLE_BLINK` (대기)

**Positive prompt**:
```
cute SD chibi style, soft watercolor illustration, Korean folktale,
a small chibi Korean magpie bird (kkachi), round chubby body proportion 1:1.5,
black-navy feathers (#1F1F2A) on head and back, cream-white belly and wing tips (#F8F4E6),
small triangular orange beak (#F2A33D), big round black eyes with single highlight (matching dokkaebi style),
long rectangular tail feathers (1.2x body length),
standing on one leg balanced pose, one wing slightly raised mid-flap,
expression is curious peaceful idle, half-closed eyes,
warm cream background (#F5E6C8),
2D illustration, clean line art, flat color soft shading, child-friendly, kawaii,
character full body shot, small bird sized
```

**Negative prompt**:
```
realistic bird, photorealistic, 3d render, photograph, scary, predator, raven, crow with sharp claws,
dark, horror, evil, blood, sharp talons,
multiple birds, flock, crowded,
text, watermark, signature, deformed, extra limbs, low quality, blurry
```

**Output ratio**: `1:1 square`, transparent or solid cream background

---

## 3. 떡 만들기 미니게임 배경 prompt

### 3.1 절구·떡 메 미니게임 배경

**Positive prompt**:
```
soft watercolor illustration, Korean traditional village (hanok) setting,
foreground: a large wooden mortar (jeolgu) with smooth white rice cake dough inside, placed on a wooden floor,
a wooden rice cake mallet (tteok-mae, warm brown #A0703B) leaning beside the mortar,
background: traditional Korean hanok rooftops (curved tile roof, wooden beams) in soft pastel,
soft pine trees (#6FA38A) and bamboo around, warm cream sky (#F5E6C8) with soft golden hour lighting,
small lantern hanging in upper corner glowing soft yellow (#FFD96B),
no people, empty stage ready for character to be placed,
2D illustration, clean line art, flat color soft shading, child-friendly, peaceful mood,
warm Korean folktale atmosphere, gentle sunlight
```

**Negative prompt**:
```
realistic, photorealistic, 3d render, photograph, modern building, skyscraper,
dark, scary, horror, night, dim lighting, gloomy,
people, characters, animals, crowd,
sharp gradient, neon, cyberpunk, futuristic,
text, watermark, signature, low quality, blurry, deformed
```

**Output ratio**: `9:16 portrait` (모바일 세로 화면) — 배경 프레임 위에 떡쇠 sprite 합성

---

## 4. 마을 화면 배경 prompt — 솔바람골

### 4.1 솔바람골 마을 풍경 (메뉴 wrapper)

**Positive prompt**:
```
soft watercolor illustration, Korean traditional folktale village scene named "Solbaram-gol" (Pine Wind Valley),
a small mountain village with hanok houses (curved tile roofs, wooden beams, paper-screen doors) nestled among soft pine trees (#6FA38A),
foreground: open courtyard area with stone path winding through, small wooden gate (Korean "iljumun" style) on the side,
background: gentle rolling hills, soft mountain silhouettes, warm cream sky (#F5E6C8) with golden hour light, scattered cream-white clouds,
a few subtle mythical Korean folktale touches: a small floating dokkaebi-fire (blue lantern flame #9DD6FF) in mid-air, paper lantern hanging from a tree,
no people, empty peaceful stage ready for characters to be placed,
2D illustration, clean line art, flat color soft shading, child-friendly,
warm peaceful atmosphere, gentle wind feeling, Korean folktale charm,
wide establishing shot, cozy small village mood
```

**Negative prompt**:
```
realistic, photorealistic, 3d render, photograph, modern building, skyscraper, city, urban,
dark, scary, horror, night, dim lighting, gloomy, stormy,
people, characters, soldiers, crowd,
sharp gradient, neon, cyberpunk, futuristic, anime fan service,
chinese architecture, japanese architecture (must be specifically Korean hanok),
text, watermark, signature, low quality, blurry, deformed
```

**Output ratio**: `9:16 portrait` (모바일 세로) 또는 `16:9 landscape` (태블릿용 fallback)

---

## 5. 배치 가이드 (생성 후 작업)

| 단계 | 도구 | 작업 |
|------|------|------|
| 1. 생성 | MJ / SD / DALL-E 3 | 위 prompt 그대로 복붙 → 4~6장씩 생성 → 가장 일관된 1장 선택 |
| 2. 배경 제거 | remove.bg / Photoroom | 캐릭터 PNG transparent 변환 |
| 3. 일관성 검증 | 눈으로 4표정 비교 | 같은 캐릭터인가? 색·비율·뿔 위치 일관? 어긋나면 같은 seed 로 재생성 |
| 4. 게임 import | Flutter `Image.asset` | `assets/characters/tteokswe_idle.png` 등으로 import |
| 5. 표정 swap | Flutter state | `currentExpression` state 따라 4장 sprite swap |

---

## 6. Prompt iteration 팁

- **얼굴 형태 일관성 안 맞을 때**: Positive 끝에 `same character as previous, consistent face` 추가
- **너무 어른스러울 때**: `chibi child proportion, head equals body size` 추가
- **너무 어두울 때**: `bright cheerful warm lighting` 추가 + Negative 에 `dim, dark` 강화
- **한국 정체성 약할 때**: Positive 에 `distinctly Korean folktale, hanok, hanbok pattern` 명시
- **배경이 캐릭터 가릴 때**: `simple solid background, no detailed scenery behind character` 추가

---

## 7. Prompt 개수 요약

| 항목 | 개수 |
|------|------|
| 떡쇠 표정 prompt | 4 |
| 까치 idle prompt | 1 |
| 미니게임 배경 prompt | 1 |
| 마을 배경 prompt | 1 |
| **총 prompt 개수** | **7** |

---

## Fun audit (prompt)

> "1인 개발자가 이 prompt 를 그대로 복붙해서 PoC 빌드에 쓸 sprite 를 받을 수 있는가?"
>
> ✅ Yes. 근거: (a) 모든 prompt 가 4 블록 (Positive / Negative / Ratio) 자기완결 / (b) 색 hex 코드까지 명시 = `dokkaebi-personality.md` 와 100% 동기화 / (c) 4표정 일관성 보장 위해 seed 고정 가이드 명시 / (d) 생성 후 배경 제거·import 까지 5단계 워크플로 명시.

---

## 메모

- **Trade-off 1**: 4표정 캐릭터 일관성은 AI 이미지의 가장 큰 risk. seed 고정 + 같은 prompt skeleton 재사용으로 mitigate. PoC 1차 시도 후 일관성 부족하면 LoRA 학습 (떡쇠 사진 5장 → custom LoRA) 옵션을 본 게임 단계에서 검토
- **Trade-off 2**: DALL-E 3 는 Negative prompt 미지원. Positive 안에 "Avoid: dark, scary..." 형태로 합치는 워크플로 명시. 단, MJ niji v6 또는 SD 가 chibi 톤에 더 잘 맞음
- **Trade-off 3**: 어르신 prompt 미작성 — PoC 등장 미정. 본 게임 단계에서 추가
- **후속 거리**: 떡쇠 4표정 sprite 일관성 측정 후 LoRA 학습 여부 결정. 결과 화면 일러 (별 1~3개) 별 prompt 추가 결정
- **저작권**: AI 생성 이미지 상업 이용 가능 여부는 도구별 약관 확인 필수 (MJ Pro 플랜 = 상업 OK, SD = 모델 라이선스 확인, DALL-E 3 = OpenAI 약관). PoC 단계에선 placeholder 로 사용, 정식 출시 전 라이선스 정리
