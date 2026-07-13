import 'package:flutter/material.dart';

import '../core/helpers.dart';
import '../providers/mood_provider.dart';

class MoodCard extends StatelessWidget {
  final MoodProvider moodProvider;
  final bool isEnglish;

  const MoodCard({
    Key? key,
    required this.moodProvider,
    this.isEnglish = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // The moods the app stores are excellent/good/okay/bad — the shared helpers
    // map exactly those, so the card no longer falls through to a default face.
    final currentMood = moodProvider.currentMood;
    final moodEmoji = getMoodEmoji(currentMood);
    final moodColor = getMoodColor(currentMood);
    final latest = moodProvider.latestEntry;

    return GestureDetector(
      onTap: () => showMoodDialog(context),
      child: Container(
        padding: const EdgeInsets.all(16),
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
                    color: moodColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.sentiment_satisfied,
                    color: moodColor,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    isEnglish ? 'Today\'s Mood' : 'আজকের মুড',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Text(
                  moodEmoji,
                  style: const TextStyle(fontSize: 32),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        getMoodText(currentMood, isEnglish),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: moodColor,
                        ),
                      ),
                      Text(
                        latest?.notes?.isNotEmpty == true
                            ? latest!.notes!
                            : (isEnglish ? 'Tap to log a mood' : 'মুড লিখতে ট্যাপ করুন'),
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 12,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
