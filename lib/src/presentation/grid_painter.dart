import 'package:flutter/material.dart';

class _GridPainter extends CustomPainter {
  final int rows;
  final int cols;
  final double cellSize;

  _GridPainter({
    required this.rows,
    required this.cols,
    required this.cellSize,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.grey.shade800;
    for (int r = 0; r <= rows; r++) {
      final dy = r * cellSize;
      canvas.drawLine(Offset(0, dy), Offset(size.width, dy), paint);
    }
    for (int c = 0; c <= cols; c++) {
      final dx = c * cellSize;
      canvas.drawLine(Offset(dx, 0), Offset(dx, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// expose a public typedef to match previous usage
CustomPainter gridPainter({
  required int rows,
  required int cols,
  required double cellSize,
}) => _GridPainter(rows: rows, cols: cols, cellSize: cellSize);
