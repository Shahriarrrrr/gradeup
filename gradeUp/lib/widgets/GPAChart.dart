import 'package:flutter/material.dart';

class GPAChart extends StatelessWidget {
  final List<double> gpaHistory;
  final double currentGPA;
  final bool isEnglish;

  const GPAChart({
    Key? key,
    required this.gpaHistory,
    required this.currentGPA,
    this.isEnglish = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isEnglish ? 'GPA Trend' : 'জিপিএ ট্রেন্ড',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 100,
            child: CustomPaint(
              painter: GPAChartPainter(gpaHistory),
              child: Container(),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isEnglish ? 'Current' : 'বর্তমান',
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 12,
                ),
              ),
              Text(
                currentGPA.toStringAsFixed(2),
                style: const TextStyle(
                  color: Color(0xFF10B981),
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class GPAChartPainter extends CustomPainter {
  final List<double> gpaHistory;

  GPAChartPainter(this.gpaHistory);

  @override
  void paint(Canvas canvas, Size size) {
    if (gpaHistory.isEmpty) return;

    final paint = Paint()
      ..color = const Color(0xFF10B981) // green line
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    final path = Path();

    // Normalize GPA to fit chart (assuming 0.0 - 4.0 scale)
    final maxGPA = 4.0;
    final dx = size.width / (gpaHistory.length - 1);

    for (int i = 0; i < gpaHistory.length; i++) {
      final x = i * dx;
      final y = size.height - (gpaHistory[i] / maxGPA * size.height);

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    // Draw the line
    canvas.drawPath(path, paint);

    // Optional: Draw dots for each GPA point
    final dotPaint = Paint()..color = const Color(0xFF10B981);
    for (int i = 0; i < gpaHistory.length; i++) {
      final x = i * dx;
      final y = size.height - (gpaHistory[i] / maxGPA * size.height);
      canvas.drawCircle(Offset(x, y), 4, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

