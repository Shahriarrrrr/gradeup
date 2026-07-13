import 'package:flutter/material.dart';

class CreditChart extends StatelessWidget {
  final int completedCredits;
  final int totalCredits;
  final double progressPercentage;
  final bool isEnglish;

  const CreditChart({
    Key? key,
    required this.completedCredits,
    required this.totalCredits,
    required this.progressPercentage,
    this.isEnglish = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final completedPercentage = progressPercentage / 100;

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
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            isEnglish ? 'Credit Progress' : 'ক্রেডিট অগ্রগতি',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 80,
            width: 80,
            child: Stack(
              children: [
                CircularProgressIndicator(
                  value: completedPercentage,
                  strokeWidth: 8,
                  backgroundColor: Colors.grey[200],
                  valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF667EEA)),
                ),
                Positioned.fill(
                  child: Center(
                    child: Text(
                      '${(completedPercentage * 100).toInt()}%',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF667EEA),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '$completedCredits/$totalCredits ${isEnglish ? 'completed' : 'সম্পন্ন'}',
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 12,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
