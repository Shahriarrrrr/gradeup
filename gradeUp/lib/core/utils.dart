import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AppUtils {
  // Date formatting
  static String formatDate(DateTime date) {
    return DateFormat('MMM dd, yyyy').format(date);
  }
  
  static String formatTime(DateTime date) {
    return DateFormat('HH:mm').format(date);
  }
  
  static String formatDateTime(DateTime date) {
    return DateFormat('MMM dd, yyyy • HH:mm').format(date);
  }
  
  static String getTimeAgo(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);
    
    if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }
  
  // GPA calculations
  static double calculateGPA(List<Map<String, dynamic>> grades) {
    if (grades.isEmpty) return 0.0;
    
    double totalPoints = 0.0;
    double totalCredits = 0.0;
    
    for (var grade in grades) {
      totalPoints += (grade['gpa'] as double) * (grade['credits'] as double);
      totalCredits += grade['credits'] as double;
    }
    
    return totalCredits > 0 ? totalPoints / totalCredits : 0.0;
  }
  
  static String getGradeFromGPA(double gpa) {
    if (gpa >= 4.0) return 'A+';
    if (gpa >= 3.75) return 'A';
    if (gpa >= 3.5) return 'A-';
    if (gpa >= 3.25) return 'B+';
    if (gpa >= 3.0) return 'B';
    if (gpa >= 2.75) return 'B-';
    if (gpa >= 2.5) return 'C+';
    if (gpa >= 2.25) return 'C';
    if (gpa >= 2.0) return 'C-';
    if (gpa >= 1.75) return 'D+';
    if (gpa >= 1.5) return 'D';
    return 'F';
  }
  
  static Color getGPAColor(double gpa) {
    if (gpa >= 3.5) return const Color(0xFF10B981); // Green
    if (gpa >= 3.0) return const Color(0xFF84CC16); // Light green
    if (gpa >= 2.5) return const Color(0xFFF59E0B); // Orange
    if (gpa >= 2.0) return const Color(0xFFEF4444); // Red
    return const Color(0xFF991B1B); // Dark red
  }
  
  // Progress calculations
  static double calculateProgress(int completed, int total) {
    if (total == 0) return 0.0;
    return (completed / total).clamp(0.0, 1.0);
  }
  
  // Validation helpers
  static bool isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }
  
  static bool isValidPhone(String phone) {
    return RegExp(r'^\+?[\d\s\-\(\)]{10,}$').hasMatch(phone);
  }
  
  static bool isValidGPA(String gpa) {
    final double? value = double.tryParse(gpa);
    return value != null && value >= 0.0 && value <= 4.0;
  }
  
  // Text formatting
  static String capitalizeFirst(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1);
  }
  
  static String truncateText(String text, int maxLength) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength)}...';
  }
  
  // Number formatting
  static String formatNumber(double number) {
    return NumberFormat('#,##0.00').format(number);
  }
  
  static String formatPercentage(double value) {
    return NumberFormat.percentPattern().format(value);
  }
  
  // Color helpers
  static Color lighten(Color color, [double amount = 0.1]) {
    assert(amount >= 0 && amount <= 1);
    final hsl = HSLColor.fromColor(color);
    final hslLight = hsl.withLightness((hsl.lightness + amount).clamp(0.0, 1.0));
    return hslLight.toColor();
  }
  
  static Color darken(Color color, [double amount = 0.1]) {
    assert(amount >= 0 && amount <= 1);
    final hsl = HSLColor.fromColor(color);
    final hslDark = hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0));
    return hslDark.toColor();
  }
  
  // Study session helpers
  static String formatStudyDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    } else {
      return '${minutes}m';
    }
  }
  
  static int getStudyStreak(List<DateTime> studyDates) {
    if (studyDates.isEmpty) return 0;
    
    studyDates.sort((a, b) => b.compareTo(a)); // Sort in descending order
    int streak = 1;
    DateTime currentDate = studyDates.first;
    
    for (int i = 1; i < studyDates.length; i++) {
      final previousDate = studyDates[i];
      final daysDifference = currentDate.difference(previousDate).inDays;
      
      if (daysDifference == 1) {
        streak++;
        currentDate = previousDate;
      } else {
        break;
      }
    }
    
    return streak;
  }
  
  // Mood helpers
  static String getMoodEmoji(int moodLevel) {
    const emojis = ['😰', '😞', '😐', '😊', '😍'];
    return emojis[moodLevel.clamp(0, 4)];
  }
  
  static Color getMoodColor(int moodLevel) {
    const colors = [
      Color(0xFF991B1B), // Terrible
      Color(0xFFEF4444), // Bad
      Color(0xFFF59E0B), // Neutral
      Color(0xFF84CC16), // Good
      Color(0xFF10B981), // Excellent
    ];
    return colors[moodLevel.clamp(0, 4)];
  }
  
  // Animation helpers
  static Animation<double> createFadeAnimation(
    AnimationController controller, {
    double begin = 0.0,
    double end = 1.0,
    Curve curve = Curves.easeInOut,
  }) {
    return Tween<double>(begin: begin, end: end).animate(
      CurvedAnimation(parent: controller, curve: curve),
    );
  }
  
  static Animation<Offset> createSlideAnimation(
    AnimationController controller, {
    Offset begin = const Offset(0.0, 1.0),
    Offset end = Offset.zero,
    Curve curve = Curves.easeInOut,
  }) {
    return Tween<Offset>(begin: begin, end: end).animate(
      CurvedAnimation(parent: controller, curve: curve),
    );
  }
  
  // Debug helpers
  static void debugLog(String message) {
    debugPrint('[GradeUp] $message');
  }
  
  static void debugError(String error, [StackTrace? stackTrace]) {
    debugPrint('[GradeUp ERROR] $error');
    if (stackTrace != null) {
      debugPrint('[GradeUp STACK] $stackTrace');
    }
  }
}

// Form validators
class AppValidators {
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }
    if (!AppUtils.isValidEmail(value)) {
      return 'Please enter a valid email';
    }
    return null;
  }
  
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }
  
  static String? validateName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Name is required';
    }
    if (value.length < 2) {
      return 'Name must be at least 2 characters';
    }
    return null;
  }
  
  static String? validatePhone(String? value) {
    if (value == null || value.isEmpty) {
      return 'Phone number is required';
    }
    if (!AppUtils.isValidPhone(value)) {
      return 'Please enter a valid phone number';
    }
    return null;
  }
  
  static String? validateGPA(String? value) {
    if (value == null || value.isEmpty) {
      return 'GPA is required';
    }
    if (!AppUtils.isValidGPA(value)) {
      return 'Please enter a valid GPA (0.0 - 4.0)';
    }
    return null;
  }
  
  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }
}