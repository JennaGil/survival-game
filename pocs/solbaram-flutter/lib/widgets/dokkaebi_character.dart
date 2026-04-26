import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// 떡쇠 표정 ID. `dokkaebi-personality.md` §1.4 와 동기화.
enum DokkaebiExpression {
  /// `EXPR_IDLE` — 입꼬리 살짝, 눈 반쯤 감음.
  idle,

  /// `EXPR_FOCUS` — 입 동그랗게 "오~", 눈썹 들어올림.
  focus,

  /// `EXPR_WIN` — 활짝 웃음, 눈 초승달.
  win,

  /// `EXPR_LOSE` — 입 ㅅ 자, 눈 옆으로. 격려 톤 (슬픔 X).
  lose,
}

extension DokkaebiExpressionId on DokkaebiExpression {
  /// 식별자 (sprite asset 파일명·디버그용).
  String get id {
    switch (this) {
      case DokkaebiExpression.idle:
        return 'EXPR_IDLE';
      case DokkaebiExpression.focus:
        return 'EXPR_FOCUS';
      case DokkaebiExpression.win:
        return 'EXPR_WIN';
      case DokkaebiExpression.lose:
        return 'EXPR_LOSE';
    }
  }

  /// sprite 파일명. `assets/sprites/dokkaebi/<file>` 에서 찾음.
  String get spriteFilename {
    switch (this) {
      case DokkaebiExpression.idle:
        return 'idle.png';
      case DokkaebiExpression.focus:
        return 'focus.png';
      case DokkaebiExpression.win:
        return 'win.png';
      case DokkaebiExpression.lose:
        return 'lose.png';
    }
  }
}

/// 떡쇠 캐릭터 위젯.
///
/// 표정에 맞는 sprite (`assets/sprites/dokkaebi/<expression>.png`) 를 표시.
/// asset 이 없으면 SVG-style 도형 fallback (Container + BoxDecoration + 도형)
/// 으로 그린다 — `dokkaebi-personality.md` §1.3 외형 시그니처를 그대로 옮김.
///
/// 사용 예:
/// ```
/// DokkaebiCharacter(
///   expression: DokkaebiExpression.idle,
///   size: 200,
/// )
/// ```
class DokkaebiCharacter extends StatelessWidget {
  const DokkaebiCharacter({
    super.key,
    required this.expression,
    this.size = 200,
  });

  final DokkaebiExpression expression;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      // Image.asset 이 missing 일 때 errorBuilder 로 fallback.
      // PoC 단계에선 sprite 가 없어도 정상 동작해야 함.
      child: Image.asset(
        'assets/sprites/dokkaebi/${expression.spriteFilename}',
        fit: BoxFit.contain,
        errorBuilder: (ctx, err, stack) =>
            _DokkaebiSvgFallback(expression: expression, size: size),
      ),
    );
  }
}

/// SVG-style 도형 fallback.
///
/// `free-asset-recommendations.md` §1.3 의 SVG placeholder 를 Flutter 도형
/// (Container + CircleAvatar + CustomPaint) 으로 옮긴 것.
class _DokkaebiSvgFallback extends StatelessWidget {
  const _DokkaebiSvgFallback({
    required this.expression,
    required this.size,
  });

  final DokkaebiExpression expression;
  final double size;

  @override
  Widget build(BuildContext context) {
    // 기준 200x200 좌표를 [size] 로 scale.
    return CustomPaint(
      size: Size(size, size),
      painter: _DokkaebiPainter(expression: expression),
    );
  }
}

class _DokkaebiPainter extends CustomPainter {
  _DokkaebiPainter({required this.expression});

  final DokkaebiExpression expression;

  @override
  void paint(Canvas canvas, Size size) {
    // 200 기준 좌표 → 실제 size 로 scale.
    final s = size.width / 200.0;

    // 1. 몸통 (한복 navy 원).
    final bodyPaint = Paint()..color = AppTheme.colorHanbokNavy;
    canvas.drawCircle(Offset(100 * s, 130 * s), 40 * s, bodyPaint);

    // 2. 머리 (mint green 원).
    final headPaint = Paint()..color = AppTheme.colorDokkaebiMint;
    canvas.drawCircle(Offset(100 * s, 80 * s), 50 * s, headPaint);

    // 3. 뿔 (gold ellipse — Win 일 때 sparkle 살짝 더 큼).
    final hornPaint = Paint()..color = AppTheme.colorAccentGold;
    final hornH = (expression == DokkaebiExpression.win ? 18.0 : 14.0) * s;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(100 * s, 40 * s),
        width: 12 * s,
        height: hornH * 2,
      ),
      hornPaint,
    );

    // 4. 볼 blush (peach 원, 옅음).
    final blushPaint = Paint()
      ..color = AppTheme.colorFailPeach.withValues(alpha: 0.6);
    canvas.drawCircle(Offset(78 * s, 98 * s), 5 * s, blushPaint);
    canvas.drawCircle(Offset(122 * s, 98 * s), 5 * s, blushPaint);

    // 5. 눈 — 표정별로 다르게.
    final eyePaint = Paint()..color = AppTheme.colorTextInk;
    _drawEyes(canvas, eyePaint, s);

    // 6. 입 — 표정별로 다르게.
    final mouthPaint = Paint()
      ..color = AppTheme.colorTextInk
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5 * s
      ..strokeCap = StrokeCap.round;
    _drawMouth(canvas, mouthPaint, s);

    // 7. Win 시 sparkle 4점.
    if (expression == DokkaebiExpression.win) {
      final sparklePaint = Paint()..color = AppTheme.colorAccentGold;
      _drawSparkle(canvas, sparklePaint, Offset(60 * s, 30 * s), 4 * s);
      _drawSparkle(canvas, sparklePaint, Offset(140 * s, 30 * s), 4 * s);
      _drawSparkle(canvas, sparklePaint, Offset(50 * s, 70 * s), 3 * s);
      _drawSparkle(canvas, sparklePaint, Offset(150 * s, 70 * s), 3 * s);
    }

    // 8. Lose 시 땀방울 1개.
    if (expression == DokkaebiExpression.lose) {
      final dropPaint = Paint()..color = AppTheme.colorDokkaebiFire;
      final path = Path()
        ..moveTo(140 * s, 50 * s)
        ..quadraticBezierTo(135 * s, 60 * s, 140 * s, 65 * s)
        ..quadraticBezierTo(145 * s, 60 * s, 140 * s, 50 * s)
        ..close();
      canvas.drawPath(path, dropPaint);
    }
  }

  void _drawEyes(Canvas canvas, Paint p, double s) {
    final lx = 85.0 * s;
    final rx = 115.0 * s;
    final y = 85.0 * s;
    switch (expression) {
      case DokkaebiExpression.idle:
        // 두 점 + 살짝 아래쪽으로 (반쯤 감김).
        canvas.drawCircle(Offset(lx, y + 1 * s), 5 * s, p);
        canvas.drawCircle(Offset(rx, y + 1 * s), 5 * s, p);
        break;
      case DokkaebiExpression.focus:
        // 두 동그란 눈 + 위로 살짝 올라간 눈썹.
        canvas.drawCircle(Offset(lx, y), 5 * s, p);
        canvas.drawCircle(Offset(rx, y), 5 * s, p);
        final brow = Paint()
          ..color = AppTheme.colorTextInk
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2 * s
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(
          Offset(lx - 6 * s, y - 12 * s),
          Offset(lx + 6 * s, y - 14 * s),
          brow,
        );
        canvas.drawLine(
          Offset(rx - 6 * s, y - 14 * s),
          Offset(rx + 6 * s, y - 12 * s),
          brow,
        );
        break;
      case DokkaebiExpression.win:
        // 초승달 (^^) 으로.
        final stroke = Paint()
          ..color = AppTheme.colorTextInk
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3 * s
          ..strokeCap = StrokeCap.round;
        final lp = Path()
          ..moveTo(lx - 7 * s, y + 2 * s)
          ..quadraticBezierTo(lx, y - 8 * s, lx + 7 * s, y + 2 * s);
        final rp = Path()
          ..moveTo(rx - 7 * s, y + 2 * s)
          ..quadraticBezierTo(rx, y - 8 * s, rx + 7 * s, y + 2 * s);
        canvas.drawPath(lp, stroke);
        canvas.drawPath(rp, stroke);
        break;
      case DokkaebiExpression.lose:
        // 옆으로 굴러 (당황). 점이 살짝 옆으로.
        canvas.drawCircle(Offset(lx + 2 * s, y), 5 * s, p);
        canvas.drawCircle(Offset(rx + 2 * s, y), 5 * s, p);
        break;
    }
  }

  void _drawMouth(Canvas canvas, Paint stroke, double s) {
    switch (expression) {
      case DokkaebiExpression.idle:
        // 살짝 웃음 곡선.
        final p = Path()
          ..moveTo(90 * s, 105 * s)
          ..quadraticBezierTo(100 * s, 113 * s, 110 * s, 105 * s);
        canvas.drawPath(p, stroke);
        break;
      case DokkaebiExpression.focus:
        // 동그란 "오~".
        final fillStroke = Paint()
          ..color = AppTheme.colorTextInk
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5 * s;
        canvas.drawCircle(Offset(100 * s, 110 * s), 5 * s, fillStroke);
        break;
      case DokkaebiExpression.win:
        // 큰 활짝.
        final p = Path()
          ..moveTo(85 * s, 105 * s)
          ..quadraticBezierTo(100 * s, 122 * s, 115 * s, 105 * s)
          ..close();
        final fill = Paint()..color = AppTheme.colorTextInk;
        canvas.drawPath(p, fill);
        // 안쪽 살짝 (이 보임).
        final teeth = Paint()..color = AppTheme.colorBgCream;
        canvas.drawRect(
          Rect.fromLTWH(94 * s, 108 * s, 12 * s, 4 * s),
          teeth,
        );
        break;
      case DokkaebiExpression.lose:
        // ㅅ 자 살짝 내림.
        final p = Path()
          ..moveTo(92 * s, 112 * s)
          ..lineTo(100 * s, 106 * s)
          ..lineTo(108 * s, 112 * s);
        canvas.drawPath(p, stroke);
        break;
    }
  }

  void _drawSparkle(Canvas canvas, Paint p, Offset center, double radius) {
    final path = Path()
      ..moveTo(center.dx, center.dy - radius)
      ..lineTo(center.dx + radius * 0.3, center.dy - radius * 0.3)
      ..lineTo(center.dx + radius, center.dy)
      ..lineTo(center.dx + radius * 0.3, center.dy + radius * 0.3)
      ..lineTo(center.dx, center.dy + radius)
      ..lineTo(center.dx - radius * 0.3, center.dy + radius * 0.3)
      ..lineTo(center.dx - radius, center.dy)
      ..lineTo(center.dx - radius * 0.3, center.dy - radius * 0.3)
      ..close();
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(covariant _DokkaebiPainter old) =>
      old.expression != expression;
}
