import 'package:flutter/material.dart';
import 'package:gradeup/widgets/WidgetExtensions.dart';
import 'package:provider/provider.dart';

import '../models/course.dart';
import '../providers/language_provider.dart';
import '../providers/student_provider.dart';
import '../widgets/GPAChartPainter.dart';

class PerformanceView extends StatelessWidget {
  const PerformanceView({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<LanguageProvider, StudentProvider>(
      builder: (context, languageProvider, studentProvider, child) {
        final isEnglish = languageProvider.currentLanguage == 'en';
        final profile = studentProvider.profile;
        final trend = studentProvider.gpaTrend;

        return Scaffold(
          backgroundColor: const Color(0xFFF8FAFC),
          appBar: AppBar(
            title: Text(
              isEnglish ? 'Academic Performance' : 'একাডেমিক পারফরমেন্স',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            backgroundColor: Colors.transparent,
            elevation: 0,
          ),
          body: RefreshIndicator(
            onRefresh: studentProvider.refresh,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Performance Summary Cards
                  Row(
                    children: [
                      Expanded(
                        child: _buildPerformanceMetricCard(
                          context,
                          title: isEnglish ? 'CGPA' : 'সিজিপিএ',
                          value: studentProvider.currentGPA.toStringAsFixed(2),
                          subtitle: isEnglish ? 'out of 4.00' : '৪.০০ এর মধ্যে',
                          icon: Icons.school,
                          color: const Color(0xFF10B981),
                          // Real movement versus the previous semester.
                          trend: trend == null
                              ? null
                              : '${trend >= 0 ? '+' : ''}${trend.toStringAsFixed(2)}',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildPerformanceMetricCard(
                          context,
                          title: isEnglish ? 'Class Rank' : 'ক্লাস র‍্যাঙ্ক',
                          value: profile.classRank == 0
                              ? '—'
                              : '${profile.classRank}',
                          subtitle: profile.classSize == 0
                              ? (isEnglish ? 'not published' : 'প্রকাশিত হয়নি')
                              : (isEnglish
                                  ? 'out of ${profile.classSize}'
                                  : '${profile.classSize} এর মধ্যে'),
                          icon: Icons.emoji_events,
                          color: const Color(0xFFF59E0B),
                          trend: null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildPerformanceMetricCard(
                          context,
                          title: isEnglish ? 'Credits' : 'ক্রেডিট',
                          value: '${studentProvider.completedCredits}',
                          subtitle: isEnglish
                              ? 'of ${studentProvider.totalCredits} total'
                              : '${studentProvider.totalCredits} এর মধ্যে',
                          icon: Icons.book,
                          color: const Color(0xFF667EEA),
                          trend: null,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildPerformanceMetricCard(
                          context,
                          title: isEnglish ? 'Progress' : 'অগ্রগতি',
                          value: '${studentProvider.progressPercentage.toInt()}%',
                          subtitle: isEnglish ? 'completion' : 'সম্পন্ন',
                          icon: Icons.trending_up,
                          color: const Color(0xFF8B5CF6),
                          trend: null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  _buildGPATrendCard(context, studentProvider, isEnglish),
                  const SizedBox(height: 20),

                  _buildSemesterPerformanceCard(context, studentProvider, isEnglish),
                  const SizedBox(height: 20),

                  _buildCourseBreakdownCard(context, studentProvider, isEnglish),
                  const SizedBox(height: 20),

                  Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: _buildGradeDistributionCard2(
                            context, studentProvider, isEnglish),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildPerformanceInsightsCard(
                            context, studentProvider, isEnglish),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Prediction & Recommendations (the AI feature — left as-is).
                  _buildPredictionCard(context, studentProvider, isEnglish),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // Prediction Card — placeholder values until the AI model is wired up.
  Widget _buildPredictionCard(
      BuildContext context, StudentProvider studentProvider, bool isEnglish) {
    const predictedGPA = 3.8;
    const graduationGPA = 3.75;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF667EEA).withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.analytics, color: Colors.white, size: 24),
              const SizedBox(width: 12),
              Text(
                isEnglish ? 'AI-Powered Predictions' : 'AI-চালিত পূর্বাভাস',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isEnglish ? 'Next Semester GPA' : 'পরবর্তী সেমিস্টার জিপিএ',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      '$predictedGPA',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isEnglish ? 'Graduation GPA' : 'স্নাতক জিপিএ',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      '$graduationGPA',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isEnglish ? 'Recommendations' : 'সুপারিশসমূহ',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  isEnglish
                      ? '• Focus on Mathematics courses to improve overall GPA\n• Maintain current performance in programming subjects\n• Consider taking additional credits next semester'
                      : '• সামগ্রিক জিপিএ উন্নতির জন্য গণিত কোর্সে মনোযোগ দিন\n• প্রোগ্রামিং বিষয়ে বর্তমান পারফরমেন্স বজায় রাখুন\n• পরবর্তী সেমিস্টারে অতিরিক্ত ক্রেডিট নেওয়ার কথা বিবেচনা করুন',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Performance Metric Card
  Widget _buildPerformanceMetricCard(
    BuildContext context, {
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
    String? trend,
  }) {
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
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const Spacer(),
              if (trend != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: trend.startsWith('+')
                        ? Colors.green.withOpacity(0.1)
                        : Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    trend,
                    style: TextStyle(
                      color: trend.startsWith('+') ? Colors.green : Colors.red,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            value,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1F2937),
            ),
          ),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  // GPA Trend Card — series and labels come from the semester history.
  Widget _buildGPATrendCard(
      BuildContext context, StudentProvider studentProvider, bool isEnglish) {
    final gpaHistory = studentProvider.gpaHistory;
    final semesters = studentProvider.semesterLabels;
    final growth = studentProvider.gpaGrowth;
    final improving = (growth ?? 0) >= 0;

    return Container(
      padding: const EdgeInsets.all(24),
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
                isEnglish ? 'GPA Trend Analysis' : 'জিপিএ ট্রেন্ড বিশ্লেষণ',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
              ),
              if (growth != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: (improving ? Colors.green : Colors.red).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        improving ? Icons.trending_up : Icons.trending_down,
                        size: 16,
                        color: improving ? Colors.green : Colors.red,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        improving
                            ? (isEnglish ? 'Improving' : 'উন্নতি')
                            : (isEnglish ? 'Declining' : 'অবনতি'),
                        style: TextStyle(
                          color: improving ? Colors.green : Colors.red,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 24),
          if (gpaHistory.length < 2)
            SizedBox(
              height: 60,
              child: Center(
                child: Text(
                  isEnglish
                      ? 'Not enough semester history to chart a trend yet.'
                      : 'ট্রেন্ড দেখানোর মতো যথেষ্ট তথ্য নেই।',
                  style: TextStyle(color: Colors.grey[600], fontSize: 13),
                  textAlign: TextAlign.center,
                ),
              ),
            )
          else
            SizedBox(
              height: 150,
              child: CustomPaint(
                painter: DetailedGPAChartPainter(gpaHistory, semesters),
                child: Container(),
              ),
            ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildTrendStat(
                context,
                isEnglish ? 'Highest' : 'সর্বোচ্চ',
                studentProvider.highestGPA.toStringAsFixed(2),
                Colors.green,
              ),
              _buildTrendStat(
                context,
                isEnglish ? 'Current' : 'বর্তমান',
                studentProvider.currentGPA.toStringAsFixed(2),
                const Color(0xFF667EEA),
              ),
              _buildTrendStat(
                context,
                isEnglish ? 'Growth' : 'বৃদ্ধি',
                growth == null
                    ? '—'
                    : '${growth >= 0 ? '+' : ''}${growth.toStringAsFixed(2)}',
                Colors.orange,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTrendStat(
      BuildContext context, String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  // Semester Performance Card — one row per stored semester, newest first.
  Widget _buildSemesterPerformanceCard(
      BuildContext context, StudentProvider studentProvider, bool isEnglish) {
    final semesters = studentProvider.semesters.reversed.toList();

    return Container(
      padding: const EdgeInsets.all(24),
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
            isEnglish ? 'Semester-wise Performance' : 'সেমিস্টার ভিত্তিক পারফরমেন্স',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 20),
          if (semesters.isEmpty)
            Text(
              isEnglish ? 'No semesters recorded yet' : 'কোন সেমিস্টার রেকর্ড নেই',
              style: TextStyle(color: Colors.grey[600]),
            )
          else
            ...semesters.map(
              (semester) => Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.withOpacity(0.1)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            semester.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${semester.coursesCount} ${isEnglish ? 'courses' : 'কোর্স'} • '
                            '${semester.credits} ${isEnglish ? 'credits' : 'ক্রেডিট'}',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: _getGPAColor(semester.gpa).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        semester.gpa.toStringAsFixed(2),
                        style: TextStyle(
                          color: _getGPAColor(semester.gpa),
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  // Course Breakdown Card
  Widget _buildCourseBreakdownCard(
      BuildContext context, StudentProvider studentProvider, bool isEnglish) {
    final courses = studentProvider.courses;
    final semesterLabel = courses.isEmpty ? '' : courses.first.semester;

    return Container(
      padding: const EdgeInsets.all(24),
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
                isEnglish ? 'Current Semester Courses' : 'বর্তমান সেমিস্টারের কোর্স',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
              ),
              Text(
                semesterLabel,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (courses.isEmpty)
            Text(
              isEnglish ? 'No courses yet' : 'এখনো কোন কোর্স নেই',
              style: TextStyle(color: Colors.grey[600]),
            )
          else
            ...courses.map(
              (course) => _buildModernCourseCard(context, course, isEnglish),
            ),
        ],
      ),
    );
  }

  Widget _buildModernCourseCard(
      BuildContext context, Course course, bool isEnglish) {
    final gradePoints = course.gradePoints;
    final performance = gradePoints >= 3.7
        ? 'Excellent'
        : gradePoints >= 3.3
            ? 'Good'
            : gradePoints >= 3.0
                ? 'Average'
                : 'Needs Improvement';
    final performanceColor = gradePoints >= 3.7
        ? Colors.green
        : gradePoints >= 3.3
            ? Colors.blue
            : gradePoints >= 3.0
                ? Colors.orange
                : Colors.red;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _getGradeColor(course.grade).withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: _getGradeColor(course.grade).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  course.grade.isEmpty ? '—' : course.grade,
                  style: TextStyle(
                    color: _getGradeColor(course.grade),
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      course.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      course.code,
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${gradePoints.toStringAsFixed(1)} pts',
                    style: TextStyle(
                      color: _getGradeColor(course.grade),
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    '${course.credits} ${isEnglish ? 'credits' : 'ক্রেডিট'}',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: performanceColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  performance,
                  style: TextStyle(
                    color: performanceColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              LinearProgressIndicator(
                value: gradePoints / 4.0,
                backgroundColor: Colors.grey[300],
                valueColor:
                    AlwaysStoppedAnimation<Color>(_getGradeColor(course.grade)),
                minHeight: 4,
              ).expanded(),
            ],
          ),
        ],
      ),
    );
  }

  // Grade Distribution Card 2
  Widget _buildGradeDistributionCard2(
      BuildContext context, StudentProvider studentProvider, bool isEnglish) {
    final courses = studentProvider.courses;
    final gradeCount = <String, int>{};
    for (final course in courses) {
      if (course.grade.isEmpty) continue;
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
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 20),
          if (gradeCount.isEmpty)
            Text(
              isEnglish ? 'No grades yet' : 'এখনো কোন গ্রেড নেই',
              style: TextStyle(color: Colors.grey[600], fontSize: 13),
            )
          else
            ...gradeCount.entries.map((entry) {
              final percentage = (entry.value / courses.length) * 100;
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                color: _getGradeColor(entry.key),
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              entry.key,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          '${entry.value} ${isEnglish ? 'courses' : 'কোর্স'}',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    LinearProgressIndicator(
                      value: percentage / 100,
                      backgroundColor: Colors.grey[200],
                      valueColor:
                          AlwaysStoppedAnimation<Color>(_getGradeColor(entry.key)),
                      minHeight: 6,
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  /// Insights derived from the student's own data: the best and worst graded
  /// courses and the streak from the profile — not a hardcoded subject list.
  Widget _buildPerformanceInsightsCard(
      BuildContext context, StudentProvider studentProvider, bool isEnglish) {
    final strongest = studentProvider.strongestCourse;
    final weakest = studentProvider.weakestCourse;

    final insights = <Map<String, dynamic>>[
      {
        'title': isEnglish ? 'Strong Area' : 'শক্তিশালী ক্ষেত্র',
        'value': strongest?.name ?? '—',
        'icon': Icons.code,
        'color': Colors.green,
      },
      {
        'title': isEnglish ? 'Improvement Area' : 'উন্নতির ক্ষেত্র',
        'value': weakest?.name ?? '—',
        'icon': Icons.trending_up,
        'color': Colors.orange,
      },
      {
        'title': isEnglish ? 'Study Streak' : 'অধ্যয়ন ধারা',
        'value': isEnglish
            ? '${studentProvider.studyStreak} days'
            : '${studentProvider.studyStreak} দিন',
        'icon': Icons.local_fire_department,
        'color': Colors.red,
      },
    ];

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
            isEnglish ? 'Insights' : 'অন্তর্দৃষ্টি',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 20),
          ...insights.map(
            (insight) => Container(
              margin: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        insight['icon'] as IconData,
                        color: insight['color'] as Color,
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          insight['title'] as String,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    insight['value'] as String,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getGPAColor(double gpa) {
    if (gpa >= 3.7) return Colors.green;
    if (gpa >= 3.3) return Colors.blue;
    if (gpa >= 3.0) return Colors.orange;
    return Colors.red;
  }

  Color _getGradeColor(String grade) {
    switch (grade) {
      case 'A':
      case 'A+':
        return Colors.green;
      case 'A-':
        return Colors.lightGreen;
      case 'B+':
        return Colors.orange;
      case 'B':
        return Colors.deepOrange;
      case 'B-':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
