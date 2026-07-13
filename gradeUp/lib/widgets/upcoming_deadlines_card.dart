import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/assignment.dart';
import '../providers/dashboard_provider.dart';
import '../providers/student_provider.dart';
import '../screens/assignments_screen.dart';

class UpcomingDeadlinesCard extends StatelessWidget {
  final StudentProvider studentProvider;
  final bool isEnglish;

  const UpcomingDeadlinesCard({
    Key? key,
    required this.studentProvider,
    this.isEnglish = true,
  }) : super(key: key);

  Future<void> _complete(BuildContext context, Assignment assignment) async {
    final ok = await studentProvider.setAssignmentStatus(assignment, 'Completed');
    if (!context.mounted) return;
    if (ok) {
      // Finishing an assignment writes to the activity feed server-side.
      context.read<DashboardProvider>().refreshActivities();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isEnglish
              ? 'Could not update the assignment'
              : 'অ্যাসাইনমেন্ট আপডেট করা যায়নি'),
          backgroundColor: const Color(0xFFEF4444),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final upcoming = studentProvider.upcomingAssignments;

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
                isEnglish ? 'Upcoming Deadlines' : 'আসন্ন সময়সীমা',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const AssignmentsScreen(),
                  ),
                ),
                child: Text(
                  isEnglish ? 'View All' : 'সব দেখুন',
                  style: const TextStyle(
                    color: Color(0xFF667EEA),
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (upcoming.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                isEnglish
                    ? 'Nothing due — you\'re all caught up.'
                    : 'কোন সময়সীমা নেই — সব শেষ!',
                style: TextStyle(color: Colors.grey[600], fontSize: 14),
              ),
            )
          else
            ...upcoming.take(5).map((assignment) {
              final daysLeft = assignment.daysLeft;
              final urgencyColor = daysLeft <= 1
                  ? Colors.red
                  : daysLeft <= 3
                      ? Colors.orange
                      : Colors.green;

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: urgencyColor.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: urgencyColor.withOpacity(0.2)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: urgencyColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.assignment,
                        color: urgencyColor,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            assignment.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${assignment.course} • ${assignment.status}',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '$daysLeft ${isEnglish ? 'days' : 'দিন'}',
                          style: TextStyle(
                            color: urgencyColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          isEnglish ? 'left' : 'বাকি',
                          style: TextStyle(
                            color: urgencyColor,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      tooltip: isEnglish ? 'Mark complete' : 'সম্পন্ন হিসেবে চিহ্নিত করুন',
                      icon: const Icon(Icons.check_circle_outline),
                      color: const Color(0xFF10B981),
                      onPressed: () => _complete(context, assignment),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}
