import 'package:flutter/material.dart';
import '../domain/game_controller.dart';

class SnakePainter extends CustomPainter {
  final GameController controller;
  final double cellSize;

  SnakePainter({required this.controller, required this.cellSize})
    : super(repaint: controller);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    // ensure nothing is drawn outside the allotted area
    canvas.save();
    canvas.clipRect(Rect.fromLTWH(0, 0, size.width, size.height));

    // draw grid lines lightly (optional)
    final gridPaint = Paint()
      ..color = Colors.grey.shade800
      ..strokeWidth = 1.0;
    for (int r = 0; r <= GameController.rows; r++) {
      final dy = r * cellSize;
      canvas.drawLine(Offset(0, dy), Offset(size.width, dy), gridPaint);
    }
    for (int c = 0; c <= GameController.cols; c++) {
      final dx = c * cellSize;
      canvas.drawLine(Offset(dx, 0), Offset(dx, size.height), gridPaint);
    }

    // draw snake (only segments inside bounds)
    paint.color = Colors.lightGreenAccent;
    for (final seg in controller.snake) {
      if (seg.x < 0 ||
          seg.x >= GameController.cols ||
          seg.y < 0 ||
          seg.y >= GameController.rows) {
        // skip any out-of-bounds segment to avoid drawing outside the grid
        continue;
      }
      final left = seg.x * cellSize + cellSize * 0.08;
      final top = seg.y * cellSize + cellSize * 0.08;
      final rect = Rect.fromLTWH(left, top, cellSize * 0.84, cellSize * 0.84);
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(cellSize * 0.15)),
        paint,
      );
    }

    // draw food if inside bounds
    paint.color = Colors.redAccent;
    final f = controller.food;
    if (!(f.x < 0 ||
        f.x >= GameController.cols ||
        f.y < 0 ||
        f.y >= GameController.rows)) {
      final center = Offset((f.x + 0.5) * cellSize, (f.y + 0.5) * cellSize);
      canvas.drawCircle(center, cellSize * 0.36, paint);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant SnakePainter oldDelegate) =>
      oldDelegate.controller != controller || oldDelegate.cellSize != cellSize;
}
