import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/building_manager.dart';
import 'core/resource_manager.dart';
import 'screens/boot_screen.dart';
import 'screens/village_screen.dart';
import 'screens/yutnori_screen.dart';

/// 앱 루트.
///
/// - [MultiProvider] 로 [ResourceManager], [BuildingManager] 를 전역 등록
///   (= Spring `@Configuration` 의 `@Bean` 모음).
/// - 라우트 3종: `/` = Boot, `/village` = 마을, `/yutnori` = 윷놀이.
/// - 테마: 따뜻한 크림 색조 (#F5E6C8) — 단순귀엽심플 톤.
class SolbaramApp extends StatelessWidget {
  const SolbaramApp({super.key});

  static const Color kCreamBackground = Color(0xFFF5E6C8);
  static const Color kAccentBrown = Color(0xFF8B5A2B);
  static const Color kAccentRed = Color(0xFFC0392B);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // 1. ResourceManager — Timer.periodic 으로 1초마다 자원 누적.
        ChangeNotifierProvider<ResourceManager>(
          create: (_) => ResourceManager()..start(),
        ),
        // 2. BuildingManager — ResourceManager 의존. ProxyProvider 로 주입.
        ChangeNotifierProxyProvider<ResourceManager, BuildingManager>(
          create: (ctx) => BuildingManager(ctx.read<ResourceManager>()),
          // ResourceManager 는 단일 싱글턴이므로 update 시 prev 재사용.
          update: (ctx, rm, prev) => prev ?? BuildingManager(rm),
        ),
      ],
      child: MaterialApp(
        title: '솔바람골',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          scaffoldBackgroundColor: kCreamBackground,
          colorScheme: ColorScheme.fromSeed(
            seedColor: kAccentBrown,
            brightness: Brightness.light,
            surface: kCreamBackground,
          ),
          appBarTheme: const AppBarTheme(
            backgroundColor: kAccentBrown,
            foregroundColor: Colors.white,
            centerTitle: true,
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: kAccentRed,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          textTheme: const TextTheme(
            bodyMedium: TextStyle(fontSize: 16),
            titleLarge: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
        ),
        initialRoute: '/',
        routes: {
          '/': (ctx) => const BootScreen(),
          '/village': (ctx) => const VillageScreen(),
          '/yutnori': (ctx) => const YutnoriScreen(),
        },
      ),
    );
  }
}
