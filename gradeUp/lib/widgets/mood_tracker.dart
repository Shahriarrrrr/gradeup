import 'package:flutter/material.dart';
import '../core/constants.dart';
import '../models/mood.dart';

class MoodSelector extends StatelessWidget {
  final String selectedMood;
  final Function(String) onMoodSelected;
  final bool isVertical;

  const MoodSelector({
    super.key,
    required this.selectedMood,
    required this.onMoodSelected,
    this.isVertical = false,
  });

  static const List<Map<String, dynamic>> _moods = [
    {
      'value': 'excellent',
      'emoji': '😄',
      'label': 'Excellent',
      'labelBn': 'চমৎকার',
      'color': Color(0xFF4CAF50),
    },
    {
      'value': 'good',
      'emoji': '😊',
      'label': 'Good',
      'labelBn': 'ভালো',
      'color': Color(0xFF8BC34A),
    },
    {
      'value': 'okay',
      'emoji': '😐',
      'label': 'Okay',
      'labelBn': 'ঠিক আছে',
      'color': Color(0xFFFFC107),
    },
    {
      'value': 'stressed',
      'emoji': '😰',
      'label': 'Stressed',
      'labelBn': 'চাপগ্রস্ত',
      'color': Color(0xFFFF9800),
    },
    {
      'value': 'sad',
      'emoji': '😢',
      'label': 'Sad',
      'labelBn': 'দুঃখিত',
      'color': Color(0xFFF44336),
    },
  ];

  @override
  Widget build(BuildContext context) {
    if (isVertical) {
      return Column(
        children: _moods.map((mood) => _buildMoodItem(context, mood)).toList(),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _moods.map((mood) => _buildMoodItem(context, mood)).toList(),
      ),
    );
  }

  Widget _buildMoodItem(BuildContext context, Map<String, dynamic> mood) {
    final isSelected = selectedMood == mood['value'];
    
    return GestureDetector(
      onTap: () => onMoodSelected(mood['value']),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: EdgeInsets.only(
          right: isVertical ? 0 : AppSpacing.sm,
          bottom: isVertical ? AppSpacing.sm : 0,
        ),
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: isSelected 
              ? mood['color'].withOpacity(0.2)
              : Colors.transparent,
          border: Border.all(
            color: isSelected 
                ? mood['color']
                : AppColors.textMuted.withOpacity(0.3),
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(AppBorderRadius.medium),
        ),
        child: isVertical
            ? Row(
                children: [
                  Text(
                    mood['emoji'],
                    style: const TextStyle(fontSize: 24),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    mood['label'], // Use mood['labelBn'] for Bangla
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: isSelected 
                          ? mood['color']
                          : AppColors.textSecondary,
                      fontWeight: isSelected 
                          ? AppTypography.medium
                          : AppTypography.regular,
                    ),
                  ),
                ],
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    mood['emoji'],
                    style: const TextStyle(fontSize: 32),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    mood['label'], // Use mood['labelBn'] for Bangla
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: isSelected 
                          ? mood['color']
                          : AppColors.textSecondary,
                      fontWeight: isSelected 
                          ? AppTypography.medium
                          : AppTypography.regular,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class MoodChart extends StatelessWidget {
  final List<MoodEntry> moodEntries;
  final Duration period;

  const MoodChart({
    super.key,
    required this.moodEntries,
    this.period = const Duration(days: 7),
  });

  @override
  Widget build(BuildContext context) {
    if (moodEntries.isEmpty) {
      return Container(
        height: 200,
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(AppBorderRadius.large),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.mood_outlined,
                size: 48,
                color: AppColors.textMuted,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'No mood data yet',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      height: 200,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(AppBorderRadius.large),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Mood Trends',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: AppTypography.semiBold,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Expanded(
            child: _buildMoodChart(context),
          ),
        ],
      ),
    );
  }

  Widget _buildMoodChart(BuildContext context) {
    // Create a simple bar chart representation
    final now = DateTime.now();
    final startDate = now.subtract(period);
    
    // Group mood entries by day
    final dailyMoods = <DateTime, List<MoodEntry>>{};
    
    for (final entry in moodEntries) {
      if (entry.timestamp.isAfter(startDate)) {
        final day = DateTime(
          entry.timestamp.year,
          entry.timestamp.month,
          entry.timestamp.day,
        );
        dailyMoods.putIfAbsent(day, () => []).add(entry);
      }
    }

    if (dailyMoods.isEmpty) {
      return Center(
        child: Text(
          'No recent mood data',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppColors.textMuted,
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final days = period.inDays;
        final barWidth = (constraints.maxWidth - (days - 1) * 4) / days;
        
        return Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: List.generate(days, (index) {
            final day = startDate.add(Duration(days: index));
            final dayMoods = dailyMoods[DateTime(day.year, day.month, day.day)];
            
            return Container(
              width: barWidth,
              margin: const EdgeInsets.only(right: 4),
              child: _buildDayBar(context, day, dayMoods),
            );
          }),
        );
      },
    );
  }

  Widget _buildDayBar(BuildContext context, DateTime day, List<MoodEntry>? moods) {
    if (moods == null || moods.isEmpty) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Container(
            height: 20,
            decoration: BoxDecoration(
              color: AppColors.textMuted.withOpacity(0.2),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '${day.day}',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.textMuted,
              fontSize: 10,
            ),
          ),
        ],
      );
    }

    // Calculate average mood score for the day
    final moodValues = {
      'excellent': 5,
      'good': 4,
      'okay': 3,
      'stressed': 2,
      'sad': 1,
    };

    final totalScore = moods.fold<int>(
      0,
      (sum, mood) => sum + (moodValues[mood.mood] ?? 3),
    );
    final averageScore = totalScore / moods.length;
    final normalizedHeight = (averageScore / 5) * 120; // Max height 120

    Color barColor;
    if (averageScore >= 4.5) {
      barColor = const Color(0xFF4CAF50);
    } else if (averageScore >= 3.5) {
      barColor = const Color(0xFF8BC34A);
    } else if (averageScore >= 2.5) {
      barColor = const Color(0xFFFFC107);
    } else if (averageScore >= 1.5) {
      barColor = const Color(0xFFFF9800);
    } else {
      barColor = const Color(0xFFF44336);
    }

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Container(
          height: normalizedHeight,
          decoration: BoxDecoration(
            color: barColor,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          '${day.day}',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AppColors.textSecondary,
            fontSize: 10,
          ),
        ),
      ],
    );
  }
}

class MoodEntryCard extends StatelessWidget {
  final MoodEntry moodEntry;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const MoodEntryCard({
    super.key,
    required this.moodEntry,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final moodInfo = _getMoodInfo(moodEntry.mood);
    
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  moodInfo['emoji'],
                  style: const TextStyle(fontSize: 24),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        moodInfo['label'],
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: AppTypography.medium,
                          color: moodInfo['color'],
                        ),
                      ),
                      Text(
                        _formatTimestamp(moodEntry.timestamp),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                if (onEdit != null || onDelete != null)
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'edit' && onEdit != null) {
                        onEdit!();
                      } else if (value == 'delete' && onDelete != null) {
                        onDelete!();
                      }
                    },
                    itemBuilder: (context) => [
                      if (onEdit != null)
                        const PopupMenuItem(
                          value: 'edit',
                          child: Row(
                            children: [
                              Icon(Icons.edit_outlined),
                              SizedBox(width: AppSpacing.sm),
                              Text('Edit'),
                            ],
                          ),
                        ),
                      if (onDelete != null)
                        const PopupMenuItem(
                          value: 'delete',
                          child: Row(
                            children: [
                              Icon(Icons.delete_outlined),
                              SizedBox(width: AppSpacing.sm),
                              Text('Delete'),
                            ],
                          ),
                        ),
                    ],
                  ),
              ],
            ),
            if (moodEntry.notes?.isNotEmpty == true) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                moodEntry.notes!,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
            if (moodEntry.tags.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: moodEntry.tags.map((tag) => _buildTag(context, tag)).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTag(BuildContext context, String tag) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.primaryBlue.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppBorderRadius.small),
      ),
      child: Text(
        tag,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: AppColors.primaryBlue,
          fontWeight: AppTypography.medium,
        ),
      ),
    );
  }

  Map<String, dynamic> _getMoodInfo(String mood) {
    const moods = {
      'excellent': {
        'emoji': '😄',
        'label': 'Excellent',
        'color': Color(0xFF4CAF50),
      },
      'good': {
        'emoji': '😊',
        'label': 'Good',
        'color': Color(0xFF8BC34A),
      },
      'okay': {
        'emoji': '😐',
        'label': 'Okay',
        'color': Color(0xFFFFC107),
      },
      'stressed': {
        'emoji': '😰',
        'label': 'Stressed',
        'color': Color(0xFFFF9800),
      },
      'sad': {
        'emoji': '😢',
        'label': 'Sad',
        'color': Color(0xFFF44336),
      },
    };

    return moods[mood] ?? moods['okay']!;
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inDays > 0) {
      return '${difference.inDays} day${difference.inDays > 1 ? 's' : ''} ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hour${difference.inHours > 1 ? 's' : ''} ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} minute${difference.inMinutes > 1 ? 's' : ''} ago';
    } else {
      return 'Just now';
    }
  }
}

class MoodInsightWidget extends StatelessWidget {
  final List<MoodEntry> moodEntries;
  final Duration period;

  const MoodInsightWidget({
    super.key,
    required this.moodEntries,
    this.period = const Duration(days: 30),
  });

  @override
  Widget build(BuildContext context) {
    final insights = _generateInsights();

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(AppBorderRadius.large),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.insights_outlined,
                color: AppColors.primaryBlue,
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                'Mood Insights',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: AppTypography.semiBold,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          ...insights.map((insight) => Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 4,
                  height: 4,
                  margin: const EdgeInsets.only(top: 8),
                  decoration: BoxDecoration(
                    color: AppColors.primaryBlue,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    insight,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }

  List<String> _generateInsights() {
    if (moodEntries.isEmpty) {
      return ['Start tracking your mood to get personalized insights!'];
    }

    final insights = <String>[];
    final now = DateTime.now();
    final recentEntries = moodEntries
        .where((entry) => entry.timestamp.isAfter(now.subtract(period)))
        .toList();

    if (recentEntries.isEmpty) {
      return ['No recent mood data to analyze.'];
    }

    // Most common mood
    final moodCounts = <String, int>{};
    for (final entry in recentEntries) {
      moodCounts[entry.mood] = (moodCounts[entry.mood] ?? 0) + 1;
    }

    final mostCommonMood = moodCounts.entries
        .reduce((a, b) => a.value > b.value ? a : b)
        .key;

    final moodLabels = {
      'excellent': 'excellent',
      'good': 'good',
      'okay': 'okay',
      'stressed': 'stressed',
      'sad': 'sad',
    };

    insights.add('Your most common mood this month is ${moodLabels[mostCommonMood]}.');

    // Mood consistency
    final uniqueMoods = moodCounts.keys.length;
    if (uniqueMoods <= 2) {
      insights.add('Your mood has been quite consistent lately.');
    } else if (uniqueMoods >= 4) {
      insights.add('You\'ve experienced a wide range of emotions recently.');
    }

    // Recent trend
    if (recentEntries.length >= 3) {
      final recentThree = recentEntries.take(3).toList();
      final moodValues = {
        'excellent': 5,
        'good': 4,
        'okay': 3,
        'stressed': 2,
        'sad': 1,
      };

      final trend = recentThree.map((e) => moodValues[e.mood] ?? 3).toList();
      if (trend[0] > trend[2]) {
        insights.add('Your mood has been improving recently!');
      } else if (trend[0] < trend[2]) {
        insights.add('Consider some self-care activities to boost your mood.');
      }
    }

    return insights;
  }
}