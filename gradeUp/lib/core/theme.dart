import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'constants.dart';

class AppTheme {
  // Light Theme
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      
      // Color scheme
      colorScheme: const ColorScheme.light(
        primary: AppColors.primaryBlue,
        primaryContainer: Color(0xFFE0F2FE),
        secondary: AppColors.primaryGreen,
        secondaryContainer: Color(0xFFD1FAE5),
        surface: AppColors.backgroundWhite,
        surfaceContainerHighest: AppColors.backgroundLight,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: AppColors.textPrimary,
        error: AppColors.error,
      ),
      
      // App bar theme
      appBarTheme: AppBarTheme(
        elevation: 0,
        backgroundColor: AppColors.backgroundWhite,
        surfaceTintColor: Colors.transparent,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        titleTextStyle: GoogleFonts.inter(
          fontSize: AppTypography.h5,
          fontWeight: AppTypography.semiBold,
          color: AppColors.textPrimary,
        ),
      ),
      
      // Text theme
      textTheme: GoogleFonts.interTextTheme().copyWith(
        headlineLarge: GoogleFonts.poppins(
          fontSize: AppTypography.h1,
          fontWeight: AppTypography.bold,
          color: AppColors.textPrimary,
        ),
        headlineMedium: GoogleFonts.poppins(
          fontSize: AppTypography.h2,
          fontWeight: AppTypography.semiBold,
          color: AppColors.textPrimary,
        ),
        headlineSmall: GoogleFonts.poppins(
          fontSize: AppTypography.h3,
          fontWeight: AppTypography.semiBold,
          color: AppColors.textPrimary,
        ),
        titleLarge: GoogleFonts.poppins(
          fontSize: AppTypography.h4,
          fontWeight: AppTypography.medium,
          color: AppColors.textPrimary,
        ),
        titleMedium: GoogleFonts.inter(
          fontSize: AppTypography.h5,
          fontWeight: AppTypography.medium,
          color: AppColors.textPrimary,
        ),
        titleSmall: GoogleFonts.inter(
          fontSize: AppTypography.h6,
          fontWeight: AppTypography.medium,
          color: AppColors.textPrimary,
        ),
        bodyLarge: GoogleFonts.inter(
          fontSize: AppTypography.body1,
          fontWeight: AppTypography.regular,
          color: AppColors.textPrimary,
        ),
        bodyMedium: GoogleFonts.inter(
          fontSize: AppTypography.body2,
          fontWeight: AppTypography.regular,
          color: AppColors.textSecondary,
        ),
        bodySmall: GoogleFonts.inter(
          fontSize: AppTypography.caption,
          fontWeight: AppTypography.regular,
          color: AppColors.textMuted,
        ),
      ),
      
      // Card theme
      cardTheme: CardTheme(
        elevation: 2,
        shadowColor: AppColors.shadowLight,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppBorderRadius.card),
        ),
        color: AppColors.cardBackground,
      ),
      
      // Elevated button theme
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: AppColors.primaryBlue,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppBorderRadius.button),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          textStyle: GoogleFonts.inter(
            fontSize: AppTypography.body1,
            fontWeight: AppTypography.medium,
          ),
        ),
      ),
      
      // Outlined button theme
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primaryBlue,
          side: const BorderSide(color: AppColors.primaryBlue),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppBorderRadius.button),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          textStyle: GoogleFonts.inter(
            fontSize: AppTypography.body1,
            fontWeight: AppTypography.medium,
          ),
        ),
      ),
      
      // Text button theme
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primaryBlue,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppBorderRadius.button),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          textStyle: GoogleFonts.inter(
            fontSize: AppTypography.body1,
            fontWeight: AppTypography.medium,
          ),
        ),
      ),
      
      // Input decoration theme
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.backgroundLight,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppBorderRadius.medium),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppBorderRadius.medium),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppBorderRadius.medium),
          borderSide: const BorderSide(color: AppColors.primaryBlue, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppBorderRadius.medium),
          borderSide: const BorderSide(color: AppColors.error, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppBorderRadius.medium),
          borderSide: const BorderSide(color: AppColors.error, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        hintStyle: GoogleFonts.inter(
          color: AppColors.textMuted,
          fontSize: AppTypography.body1,
        ),
      ),
      
      // Bottom navigation bar theme
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: AppColors.backgroundWhite,
        selectedItemColor: AppColors.primaryBlue,
        unselectedItemColor: AppColors.textMuted,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
        selectedLabelStyle: GoogleFonts.inter(
          fontSize: AppTypography.caption,
          fontWeight: AppTypography.medium,
        ),
        unselectedLabelStyle: GoogleFonts.inter(
          fontSize: AppTypography.caption,
          fontWeight: AppTypography.regular,
        ),
      ),
      
      // Scaffold background color
      scaffoldBackgroundColor: AppColors.backgroundLight,
    );
  }
  
  // Dark Theme
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      
      // Color scheme
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primaryBlue,
        primaryContainer: Color(0xFF1E3A8A),
        secondary: AppColors.primaryGreen,
        secondaryContainer: Color(0xFF065F46),
        surface: AppColors.darkCard,
        surfaceContainerHighest: AppColors.darkBackground,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: AppColors.darkText,
        error: AppColors.error,
      ),
      
      // App bar theme
      appBarTheme: AppBarTheme(
        elevation: 0,
        backgroundColor: AppColors.darkCard,
        surfaceTintColor: Colors.transparent,
        iconTheme: const IconThemeData(color: AppColors.darkText),
        titleTextStyle: GoogleFonts.inter(
          fontSize: AppTypography.h5,
          fontWeight: AppTypography.semiBold,
          color: AppColors.darkText,
        ),
      ),
      
      // Text theme for dark mode
      textTheme: GoogleFonts.interTextTheme().copyWith(
        headlineLarge: GoogleFonts.poppins(
          fontSize: AppTypography.h1,
          fontWeight: AppTypography.bold,
          color: AppColors.darkText,
        ),
        headlineMedium: GoogleFonts.poppins(
          fontSize: AppTypography.h2,
          fontWeight: AppTypography.semiBold,
          color: AppColors.darkText,
        ),
        headlineSmall: GoogleFonts.poppins(
          fontSize: AppTypography.h3,
          fontWeight: AppTypography.semiBold,
          color: AppColors.darkText,
        ),
        titleLarge: GoogleFonts.poppins(
          fontSize: AppTypography.h4,
          fontWeight: AppTypography.medium,
          color: AppColors.darkText,
        ),
        titleMedium: GoogleFonts.inter(
          fontSize: AppTypography.h5,
          fontWeight: AppTypography.medium,
          color: AppColors.darkText,
        ),
        titleSmall: GoogleFonts.inter(
          fontSize: AppTypography.h6,
          fontWeight: AppTypography.medium,
          color: AppColors.darkText,
        ),
        bodyLarge: GoogleFonts.inter(
          fontSize: AppTypography.body1,
          fontWeight: AppTypography.regular,
          color: AppColors.darkText,
        ),
        bodyMedium: GoogleFonts.inter(
          fontSize: AppTypography.body2,
          fontWeight: AppTypography.regular,
          color: const Color(0xFFCBD5E1),
        ),
        bodySmall: GoogleFonts.inter(
          fontSize: AppTypography.caption,
          fontWeight: AppTypography.regular,
          color: const Color(0xFF94A3B8),
        ),
      ),
      
      // Card theme for dark mode
      cardTheme: CardTheme(
        elevation: 2,
        shadowColor: Colors.black26,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppBorderRadius.card),
        ),
        color: AppColors.darkCard,
      ),
      
      // Scaffold background color for dark mode
      scaffoldBackgroundColor: AppColors.darkBackground,
    );
  }
}

// Custom decorations and styles
class AppDecorations {
  static BoxDecoration cardDecoration = BoxDecoration(
    color: AppColors.cardBackground,
    borderRadius: BorderRadius.circular(AppBorderRadius.card),
    boxShadow: const [
      BoxShadow(
        color: AppColors.shadowLight,
        blurRadius: 8,
        offset: Offset(0, 2),
      ),
    ],
  );
  
  static BoxDecoration gradientDecoration = const BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        AppColors.primaryBlue,
        AppColors.primaryIndigo,
      ],
    ),
    borderRadius: BorderRadius.all(Radius.circular(AppBorderRadius.card)),
  );
  
  static BoxDecoration chatBubbleUser = BoxDecoration(
    color: AppColors.primaryBlue,
    borderRadius: BorderRadius.circular(AppBorderRadius.medium),
  );
  
  static BoxDecoration chatBubbleAI = BoxDecoration(
    color: AppColors.backgroundLight,
    borderRadius: BorderRadius.circular(AppBorderRadius.medium),
  );
}