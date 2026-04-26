import 'package:flutter/material.dart';

import 'app.dart';

/// 솔바람골 PoC entry point.
///
/// `flutter run -d chrome` 으로 실행. 모든 셋업은 [SolbaramApp] 에서.
void main() {
  // Flutter binding 초기화 — shared_preferences 같은 plugin 이 runApp 전에
  // 호출되는 경우를 위해 명시 (PoC 에선 BootScreen.initState 에서 비동기로
  // 호출하므로 사실 없어도 동작하지만, 안전장치).
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SolbaramApp());
}
