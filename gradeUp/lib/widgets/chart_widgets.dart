import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../core/constants.dart';
import '../core/utils.dart';

class GPALineChart extends StatelessWidget {
  final Map<String, double> gpaData;
  final double targetGPA;
  final Color? lineColor;
  final double? height;

  const GPALineChart({
    super.key,
    required this.gpaData,
    this.targetGPA = 4.0,
    this.lineColor,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    if (gpaData.isEmpty) {
      return SizedBox(
        height: height ?? 200,
        child: const Center(
          child: Text('No GPA data available'),
        ),
      );
    }

    final sortedEntries = gpaData.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));

    final spots = sortedEntries
        .asMap()
        .entries
        .map((entry) => FlSpot(
              entry.key.toDouble(),
              entry.value.value,
            ))
        .toList();

    return SizedBox(
      height: height ?? 200,
      child: LineChart(
        LineChartData(
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: 0.5,
            getDrawingHorizontalLine: (value) {
              return FlLine(
                color: AppColors.textMuted.withOpacity(0.2),
                strokeWidth: 1,
              );
            },
          ),
          titlesData: FlTitlesData(
            show: true,
            rightTitles: AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            topTitles: AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 30,
                interval: 1,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();
                  if (index >= 0 && index < sortedEntries.length) {
                    final date = sortedEntries[index].key;
                    final parts = date.split('-');
                    if (parts.length >= 2) {
                      return Text(
                        '${parts[1]}/${parts[0].substring(2)}',
                        style: Theme.of(context).textTheme.bodySmall,
                      );
                    }
                  }
                  return const Text('');
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: 0.5,
                reservedSize: 40,
                getTitlesWidget: (value, meta) {
                  return Text(
                    value.toStringAsFixed(1),
                    style: Theme.of(context).textTheme.bodySmall,
                  );
                },
              ),
            ),
          ),
          borderData: FlBorderData(
            show: true,
            border: Border.all(
              color: AppColors.textMuted.withOpacity(0.2),
            ),
          ),
          minX: 0,
          maxX: (sortedEntries.length - 1).toDouble(),
          minY: 0,
          maxY: 4.0,
          extraLinesData: ExtraLinesData(
            horizontalLines: [
              HorizontalLine(
                y: targetGPA,
                color: AppColors.primaryGreen,
                strokeWidth: 2,
                dashArray: [5, 5],
                label: HorizontalLineLabel(
                  show: true,
                  alignment: Alignment.topRight,
                  labelResolver: (line) => 'Target: ${targetGPA.toStringAsFixed(1)}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.primaryGreen,
                    fontWeight: AppTypography.medium,
                  ),
                ),
              ),
            ],
          ),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              color: lineColor ?? AppColors.primaryBlue,
              barWidth: 3,
              isStrokeCapRound: true,
              dotData: FlDotData(
                show: true,
                getDotPainter: (spot, percent, barData, index) {
                  return FlDotCirclePainter(
                    radius: 4,
                    color: lineColor ?? AppColors.primaryBlue,
                    strokeWidth: 2,
                    strokeColor: Colors.white,
                  );
                },
              ),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    (lineColor ?? AppColors.primaryBlue).withOpacity(0.3),
                    (lineColor ?? AppColors.primaryBlue).withOpacity(0.0),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SubjectPerformanceBarChart extends StatelessWidget {
  final Map<String, double> subjectGPAs;
  final double? height;

  const SubjectPerformanceBarChart({
    super.key,
    required this.subjectGPAs,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    if (subjectGPAs.isEmpty) {
      return SizedBox(
        height: height ?? 300,
        child: const Center(
          child: Text('No subject data available'),
        ),
      );
    }

    final subjects = subjectGPAs.keys.toList();
    final maxY = 4.0;

    return SizedBox(
      height: height ?? 300,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceEvenly,
          maxY: maxY,
          titlesData: FlTitlesData(
            show: true,
            rightTitles: AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            topTitles: AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 60,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();
                  if (index >= 0 && index < subjects.length) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: RotatedBox(
                        quarterTurns: 1,
                        child: Text(
                          subjects[index],
                          style: Theme.of(context).textTheme.bodySmall,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    );
                  }
                  return const Text('');
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: 0.5,
                reservedSize: 40,
                getTitlesWidget: (value, meta) {
                  return Text(
                    value.toStringAsFixed(1),
                    style: Theme.of(context).textTheme.bodySmall,
                  );
                },
              ),
            ),
          ),
          borderData: FlBorderData(
            show: true,
            border: Border.all(
              color: AppColors.textMuted.withOpacity(0.2),
            ),
          ),
          barGroups: subjects
              .asMap()
              .entries
              .map((entry) {
                final index = entry.key;
                final subject = entry.value;
                final gpa = subjectGPAs[subject] ?? 0.0;
                final color = AppUtils.getGPAColor(gpa);

                return BarChartGroupData(
                  x: index,
                  barRods: [
                    BarChartRodData(
                      toY: gpa,
                      color: color,
                      width: 20,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(4),
                        topRight: Radius.circular(4),
                      ),
                      backDrawRodData: BackgroundBarChartRodData(
                        show: true,
                        toY: maxY,
                        color: color.withOpacity(0.1),
                      ),
                    ),
                  ],
                );
              })
              .toList(),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: 0.5,
            getDrawingHorizontalLine: (value) {
              return FlLine(
                color: AppColors.textMuted.withOpacity(0.2),
                strokeWidth: 1,
              );
            },
          ),
        ),
      ),
    );
  }
}

class StudyTimeDonutChart extends StatelessWidget {
  final Map<String, Duration> studyTimeBySubject;
  final double? size;

  const StudyTimeDonutChart({
    super.key,
    required this.studyTimeBySubject,
    this.size,
  });

  @override
  Widget build(BuildContext context) {
    if (studyTimeBySubject.isEmpty) {
      return SizedBox(
        width: size ?? 200,
        height: size ?? 200,
        child: const Center(
          child: Text('No study time data'),
        ),
      );
    }

    final totalHours = studyTimeBySubject.values
        .fold<Duration>(Duration.zero, (total, duration) => total + duration)
        .inHours;

    if (totalHours == 0) {
      return SizedBox(
        width: size ?? 200,
        height: size ?? 200,
        child: const Center(
          child: Text('No study time recorded'),
        ),
      );
    }

    final colors = [
      AppColors.primaryBlue,
      AppColors.primaryGreen,
      AppColors.warning,
      AppColors.error,
      AppColors.primaryIndigo,
      AppColors.info,
    ];

    final sections = studyTimeBySubject.entries
        .toList()
        .asMap()
        .entries
        .map((entry) {
          final index = entry.key;
          final subject = entry.value.key;
          final duration = entry.value.value;
          final percentage = (duration.inMinutes / (totalHours * 60)) * 100;
          final color = colors[index % colors.length];

          return PieChartSectionData(
            color: color,
            value: duration.inMinutes.toDouble(),
            title: '${percentage.toStringAsFixed(1)}%',
            radius: 50,
            titleStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Colors.white,
              fontWeight: AppTypography.medium,
            ),
          );
        })
        .toList();

    return SizedBox(
      width: size ?? 200,
      height: size ?? 200,
      child: Stack(
        children: [
          PieChart(
            PieChartData(
              sections: sections,
              centerSpaceRadius: 40,
              sectionsSpace: 2,
            ),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${totalHours}h',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: AppTypography.bold,
                  ),
                ),
                Text(
                  'Total',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class MoodTrendChart extends StatelessWidget {
  final List<Map<String, dynamic>> moodData; // {date: DateTime, mood: int}
  final double? height;

  const MoodTrendChart({
    super.key,
    required this.moodData,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    if (moodData.isEmpty) {
      return SizedBox(
        height: height ?? 200,
        child: const Center(
          child: Text('No mood data available'),
        ),
      );
    }

    final sortedData = List<Map<String, dynamic>>.from(moodData)
      ..sort((a, b) => (a['date'] as DateTime).compareTo(b['date'] as DateTime));

    final spots = sortedData
        .asMap()
        .entries
        .map((entry) => FlSpot(
              entry.key.toDouble(),
              (entry.value['mood'] as int).toDouble(),
            ))
        .toList();

    return SizedBox(
      height: height ?? 200,
      child: LineChart(
        LineChartData(
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: 1,
            getDrawingHorizontalLine: (value) {
              return FlLine(
                color: AppColors.textMuted.withOpacity(0.2),
                strokeWidth: 1,
              );
            },
          ),
          titlesData: FlTitlesData(
            show: true,
            rightTitles: AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            topTitles: AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 30,
                interval: 1,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();
                  if (index >= 0 && index < sortedData.length) {
                    final date = sortedData[index]['date'] as DateTime;
                    return Text(
                      '${date.day}/${date.month}',
                      style: Theme.of(context).textTheme.bodySmall,
                    );
                  }
                  return const Text('');
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: 1,
                reservedSize: 40,
                getTitlesWidget: (value, meta) {
                  const moodLabels = ['😰', '😞', '😐', '😊', '😍'];
                  final index = value.toInt();
                  if (index >= 0 && index < moodLabels.length) {
                    return Text(
                      moodLabels[index],
                      style: const TextStyle(fontSize: 16),
                    );
                  }
                  return const Text('');
                },
              ),
            ),
          ),
          borderData: FlBorderData(
            show: true,
            border: Border.all(
              color: AppColors.textMuted.withOpacity(0.2),
            ),
          ),
          minX: 0,
          maxX: (sortedData.length - 1).toDouble(),
          minY: 0,
          maxY: 4,
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              color: AppColors.primaryIndigo,
              barWidth: 3,
              isStrokeCapRound: true,
              dotData: FlDotData(
                show: true,
                getDotPainter: (spot, percent, barData, index) {
                  final moodColors = [
                    AppColors.moodTerrible,
                    AppColors.moodBad,
                    AppColors.moodNeutral,
                    AppColors.moodGood,
                    AppColors.moodExcellent,
                  ];
                  final colorIndex = spot.y.toInt().clamp(0, 4);
                  
                  return FlDotCirclePainter(
                    radius: 6,
                    color: moodColors[colorIndex],
                    strokeWidth: 2,
                    strokeColor: Colors.white,
                  );
                },
              ),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.primaryIndigo.withOpacity(0.3),
                    AppColors.primaryIndigo.withOpacity(0.0),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProgressCircleChart extends StatelessWidget {
  final double progress; // 0.0 to 1.0
  final String title;
  final String subtitle;
  final Color? progressColor;
  final double? size;

  const ProgressCircleChart({
    super.key,
    required this.progress,
    required this.title,
    required this.subtitle,
    this.progressColor,
    this.size,
  });

  @override
  Widget build(BuildContext context) {
    final color = progressColor ?? AppColors.primaryBlue;
    final chartSize = size ?? 120;

    return SizedBox(
      width: chartSize,
      height: chartSize,
      child: Stack(
        children: [
          SizedBox(
            width: chartSize,
            height: chartSize,
            child: CircularProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              strokeWidth: 8,
              backgroundColor: color.withOpacity(0.2),
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${(progress * 100).toInt()}%',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: AppTypography.bold,
                    color: color,
                  ),
                ),
                Text(
                  title,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: AppTypography.medium,
                  ),
                  textAlign: TextAlign.center,
                ),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textMuted,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}