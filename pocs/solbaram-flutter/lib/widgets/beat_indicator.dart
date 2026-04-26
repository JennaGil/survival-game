import 'dart:math';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// 박자 가이드 — 다가오는 박자를 시각화하는 수축 링.
///
/// `04-minigames/tteok-pounding.md` §2:
/// - 외→내로 수축하는 동심원.
/// - 가운데 zone (반경 R0) 에 도달하는 순간이 Perfect 타이밍.
/// - phase 0.0 = 박자 시작 (큰 원), 1.0 = 박자 끝 (탭 한 번 사라짐).
///
/// 본 위젯은 `phase` 값만 받아서 그리고, 판정 로직은 화면이 보유.
class BeatIndicator extends StatelessWidget {
  const BeatIndicator({
    super.key,
    required this.phase,
    required this.size,
    this.targetRadiusRatio = 0.32,
    this.startRadiusRatio = 0.95,
  });

  /// 0.0 ~ 1.0. 박자 1개의 진행률.
  final double phase;

  /// 위젯 전체 size (정사각형).
  final double size;

  /// 적정 zone (Perfect 타이밍) 반경 비율 (size 의 1/2 기준).
  final double targetRadiusRatio;

  /// 박자 시작 시 외곽 반경 비율.
  final double startRadiusRatio;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _BeatPainter(
          phase: phase.clamp(0.0, 1.0),
          targetRadiusRatio: targetRadiusRatio,
          startRadiusRatio: startRadiusRatio,
        ),
      ),
    );
  }
}

class _BeatPainter extends CustomPainter {
  _BeatPainter({
    required this.phase,
    required this.targetRadiusRatio,
    required this.startRadiusRatio,
  });

  final double phase;
  final double targetRadiusRatio;
  final double startRadiusRatio;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxR = min(size.width, size.height) / 2;

    // 1. Target zone (가운데 정적 ring) — 항상 표시.
    final targetR = maxR * targetRadiusRatio;
    final targetPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..color = AppTheme.colorAccentGold;
    canvas.drawCircle(center, targetR, targetPaint);

    // Target zone 안쪽 옅은 fill (탭하라는 시그널).
    final fillPaint = Paint()
      ..color = AppTheme.colorAccentGold.withValues(alpha: 0.12);
    canvas.drawCircle(center, targetR - 2, fillPaint);

    // 2. 수축 링 — phase 0 → 1 으로 startRadius → targetRadius 진입.
    //    phase > 1 (지나감) 시는 더 안쪽으로 계속 수축.
    final startR = maxR * startRadiusRatio;
    final shrinkR = startR + (targetR - startR) * phase;
    final shrinkPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..color = AppTheme.colorHanbokNavy.withValues(alpha: 0.85);
    canvas.drawCircle(center, shrinkR, shrinkPaint);

    // 3. 중앙 마커 (떡 메 위치) — 작은 점.
    final markerPaint = Paint()..color = AppTheme.colorTextInk;
    canvas.drawCircle(center, 4, markerPaint);
  }

  @override
  bool shouldRepaint(covariant _BeatPainter old) =>
      old.phase != phase ||
      old.targetRadiusRatio != targetRadiusRatio ||
      old.startRadiusRatio != startRadiusRatio;
}
