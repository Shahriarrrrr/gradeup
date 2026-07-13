import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/dashboard_provider.dart';
import '../providers/language_provider.dart';
import '../providers/mood_provider.dart';
import '../providers/notification_provider.dart';
import '../providers/student_provider.dart';
import '../widgets/AcademicProgressCard.dart';
import '../widgets/GPAChart.dart';
import '../widgets/StudentCard.dart';
import '../widgets/achievements_card.dart';
import '../widgets/credit_chart.dart';
import '../widgets/grade_distribution_card.dart';
import '../widgets/mood_card.dart';
import '../widgets/recent_activity_card.dart';
import '../widgets/study_streak_card.dart';
import '../widgets/upcoming_deadlines_card.dart';
import '../widgets/weekly_schedule_card.dart';
import 'notifications_screen.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  Future<void> _refreshAll(BuildContext context) async {
    await Future.wait([
      context.read<StudentProvider>().refresh(),
      context.read<DashboardProvider>().refresh(),
      context.read<NotificationProvider>().refresh(),
      context.read<MoodProvider>().refresh(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer3<LanguageProvider, StudentProvider, MoodProvider>(
      builder: (context, languageProvider, studentProvider, moodProvider,
          child) {
        final isEnglish = languageProvider.currentLanguage == 'en';
        final unread = context.watch<NotificationProvider>().unreadCount;

        return Scaffold(
          backgroundColor: const Color(0xFFF8FAFC),
          appBar: AppBar(
            title: Text(
              isEnglish ? 'GradeUp' : 'গ্রেডআপ',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            backgroundColor: Colors.transparent,
            elevation: 0,
            actions: [
              IconButton(
                icon: const Icon(Icons.language),
                onPressed: () => languageProvider.toggleLanguage(),
              ),
              Stack(
                children: [
                  IconButton(
                    icon: const Icon(Icons.notifications_outlined),
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const NotificationsScreen(),
                      ),
                    ),
                  ),
                  // Real unread count, not a hardcoded badge.
                  if (unread > 0)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 14,
                          minHeight: 14,
                        ),
                        child: Text(
                          '$unread',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 8,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
          body: RefreshIndicator(
            onRefresh: () => _refreshAll(context),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Surface a backend failure instead of quietly showing stale data.
                  if (studentProvider.error != null)
                    _OfflineBanner(
                      isEnglish: isEnglish,
                      onRetry: () => _refreshAll(context),
                    ),

                  // Student Profile Card
                  StudentCard(
                    isEnglish: isEnglish,
                    studentProvider: studentProvider,
                  ),
                  const SizedBox(height: 20),

                  // Academic Progress Overview
                  AcademicProgressCard(
                    studentProvider: studentProvider,
                    isEnglish: isEnglish,
                  ),
                  const SizedBox(height: 20),

                  // Performance Charts Row
                  Row(
                    children: [
                      Expanded(
                        child: GPAChart(
                          gpaHistory: studentProvider.gpaHistory,
                          currentGPA: studentProvider.currentGPA,
                          isEnglish: isEnglish,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: CreditChart(
                          completedCredits: studentProvider.completedCredits,
                          totalCredits: studentProvider.totalCredits,
                          progressPercentage: studentProvider.progressPercentage,
                          isEnglish: isEnglish,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Grade Distribution Visual
                  GradeDistributionCard(isEnglish: isEnglish),
                  const SizedBox(height: 20),

                  // Study Streak and Mood Tracker
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: StudyStreakCard(isEnglish: isEnglish)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: MoodCard(
                          isEnglish: isEnglish,
                          moodProvider: moodProvider,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Weekly Schedule Preview
                  WeeklyScheduleCard(isEnglish: isEnglish),
                  const SizedBox(height: 20),

                  // Recent Activity & Achievements
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: RecentActivityCard(isEnglish: isEnglish)),
                      const SizedBox(width: 12),
                      Expanded(child: AchievementsCard(isEnglish: isEnglish)),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Upcoming Deadlines
                  UpcomingDeadlinesCard(
                    studentProvider: studentProvider,
                    isEnglish: isEnglish,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Shown when the API is unreachable, so an empty dashboard is never mistaken
/// for a student with no data.
class _OfflineBanner extends StatelessWidget {
  final bool isEnglish;
  final VoidCallback onRetry;

  const _OfflineBanner({required this.isEnglish, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF3C7),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFF59E0B).withOpacity(0.4)),
      ),
      child: Row(
        children: [
          const Icon(Icons.cloud_off, color: Color(0xFFB45309), size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              isEnglish
                  ? 'Can\'t reach the server. Showing what was loaded last.'
                  : 'সার্ভারে সংযোগ করা যাচ্ছে না।',
              style: const TextStyle(
                color: Color(0xFF92400E),
                fontSize: 13,
              ),
            ),
          ),
          TextButton(
            onPressed: onRetry,
            child: Text(
              isEnglish ? 'Retry' : 'আবার চেষ্টা',
              style: const TextStyle(color: Color(0xFFB45309)),
            ),
          ),
        ],
      ),
    );
  }
}
