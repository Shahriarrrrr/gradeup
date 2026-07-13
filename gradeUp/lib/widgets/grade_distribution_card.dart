import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/student_provider.dart';

class GradeDistributionCard extends StatelessWidget {
  final bool isEnglish;

  const GradeDistributionCard({
    Key? key,
    this.isEnglish = true,
  }) : super(key: key);

  Color _getGradeColor(String grade) {
    switch (grade) {
      case 'A+':
        return Colors.green;
      case 'A':
        return Colors.lightGreen;
      case 'B':
        return Colors.orange;
      case 'C':
        return Colors.redAccent;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final courses = context.watch<StudentProvider>().courses;
    final gradeCount = <String, int>{};
    for (final course in courses) {
      gradeCount[course.grade] = (gradeCount[course.grade] ?? 0) + 1;
    }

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
          Text(
            isEnglish ? 'Grade Distribution' : 'গ্রেড বিতরণ',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 20),
          if (gradeCount.isEmpty)
            Text(
              isEnglish ? 'No graded courses yet' : 'এখনো কোন গ্রেড নেই',
              style: TextStyle(color: Colors.grey[600], fontSize: 14),
            ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: gradeCount.entries.map((entry) {
              final color = _getGradeColor(entry.key);
              return Column(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        entry.key,
                        style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    entry.value.toString(),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  Text(
                    isEnglish ? 'courses' : 'কোর্স',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 12,
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
