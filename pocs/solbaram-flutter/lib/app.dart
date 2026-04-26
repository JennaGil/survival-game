import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/affection_manager.dart';
import 'core/score_manager.dart';
import 'screens/boot_screen.dart';
import 'screens/tteok_minigame_screen.dart';
import 'screens/village_menu_screen.dart';
import 'theme/app_theme.dart';

/// 앱 루트.
///
/// PoC v2 (`02a-poc-gdd.md` 기준):
/// - 자원·시설 Provider 제거
/// - ScoreManager + AffectionManager 만 등록
/// - 라우트 3종: `/` Boot / `/village` 마을 메뉴 / `/tteok` 떡 만들기
/// - 화면 전환은 ux-motif.md §3.3 INTERACTION_SCREEN_FADE 적용 (FadeTransition)
class SolbaramApp extends StatelessWidget {
  const SolbaramApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // 1. ScoreManager — 점수·완료 미니게임 누적.
        ChangeNotifierProvider<ScoreManager>(
          create: (_) => ScoreManager(),
        ),
        // 2. AffectionManager — ScoreManager 의존. ProxyProvider 로 주입.
        ChangeNotifierProxyProvider<ScoreManager, AffectionManager>(
          create: (ctx) => AffectionManager(ctx.read<ScoreManager>()),
          update: (ctx, sm, prev) => prev ?? AffectionManager(sm),
        ),
      ],
      child: MaterialApp(
        title: '솔바람골',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.buildTheme(),
        // 라우팅: PageRouteBuilder 로 fade transition 적용.
        onGenerateRoute: _onGenerateRoute,
        initialRoute: '/',
      ),
    );
  }

  Route<dynamic>? _onGenerateRoute(RouteSettings settings) {
    final builder = switch (settings.name) {
      '/' => (BuildContext _) => const BootScreen(),
      '/village' => (BuildContext _) => const VillageMenuScreen(),
      '/tteok' => (BuildContext _) => const TteokMinigameScreen(),
      _ => null,
    };
    if (builder == null) return null;
    return PageRouteBuilder(
      settings: settings,
      // ux-motif.md §3.3 — 0.5초 fade.
      transitionDuration: const Duration(milliseconds: 400),
      reverseTransitionDuration: const Duration(milliseconds: 250),
      pageBuilder: (ctx, _, __) => builder(ctx),
      transitionsBuilder: (_, animation, __, child) =>
          FadeTransition(opacity: animation, child: child),
    );
  }
}
