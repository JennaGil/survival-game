# Full GDD Backlog (Stage C) — 본 게임 후보 한 줄 정리

> Phase 2 / 2026-04-26 작성 — game-designer v2
> PoC (`02a-poc-gdd.md`) 외 모든 항목을 한 줄씩만 기록. 분량 cap = 본문 100줄.
> 각 항목은 PoC 검증 결과 또는 Phase 3/5 후 promote 여부 결정.

---

## 1. 미니게임 카탈로그 후보

- `MINI_DOKKAEBI_WHACK` (도깨비 잡기) — 두더지 잡기 변형. PoC 검증 후 promote 결정 (Stage C 1순위 백로그).
- `MINI_FAN_BREEZE` (부채질) — 풍선·낙엽을 부채로 날리는 박자형. PoC 검증 후 promote 결정.
- `MINI_TIGER_DODGE` (호랑이 피하기) — 좌우 탭 회피. PoC 검증 후 promote 결정.
- `MINI_LANTERN_FLY` (풍등 띄우기) — 한 탭으로 풍등 추진, 바람 흐름 따라가기. PoC 검증 후 promote 결정.
- `MINI_JANGGU_RHYTHM` (장구 리듬) — 좌·우 탭 박자 게임. 떡 만들기와 차별화 위해 Phase 3 후 도입 결정.
- `MINI_MAGPIE_FEED` (까치 먹이주기) — 떨어지는 먹이를 탭으로 정렬. PoC 검증 후 promote 결정.
- `MINI_STAR_CONNECT` (별자리 잇기) — 한국 신화 별자리 (북두칠성·견우직녀) 잇기 퍼즐. Phase 3 UX 후 결정.
- `MINI_DOKKAEBI_FIRE_CATCH` (도깨비불 잡기) — 화면을 떠다니는 도깨비불 탭 수집. Phase 3 후 결정.
- `MINI_TTEOK_GUK` (떡국 끓이기) — Cooking Mama 식 서브 액션 시퀀스 (썰기·끓이기·담기). 떡 만들기 검증 후 확장 결정.

## 2. 캐릭터 cast 확장

- `CHAR_TIGER_HODOL` (호돌 — 호랑이) — 회피·체력형 미니게임 호스트. Phase 3 후 결정.
- `CHAR_MAGPIE_KKACHI` (까치) — 정보·이벤트 알림 NPC. PoC 보조 등장 후 본 게임 promote 결정.
- `CHAR_TOAD_DUKKEO` (두꺼) — 풍선·풍등 미니게임 호스트. Phase 3 후 결정.
- `CHAR_GUMIHO_MIHO` (구미호) — 별자리·신화 퀴즈 미니게임 호스트. Phase 3 후 결정.
- `CHAR_VILLAGE_GRANNY` (삼신할미) — LiveOps 시즌 인트로 NPC. Phase 5 LiveOps 후 결정.
- `CHAR_DOKKAEBI_CREW` (도깨비 4인조 보조 cast) — 협동 미니게임용. Phase 5 후 결정.

## 3. 영웅 시스템 (전투형)

- 영웅 = 미니게임 호스트와 별도 트랙으로 도입할지 여부 미정. 도입 시 영웅 능력치는 미니게임 보너스 점수에만 영향, 수치 P2W 금지. PoC 검증 후 본 게임 GDD 에서 결정.

## 4. 동맹·이웃마을

- `FEATURE_NEIGHBOR_VISIT` (이웃 마을 방문) — 비경쟁 social, 응원 하트 1탭. Phase 3 UX 후 결정.
- `FEATURE_GUILD_OPTIONAL` (동맹 옵션 트랙) — 협동 미니게임 (강강술래 류) 한정 게이트. Phase 5 LiveOps 후 결정.
- `FEATURE_FRIEND_CODE` (친구 코드 초대) — 한국 카카오 패턴. Phase 5 후 결정.

## 5. 메타 진행 시스템

- `META_DOKKAEBI_DEX` (도깨비 도감) — 미니게임 클리어 시 캐릭터 표정 stamp 수집. PoC 검증 후 promote 결정.
- `META_VILLAGE_DECOR` (마을 꾸미기) — 미니게임 보상으로 마을 화면 데코 해제. Phase 3 UX 후 결정.
- `META_SEASON_PASS` (시즌 패스) — 무료/유료 트랙 BM. Phase 5 LiveOps 후 결정.
- `META_DAILY_QUEST` (일일 미션) — 미니게임 N판 / 별 N개. Phase 5 후 결정.

## 6. BM 후보

- `BM_BATTLE_PASS` (시즌 패스) — 월 1회 발행, 무료/유료 트랙. Phase 5 LiveOps 후 결정.
- `BM_COSMETIC_SHOP` (코스메틱 샵) — 캐릭터 스킨·마을 테마·이펙트만 판매. Phase 5 후 결정.
- `BM_REWARDED_AD` (선택형 보상 광고) — 결과 화면에서 보상 2배 옵션. Phase 5 후 결정.
- `BM_VIP_BLACKLIST` (VIP·가챠·자원 직접 판매 금지) — `01-requirements` BM-03/04 와 동일 원칙 유지. Phase 5 변경 금지 항목.

## 7. LiveOps 시즌

- `SEASON_NEW_YEAR` (설 시즌, 1~2월) — 떡국 미니게임 + 설빔 스킨. Phase 5 LiveOps 후 결정.
- `SEASON_DANO` (단오 시즌, 5~6월) — 부채질 미니게임 + 그네 미니게임. Phase 5 후 결정.
- `SEASON_CHUSEOK` (추석 시즌, 8~9월) — 강강술래 협동 미니게임 + 송편 만들기. Phase 5 후 결정.
- `SEASON_DONGJI` (동지 시즌, 11~12월) — 팥죽 만들기 + 풍등 띄우기. Phase 5 후 결정.

## 8. 광고·UA 후보

- 미니게임 1판 = 광고 hook 영상 그대로 사용 (광고-실제 일치 원칙). Phase 5 LiveOps 후 결정.
- 한국어 CS + Discord/Instagram 운영 채널. Phase 5 후 결정.

## 9. 미해결 거리 (PoC 후 우선 결정)

- PoC `MINI_TTEOK` V-06 (재플레이 의향) 결과로 메타 깊이 결정 — 단순 컬렉션 유지 vs 도감·시즌 메타 도입.
- 표정 4종이 충분한 charm 인가 — 부족 시 본 게임에서 표정 6~8종 + 보조 캐릭터 표정 추가.
- 솔로 PvE 100% 가 D7 retention 까지 유지되는가 — PoC 후 데이터 기반 결정.
- 광고-실제 갭 trade-off 정량 데이터 — Phase 5 A/B 데이터 후 결정 (`00-synthesis` 가설 2 인계).

---

## 메모

- 본 backlog 는 PoC 검증 결과 → promote / kill / hold 의 3분할로 정리할 예정. PoC 종료 후 본 파일 업데이트.
- 모든 항목은 `01-requirements` 의 F-CL / F-IP / F-MG / F-SO / BM / LO 섹션과 cross-link 가능. 본 게임 GDD 작성 시 ID 매핑 필요.
- v0 에서 spec heavy 로 다뤘던 시설·자원·영웅 power creep 등은 본 backlog 에서도 의도적으로 한 줄도 안 적음 — 장르가 "미니게임 컬렉션" 으로 재정의되었기 때문.
