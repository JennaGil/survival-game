import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/score_manager.dart';
import '../theme/app_theme.dart';

/// 부팅 화면.
///
/// PoC v2 흐름 (오프라인 정산 X — 자원 시스템 폐기):
/// 1. ScoreManager.loadFromDisk() — 신규 유저면 빈 데이터.
/// 2. 짧은 splash (~600ms) — 마을 화면으로 즉시 전환.
class BootScreen extends StatefulWidget {
  const BootScreen({super.key});

  @override
  State<BootScreen> createState() => _BootScreenState();
}

class _BootScreenState extends State<BootScreen> {
  String _statusMessage = '솔바람골 깨우는 중...';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _runBootSequence());
  }

  Future<void> _runBootSequence() async {
    final scoreManager = context.read<ScoreManager>();

    setState(() => _statusMessage = '저장된 데이터 불러오는 중...');
    await scoreManager.loadFromDisk();

    // splash 인지 가능 최소 시간 — 너무 빠르면 화면 안 보임.
    await Future<void>.delayed(const Duration(milliseconds: 600));

    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/village');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '솔바람골',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontSize: 44,
                    color: AppTheme.colorHanbokNavy,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              '도깨비 미니게임 컬렉션',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.colorTextInk.withValues(alpha: 0.7),
                  ),
            ),
            const SizedBox(height: 32),
            const CircularProgressIndicator(
              color: AppTheme.colorDokkaebiMint,
            ),
            const SizedBox(height: 16),
            Text(_statusMessage),
          ],
        ),
      ),
    );
  }
}
