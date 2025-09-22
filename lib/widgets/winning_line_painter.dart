import 'package:flutter/material.dart';

class WinningLinePainter extends CustomPainter {
  final List<int>? winningPattern;
  final Animation<double> animation;
  final Color lineColor;

  WinningLinePainter({
    required this.winningPattern,
    required this.animation,
    required this.lineColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (winningPattern == null || winningPattern!.length != 3) return;

    final paint = Paint()
      ..color = lineColor
      ..strokeWidth = 6.0
      ..strokeCap = StrokeCap.round;

    final cellSize = size.width / 3;

    // Calculate start and end points based on winning pattern
    Offset startPoint = _getCellCenter(winningPattern![0], cellSize);
    Offset endPoint = _getCellCenter(winningPattern![2], cellSize);

    // Animate the line drawing
    final animatedEndPoint = Offset.lerp(startPoint, endPoint, animation.value)!;

    canvas.drawLine(startPoint, animatedEndPoint, paint);

    // Add glow effect
    if (animation.value > 0.5) {
      final glowPaint = Paint()
        ..color = lineColor.withOpacity(0.3)
        ..strokeWidth = 12.0
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(startPoint, animatedEndPoint, glowPaint);
    }
  }

  Offset _getCellCenter(int index, double cellSize) {
    final row = index ~/ 3;
    final col = index % 3;
    return Offset(
      col * cellSize + cellSize / 2,
      row * cellSize + cellSize / 2,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
