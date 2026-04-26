# 기술 스택 결정 (01-stack-decision)

> 작성일: 2026-04-26 | tech-architect | 스택 결정 확정 기록 문서
>
> **스택 결정은 이미 완료되었다. 본 문서는 의사결정 근거를 기록·보존하는 목적이다.**

---

## 1. 결정 요약

| 항목 | 결정 |
|------|------|
| **엔진** | Unity 6000.0 LTS (Unity 6 LTS) |
| **언어** | C# |
| **렌더러** | Universal Render Pipeline (URP) — 2D mode |
| **UI 텍스트** | TextMeshPro |
| **Android minSDK** | API 24 (Android 7.0) |
| **Android targetSDK** | API 34 (Android 14) |
| **C# IDE** | JetBrains Rider (권장) / VSCode + C# Dev Kit (대안) |

---

## 2. 평가 매트릭스

> 점수: 1 (매우 나쁨) ~ 5 (매우 좋음) / 가중치 합산 기준

| 평가 기준 | 가중치 | Unity 6 (C#) | Godot 4 (GDScript/C#) | Flutter + Flame (Dart) |
|----------|--------|-------------|----------------------|----------------------|
| Android 출시 toolchain 성숙도 | 30% | **5** | 4 | 3 |
| 1인 개발자 학습 곡선 + 시간 비용 | 25% | 4 | 5 | 3 |
| 단순·귀여운 2D asset 가용성 | 20% | **5** | 3 | 2 |
| PoC 빌드·확인 사이클 속도 | 15% | 4 | 5 | 3 |
| 외주 인력 풀 (art/dev) | 5% | **5** | 3 | 2 |
| 라이선스·런타임 fee 리스크 | 5% | 3 | **5** | 4 |
| **가중 합계** | 100% | **4.40** | 4.10 | 2.80 |

### 점수 산정 근거

**Unity 6 (C#)**
- Android toolchain 5점: Google Play Certified, IL2CPP → DEX 파이프라인 수년 검증, AAB 출력 네이티브 지원, Firebase/Analytics SDK 공식 통합
- 학습 곡선 4점 (5점 미달 이유): C# 은 Java 출신 백엔드 개발자에게 문법적으로 친숙하나, Unity Editor 개념 (씬/오브젝트/컴포넌트 구조) 을 새로 익혀야 함. 그러나 공식 튜토리얼·Unity Learn 학습 자료가 업계 최대
- Asset Store 5점: 2D SD 캐릭터·마을 에셋 수천 종, idle 게임 UI 킷, ScriptableObject 템플릿 등 직접 활용 가능한 에셋 생태계
- PoC 사이클 4점: Play 버튼 하나로 Editor 내 즉시 실행, WebGL 빌드 5-10분, Android APK 10-20분. Godot 보다 약간 느리지만 실용적

**Godot 4 (GDScript/C#)**
- 가장 빠른 PoC iteration, 완전 오픈소스·무료. 단 한국 인디 생태계 내 Unity 대비 레퍼런스·외주 인력이 현저히 적음. Android Vulkan 렌더러가 기기 호환성 이슈 존재 (2025 기준 일부 구형 Android 7.x 기기)

**Flutter + Flame**
- Dart 는 백엔드 개발자에게 낯선 언어. Flame 게임 엔진은 성숙도·생태계 모두 Unity/Godot 에 크게 못 미침. 복잡한 게임 루프 구현 시 프레임워크 자체의 한계에 빠르게 부딪힘

---

## 3. Unity 선택 핵심 근거

### 3-1. 백엔드 개발자 학습 곡선
- C# 은 Java 와 문법 구조(클래스, 인터페이스, 제네릭, async/await)가 매우 유사. Java → C# 전환 비용은 타 언어 대비 최소
- Unity Learn (공식 무료 강좌), 국내 유데미·인프런 강의, YouTube 한국어 튜토리얼 풍부
- "Whiteout Survival" 류 레퍼런스 게임의 한국 인디 클론·참고 프로젝트 대부분 Unity 로 제작 → 소스 참고 가능

### 3-2. Android Toolchain 성숙도
- Google Play 요구사항 (AAB, 64-bit 바이너리, R8 축소, API 34 target) 모두 Unity 공식 지원
- Firebase Crashlytics, Analytics, Remote Config — Unity SDK 패키지로 공식 배포
- CI/CD: GitHub Actions + GameCI Docker 이미지로 headless Android 빌드 가능
- minSDK API 24 설정 시 전 세계 Android 기기 약 96% 커버 (2025 기준)

### 3-3. 2D Asset Store 생태계
- Unity Asset Store 에서 "2D RPG", "village", "idle", "SD character", "Korean" 키워드로 즉시 활용 가능한 에셋 다수
- PoC 단계는 placeholder 에셋으로 구현 → 정식 출시 시 교체 워크플로우가 Asset Store 로 완결
- 도깨비/요괴 2D SD 캐릭터는 직접 의뢰(외주) 또는 AI 생성 후 Unity Sprite 로 import 가능

### 3-4. PoC 빌드 속도
- Editor Play Mode: 코드 수정 → Play 버튼 → 수 초 내 Game 뷰 확인. 가장 빠른 iteration 루프
- Incremental Build: 변경된 씬/스크립트만 재컴파일 (Domain Reload 옵션 off 시 체감 재시작 ~1초)
- Android APK: 처음 빌드 15-20분, 이후 증분 빌드 5-8분

---

## 4. 선택 도구 스펙

### Unity 6000.0 LTS
- 릴리스: 2024년 10월 공식 출시, 2년 LTS 지원 (2026년까지 패치 보장)
- Unity Hub 에서 설치: `Unity 6000.0.x LTS` 검색 → Install
- 필수 모듈 (설치 시 체크):
  - `Android Build Support`
  - `Android SDK & NDK Tools` (자동 번들)
  - `OpenJDK` (자동 번들)

### Universal Render Pipeline (URP) 2D
- 2D 게임 최적화 렌더러: 2D Lights, Pixel Perfect Camera 내장
- URP 를 쓰는 이유: Built-in RP 대비 배치(batching) 최적화, 모바일 GPU 부하 감소
- 프로젝트 생성 시 "2D (URP)" 템플릿 선택

### TextMeshPro
- Unity 기본 Text 컴포넌트 대체. 한국어 폰트 (Noto Sans KR, Nanum Gothic 등) 지원
- Package Manager → `TextMeshPro` 설치 후 Font Asset Creator 에서 한국어 글리프 atlas 생성

### JetBrains Rider (권장 IDE)
- Unity C# 전용 플러그인 내장, 씬·에셋 참조 분석, 실시간 오류 감지
- 연간 구독 유료 (학생/개인 할인 있음)
- 대안: VSCode + `C# Dev Kit` + `Unity` 확장 (무료, 기능 다소 제한)

---

## 5. Android 빌드 타겟

| 항목 | 값 | 비고 |
|------|----|----|
| Minimum API Level | API 24 (Android 7.0) | 전 세계 기기 ~96% 커버 |
| Target API Level | API 34 (Android 14) | Google Play 2024년 요구사항 충족 |
| Scripting Backend | IL2CPP | 64-bit 필수 (Play 정책), ARM64 포함 |
| Architecture | ARM64 + ARMv7 | ARM64 필수, ARMv7 는 구형 기기 호환 |
| Build Format | AAB (.aab) | Play Console 출시 필수 포맷 |
| APK (개발·테스트용) | .apk | sideload / 실기기 테스트용 |

---

## 6. 라이선스·런타임 Fee 현황

> **주의**: Unity 의 라이선스 정책은 2023-2024 에 논란이 있었다. 현재 정리된 상태이나 주기적으로 재확인 필요.

### Unity 6 현행 정책 (2025~2026 기준 지식 기반)
- **Personal (무료)**: 연 매출 \$200,000 이하 / 자금 조달 \$200,000 이하 시 사용 가능. "Made with Unity" 스플래시 화면 표시 의무 없음 (Unity 6 부터 Personal 도 splashscreen 제거 가능)
- **Pro**: 월 \$185 (연 \$2,040). 매출 제한 없음
- **Runtime Fee (2023 논란)**: 2023년 9월 Unity 가 설치당 과금 제도를 발표했다가 개발자 반발로 취소·수정. 최종 결론: **런타임 설치당 fee 는 폐기**, 기존 구독 기반 유지로 복귀 (2024년 공식 확인)
- **1인 개발 PoC 단계**: Personal 플랜으로 충분. 출시 후 매출이 \$200K 초과 시 Pro 업그레이드

### 리스크 기록
- Unity 정책 변경 이력이 있으므로 **본격 출시 전 최신 EULA 직접 확인** 필요
- Godot 는 MIT 라이선스로 완전 무료. 이 점이 Unity 대비 유일한 장기 리스크 항목

---

## 메모

- Unity 6 LTS 의 "Entities (DOTS)" 는 PoC 단계에서 사용하지 않음 — 학습 비용 대비 효과 불명확
- URP 2D 프로젝트 첫 생성 후 `Assets/Settings/` 에 URP 설정 에셋이 자동 생성됨. 수동 삭제 주의
- TextMeshPro 한국어 atlas 생성은 1회 초기 설정 작업 (~30분). 이후 재사용 가능
- JetBrains Rider 학생 라이선스 또는 30일 무료 평가판으로 먼저 사용 후 구매 결정 권장
- **재검토 항목 (본 빌드 시)**: Unity 라이선스 정책 최신본 직접 확인, targetSDK 최신 Play 요구사항 확인 (매년 10월 갱신)
