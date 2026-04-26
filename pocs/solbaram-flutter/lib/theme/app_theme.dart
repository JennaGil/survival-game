import 'package:flutter/material.dart';

/// UX 토큰 정의 + ThemeData.
///
/// 모든 hex 값은 `docs/design/03-character-ux/ux-motif.md` §1 색 팔레트와
/// 100% 동기화. 추가 시 ux-motif.md 도 함께 갱신할 것.
///
/// 폰트는 Pretendard 사용. `pubspec.yaml` 에 `assets/fonts/Pretendard-*.otf`
/// 가 등록되어 있어야 실제 적용. 폰트 파일이 없으면 시스템 fallback 으로
/// 표시되며 동작에는 문제 없음 (PoC 단계 허용).
class AppTheme {
  // -------- 색 토큰 (ux-motif.md §1) --------
  static const Color colorBgCream = Color(0xFFF5E6C8);
  static const Color colorNaturePine = Color(0xFF6FA38A);
  static const Color colorAccentGold = Color(0xFFFFD96B);
  static const Color colorTextInk = Color(0xFF2A2630);
  static const Color colorFailPeach = Color(0xFFE89A8A);

  // -------- 보조 토큰 --------
  static const Color colorDokkaebiMint = Color(0xFF8FD9B6);
  static const Color colorHanbokNavy = Color(0xFF3A6EA5);
  static const Color colorDokkaebiFire = Color(0xFF9DD6FF);

  // -------- 폰트 --------
  static const String fontFamilyPretendard = 'Pretendard';

  /// 글로벌 ThemeData. cream 배경 + Pretendard + ink 텍스트.
  static ThemeData buildTheme() {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: colorBgCream,
      colorScheme: ColorScheme.fromSeed(
        seedColor: colorDokkaebiMint,
        brightness: Brightness.light,
        surface: colorBgCream,
      ),
      fontFamily: fontFamilyPretendard,
      appBarTheme: const AppBarTheme(
        backgroundColor: colorDokkaebiMint,
        foregroundColor: colorTextInk,
        centerTitle: true,
        elevation: 0,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colorHanbokNavy,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontFamily: fontFamilyPretendard,
            fontWeight: FontWeight.w700,
            fontSize: 16,
          ),
        ),
      ),
      // ux-motif.md §3.1 — 탭 ripple = accent gold 40% opacity
      splashColor: colorAccentGold.withValues(alpha: 0.4),
      highlightColor: colorAccentGold.withValues(alpha: 0.2),
      textTheme: const TextTheme(
        // ux-motif.md §6 — 토큰 매핑 cheatsheet
        titleLarge: TextStyle(
          fontFamily: fontFamilyPretendard,
          fontWeight: FontWeight.w700,
          fontSize: 28,
          color: colorTextInk,
        ),
        titleMedium: TextStyle(
          fontFamily: fontFamilyPretendard,
          fontWeight: FontWeight.w700,
          fontSize: 22,
          color: colorTextInk,
        ),
        bodyLarge: TextStyle(
          fontFamily: fontFamilyPretendard,
          fontWeight: FontWeight.w400,
          fontSize: 18,
          color: colorTextInk,
        ),
        bodyMedium: TextStyle(
          fontFamily: fontFamilyPretendard,
          fontWeight: FontWeight.w400,
          fontSize: 16,
          color: colorTextInk,
        ),
        labelLarge: TextStyle(
          fontFamily: fontFamilyPretendard,
          fontWeight: FontWeight.w700,
          fontSize: 18,
          color: colorTextInk,
        ),
      ),
    );
  }

  /// 말풍선 텍스트 (ux-motif.md §6 bubble 토큰).
  static const TextStyle bubbleText = TextStyle(
    fontFamily: fontFamilyPretendard,
    fontWeight: FontWeight.w700,
    fontSize: 18,
    color: colorTextInk,
  );
}
