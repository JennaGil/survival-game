import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// 떡 완성도 진행 바.
///
/// `04-minigames/tteok-pounding.md` §3 의 진행도 시각화.
/// progress 0.0~1.0 — 0% 에선 빈 절구, 100% 에선 매끈한 흰 떡.
class TteokProgressBar extends StatelessWidget {
  const TteokProgressBar({
    super.key,
    required this.progress,
    this.height = 28,
  });

  final double progress;
  final double height;

  @override
  Widget build(BuildContext context) {
    final clamped = progress.clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '떡 완성도',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              Text(
                '${(clamped * 100).round()}%',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppTheme.colorHanbokNavy,
                    ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(height / 2),
          child: Stack(
            children: [
              Container(
                height: height,
                color: AppTheme.colorBgCream.withValues(alpha: 0.6),
              ),
              AnimatedFractionallySizedBox(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOut,
                widthFactor: clamped,
                child: Container(
                  height: height,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppTheme.colorDokkaebiMint,
                        AppTheme.colorAccentGold,
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
