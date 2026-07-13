import 'package:flutter/material.dart';
import '../models/assignment.dart'; // Update with your Assignment model path

class AssignmentCard extends StatelessWidget {
  final Assignment assignment;
  final bool isEnglish;

  const AssignmentCard({
    Key? key,
    required this.assignment,
    required this.isEnglish,
  }) : super(key: key);

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return Colors.green.withOpacity(0.2);
      case 'pending':
        return Colors.orange.withOpacity(0.2);
      case 'overdue':
        return Colors.red.withOpacity(0.2);
      default:
        return Colors.grey.withOpacity(0.2);
    }
  }

  @override
  Widget build(BuildContext context) {
    final daysLeft = assignment.dueDate.difference(DateTime.now()).inDays;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(
          Icons.assignment_outlined,
          color: daysLeft <= 3 ? Colors.red : Colors.orange,
        ),
        title: Text(
          assignment.title,
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        subtitle: Text(
          '${assignment.course} • ${isEnglish ? 'Due in' : 'বাকি'} $daysLeft ${isEnglish ? 'days' : 'দিন'}',
        ),
        trailing: Chip(
          label: Text(
            assignment.status,
            style: const TextStyle(fontSize: 12),
          ),
          backgroundColor: _getStatusColor(assignment.status),
        ),
      ),
    );
  }
}
