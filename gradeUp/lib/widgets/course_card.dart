import 'package:flutter/material.dart';
import '../models/course.dart'; // Update with your Course model path

class CourseCard extends StatelessWidget {
  final Course course;
  final bool isEnglish;

  const CourseCard({
    Key? key,
    required this.course,
    required this.isEnglish,
  }) : super(key: key);

  Color _getGradeColor(String grade) {
    switch (grade) {
      case 'A':
        return Colors.green;
      case 'B':
        return Colors.blue;
      case 'C':
        return Colors.orange;
      case 'D':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _getGradeColor(course.grade),
          child: Text(
            course.grade,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(
          course.name,
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        subtitle: Text('${course.code} • ${course.credits} ${isEnglish ? 'credits' : 'ক্রেডিট'}'),
        trailing: Text(
          course.semester,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ),
    );
  }
}
