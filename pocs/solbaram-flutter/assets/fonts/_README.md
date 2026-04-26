# 폰트 채우는 방법

> 이 폴더에 Pretendard 폰트 파일을 배치하면 자동으로 적용됩니다.
> 비어 있어도 앱은 정상 실행 — 시스템 fallback 폰트로 표시.

## 필요한 파일

| 파일명 | weight | 다운로드 |
|--------|--------|----------|
| `Pretendard-Regular.otf` | 400 | https://github.com/orioncactus/pretendard/releases |
| `Pretendard-Bold.otf` | 700 | 같은 링크 |

## 적용 절차

1. https://github.com/orioncactus/pretendard/releases 에서 최신 release zip 다운로드
2. 압축 해제 후 `Pretendard-Regular.otf` / `Pretendard-Bold.otf` 두 파일을 이 폴더에 복사
3. `pubspec.yaml` 의 `flutter:` 섹션 안 `fonts:` 블록 주석을 풀기 (현재 주석 처리됨)
4. `flutter pub get` 후 hot restart (`R` 키)

## 라이선스

SIL Open Font License 1.1 — 상업 이용·재배포 자유. 게임 크레딧에 출처 표기 권장 (의무 X).
