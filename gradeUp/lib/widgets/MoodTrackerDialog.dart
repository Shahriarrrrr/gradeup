import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/language_provider.dart';
import '../providers/mood_provider.dart';
class MoodTrackerDialog extends StatefulWidget {
  const MoodTrackerDialog({super.key});

  @override
  State<MoodTrackerDialog> createState() => _MoodTrackerDialogState();
}

class _MoodTrackerDialogState extends State<MoodTrackerDialog> {
  String _selectedMood = 'good';
  final _notesController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Consumer<LanguageProvider>(
      builder: (context, languageProvider, child) {
        final isEnglish = languageProvider.currentLanguage == 'en';

        return AlertDialog(
          title: Text(isEnglish ? 'How are you feeling?' : 'আপনার মন কেমন?'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildMoodOption('excellent', '😄', Colors.green),
                  _buildMoodOption('good', '😊', Colors.lightGreen),
                  _buildMoodOption('okay', '😐', Colors.orange),
                  _buildMoodOption('bad', '😟', Colors.red),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _notesController,
                decoration: InputDecoration(
                  labelText: isEnglish ? 'Notes (optional)' : 'নোটস (ঐচ্ছিক)',
                  border: const OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(isEnglish ? 'Cancel' : 'বাতিল'),
            ),
            ElevatedButton(
              onPressed: () {
                Provider.of<MoodProvider>(context, listen: false)
                    .updateMood(_selectedMood, _notesController.text);
                Navigator.pop(context);
              },
              child: Text(isEnglish ? 'Save' : 'সেভ'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildMoodOption(String mood, String emoji, Color color) {
    return GestureDetector(
      onTap: () => setState(() => _selectedMood = mood),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          border: Border.all(
            color: _selectedMood == mood ? color : Colors.transparent,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(emoji, style: const TextStyle(fontSize: 24)),
      ),
    );
  }
}
