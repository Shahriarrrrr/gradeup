import 'package:flutter/material.dart';

// App Colors
class AppColors {
  // Primary colors - Clean and professional
  static const Color primaryBlue = Color(0xFF3B82F6);
  static const Color primaryGreen = Color(0xFF10B981);
  static const Color primaryIndigo = Color(0xFF6366F1);
  
  // Background colors
  static const Color backgroundLight = Color(0xFFFAFAFA);
  static const Color backgroundWhite = Color(0xFFFFFFFF);
  static const Color cardBackground = Color(0xFFFFFFFF);
  
  // Text colors
  static const Color textPrimary = Color(0xFF1F2937);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textMuted = Color(0xFF9CA3AF);
  
  // Accent colors
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);
  static const Color accentRed = Color(0xFFEF4444);
  static const Color accentOrange = Color(0xFFF97316);
  static const Color accentYellow = Color(0xFFF59E0B);
  
  // Mood tracker colors
  static const Color moodExcellent = Color(0xFF10B981);
  static const Color moodGood = Color(0xFF84CC16);
  static const Color moodNeutral = Color(0xFFF59E0B);
  static const Color moodBad = Color(0xFFEF4444);
  static const Color moodTerrible = Color(0xFF991B1B);
  
  // Card shadows
  static const Color shadowLight = Color(0x0D000000);
  static const Color shadowMedium = Color(0x1A000000);
  
  // Dark mode colors
  static const Color darkBackground = Color(0xFF0F172A);
  static const Color darkCard = Color(0xFF1E293B);
  static const Color darkText = Color(0xFFF1F5F9);
}

// App Typography
class AppTypography {
  static const String primaryFont = 'Inter';
  static const String secondaryFont = 'Poppins';
  
  // Font weights
  static const FontWeight light = FontWeight.w300;
  static const FontWeight regular = FontWeight.w400;
  static const FontWeight medium = FontWeight.w500;
  static const FontWeight semiBold = FontWeight.w600;
  static const FontWeight bold = FontWeight.w700;
  
  // Font sizes
  static const double h1 = 32;
  static const double h2 = 28;
  static const double h3 = 24;
  static const double h4 = 20;
  static const double h5 = 18;
  static const double h6 = 16;
  static const double body1 = 16;
  static const double body2 = 14;
  static const double caption = 12;
  static const double small = 10;
}

// App Spacing
class AppSpacing {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;
}

// App Border Radius
class AppBorderRadius {
  static const double small = 8.0;
  static const double medium = 12.0;
  static const double large = 16.0;
  static const double xlarge = 24.0;
  static const double card = 16.0;
  static const double button = 12.0;
}

// App Strings - Bangla & English
class AppStrings {
  // Language codes
  static const String banglaCode = 'bn';
  static const String englishCode = 'en';
  
  // Common strings
  static const Map<String, String> appName = {
    'en': 'GradeUp',
    'bn': 'গ্রেডআপ',
  };
  
  static const Map<String, String> welcome = {
    'en': 'Welcome back!',
    'bn': 'স্বাগতম!',
  };
  
  // Navigation
  static const Map<String, String> home = {
    'en': 'Home',
    'bn': 'হোম',
  };
  
  static const Map<String, String> performance = {
    'en': 'Performance',
    'bn': 'পারফরম্যান্স',
  };
  
  static const Map<String, String> aiChat = {
    'en': 'AI Chat',
    'bn': 'এআই চ্যাট',
  };
  
  static const Map<String, String> resources = {
    'en': 'Resources',
    'bn': 'রিসোর্স',
  };
  
  static const Map<String, String> profile = {
    'en': 'Profile',
    'bn': 'প্রোফাইল',
  };
  
  // Motivational messages
  static const Map<String, List<String>> motivationalMessages = {
    'en': [
      'Keep pushing forward! 💪',
      'Every study session counts! 📚',
      'You\'re making great progress! ⭐',
      'Stay focused and achieve greatness! 🎯',
      'Knowledge is your superpower! 🦸‍♂️',
    ],
    'bn': [
      'এগিয়ে চলুন! 💪',
      'প্রতিটি পড়ার সেশন গুরুত্বপূর্ণ! 📚',
      'আপনি দুর্দান্ত অগ্রগতি করছেন! ⭐',
      'মনোযোগী থাকুন এবং সাফল্য অর্জন করুন! 🎯',
      'জ্ঞানই আপনার শক্তি! 🦸‍♂️',
    ],
  };
  
  // GPA related
  static const Map<String, String> currentGPA = {
    'en': 'Current GPA',
    'bn': 'বর্তমান জিপিএ',
  };
  
  static const Map<String, String> predictedGPA = {
    'en': 'Predicted GPA',
    'bn': 'প্রত্যাশিত জিপিএ',
  };
  
  // Mood tracking
  static const Map<String, String> howAreYouFeeling = {
    'en': 'How are you feeling today?',
    'bn': 'আজ আপনার মন কেমন?',
  };
  
  static const Map<String, List<String>> moodLabels = {
    'en': ['Terrible', 'Bad', 'Neutral', 'Good', 'Excellent'],
    'bn': ['খুবই খারাপ', 'খারাপ', 'সাধারণ', 'ভালো', 'অসাধারণ'],
  };
  
  // AI Chat
  static const Map<String, String> typeMessage = {
    'en': 'Type your message...',
    'bn': 'আপনার বার্তা লিখুন...',
  };
  
  static const Map<String, String> aiHelper = {
    'en': 'AI Helper',
    'bn': 'এআই সহায়ক',
  };
}

// App Icons
class AppIcons {
  static const String home = 'assets/icons/home.svg';
  static const String performance = 'assets/icons/chart.svg';
  static const String aiChat = 'assets/icons/chat.svg';
  static const String resources = 'assets/icons/book.svg';
  static const String profile = 'assets/icons/user.svg';
  
  // Mood emojis
  static const List<String> moodEmojis = ['😰', '😞', '😐', '😊', '😍'];
}

// App Animations
class AppAnimations {
  static const Duration fast = Duration(milliseconds: 200);
  static const Duration medium = Duration(milliseconds: 300);
  static const Duration slow = Duration(milliseconds: 500);
  
  // Curves
  static const Curve defaultCurve = Curves.easeInOut;
  static const Curve bounceIn = Curves.bounceIn;
  static const Curve elasticIn = Curves.elasticIn;
}