import 'package:flutter/material.dart';

import '../widgets/MoodTrackerDialog.dart';

Color getStatusColor(String status) {
  switch (status) {
    case 'Completed':
      return Colors.green.withOpacity(0.2);
    case 'In Progress':
      return Colors.orange.withOpacity(0.2);
    default:
      return Colors.red.withOpacity(0.2);
  }
}

void showMoodDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (context) => const MoodTrackerDialog(),
  );
}

Color getGradeColor(String grade) {
  switch (grade) {
    case 'A':
    case 'A+':
      return const Color(0xFF10B981);
    case 'A-':
      return const Color(0xFF34D399);
    case 'B+':
      return const Color(0xFFF59E0B);
    case 'B':
      return const Color(0xFFF97316);
    case 'B-':
      return const Color(0xFFF87171);
    default:
      return Colors.grey;
  }
}

String getMoodEmoji(String mood) {
  switch (mood) {
    case 'excellent':
      return '😄';
    case 'good':
      return '😊';
    case 'okay':
      return '😐';
    case 'bad':
      return '😟';
    default:
      return '😊';
  }
}

Color getMoodColor(String mood) {
  switch (mood) {
    case 'excellent':
      return const Color(0xFF10B981);
    case 'good':
      return const Color(0xFF34D399);
    case 'okay':
      return const Color(0xFFF59E0B);
    case 'bad':
      return const Color(0xFFF87171);
    default:
      return const Color(0xFF34D399);
  }
}

String getMoodText(String mood, bool isEnglish) {
  switch (mood) {
    case 'excellent':
      return isEnglish ? 'Excellent' : 'চমৎকার';
    case 'good':
      return isEnglish ? 'Good' : 'ভালো';
    case 'okay':
      return isEnglish ? 'Okay' : 'ঠিক আছে';
    case 'bad':
      return isEnglish ? 'Not Good' : 'ভালো না';
    default:
      return isEnglish ? 'Good' : 'ভালো';
  }
}
