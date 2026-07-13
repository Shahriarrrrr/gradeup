import 'package:flutter/material.dart';
import '../providers/student_provider.dart'; // Adjust path as needed

class AcademicProgressCard extends StatelessWidget {
  final StudentProvider studentProvider;
  final bool isEnglish;

  const AcademicProgressCard({
    Key? key,
    required this.studentProvider,
    this.isEnglish = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final progressPercentage = studentProvider.progressPercentage;
    // Latest recorded semester, not a constant.
    final semesterGPA = studentProvider.latestSemesterGPA;
    final onTrack = studentProvider.currentGPA >= studentProvider.targetGPA - 0.5;

    return Container(
      padding: const EdgeInsets.all(20),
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isEnglish ? 'Academic Progress' : 'একাডেমিক অগ্রগতি',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: (onTrack ? Colors.green : Colors.orange).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  onTrack
                      ? (isEnglish ? 'On Track' : 'সঠিক পথে')
                      : (isEnglish ? 'Behind Target' : 'লক্ষ্যের পিছনে'),
                  style: TextStyle(
                    color: onTrack ? Colors.green : Colors.orange,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isEnglish ? 'Degree Completion' : 'ডিগ্রি সমাপনী',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${progressPercentage.toStringAsFixed(1)}%',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF667EEA),
                      ),
                    ),
                    const SizedBox(height: 12),
                    LinearProgressIndicator(
                      value: progressPercentage / 100,
                      backgroundColor: Colors.grey[200],
                      valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF667EEA)),
                      minHeight: 8,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isEnglish
                          ? '${studentProvider.completedCredits} of ${studentProvider.totalCredits} credits'
                          : '${studentProvider.totalCredits} এর মধ্যে ${studentProvider.completedCredits} ক্রেডিট',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      isEnglish ? 'This Semester' : 'এই সেমিস্টার',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      semesterGPA.toStringAsFixed(1),
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF10B981),
                      ),
                    ),
                    Text(
                      isEnglish ? 'GPA' : 'জিপিএ',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
