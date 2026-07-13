import 'package:flutter/material.dart';
class GPAChartPainter extends CustomPainter {
  final List<double> gpaHistory;

  GPAChartPainter(this.gpaHistory);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF10B981)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    final path = Path();

    if (gpaHistory.isNotEmpty) {
      final stepX = size.width / (gpaHistory.length - 1);
      final maxGPA = 4.0;

      for (int i = 0; i < gpaHistory.length; i++) {
        final x = i * stepX;
        final y = size.height - (gpaHistory[i] / maxGPA) * size.height;

        if (i == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }

        // Draw points
        canvas.drawCircle(
          Offset(x, y),
          4,
          Paint()
            ..color = const Color(0xFF10B981)
            ..style = PaintingStyle.fill,
        );
      }
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Detailed GPA Chart Painter
class DetailedGPAChartPainter extends CustomPainter {
  final List<double> gpaHistory;
  final List<String> semesters;

  DetailedGPAChartPainter(this.gpaHistory, this.semesters);

  @override
  void paint(Canvas canvas, Size size) {
    if (gpaHistory.isEmpty) return;

    final paint = Paint()
      ..color = const Color(0xFF10B981)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    final fillPaint = Paint()
      ..color = const Color(0xFF10B981).withOpacity(0.1)
      ..style = PaintingStyle.fill;

    final path = Path();
    final fillPath = Path();

    final stepX = size.width / (gpaHistory.length - 1);
    final maxGPA = 4.0;

    // Start fill path from bottom
    fillPath.moveTo(0, size.height);

    for (int i = 0; i < gpaHistory.length; i++) {
      final x = i * stepX;
      final y = size.height - (gpaHistory[i] / maxGPA) * size.height;

      if (i == 0) {
        path.moveTo(x, y);
        fillPath.lineTo(x, y);
      } else {
        path.lineTo(x, y);
        fillPath.lineTo(x, y);
      }

      // Draw points
      canvas.drawCircle(
        Offset(x, y),
        5,
        Paint()
          ..color = const Color(0xFF10B981)
          ..style = PaintingStyle.fill,
      );

      // Draw white border around points
      canvas.drawCircle(
        Offset(x, y),
        5,
        Paint()
          ..color = Colors.white
          ..strokeWidth = 2
          ..style = PaintingStyle.stroke,
      );
    }

    // Complete fill path
    fillPath.lineTo(size.width, size.height);
    fillPath.close();

    // Draw fill area
    canvas.drawPath(fillPath, fillPaint);

    // Draw line
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
