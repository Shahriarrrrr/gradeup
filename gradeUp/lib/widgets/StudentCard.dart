import 'package:flutter/material.dart';

import '../providers/student_provider.dart';
import 'StudentStat.dart';

class StudentCard extends StatelessWidget {
  final StudentProvider studentProvider;
  final bool isEnglish;

  const StudentCard({
    Key? key,
    required this.studentProvider,
    this.isEnglish = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final profile = studentProvider.profile;
    final hasImage = profile.profileImage.isNotEmpty;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF667EEA).withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: CircleAvatar(
                  radius: 45,
                  backgroundColor: Colors.white,
                  backgroundImage:
                      hasImage ? NetworkImage(profile.profileImage) : null,
                  child: hasImage
                      ? null
                      : Text(
                          profile.initials,
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF667EEA),
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${isEnglish ? 'ID' : 'আইডি'}: ${profile.studentId}',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      profile.department,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${profile.university} • '
                      '${isEnglish ? 'Semester' : 'সেমিস্টার'} ${profile.semester}',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: StudentStat(
                  title: isEnglish ? 'GPA' : 'জিপিএ',
                  value: profile.currentGPA.toStringAsFixed(2),
                  icon: Icons.school,
                ),
              ),
              Expanded(
                child: StudentStat(
                  title: isEnglish ? 'Rank' : 'র‍্যাঙ্ক',
                  value: profile.rankLabel,
                  icon: Icons.emoji_events,
                ),
              ),
              Expanded(
                child: StudentStat(
                  title: isEnglish ? 'Credits' : 'ক্রেডিট',
                  value:
                      '${profile.completedCredits}/${profile.totalCredits}',
                  icon: Icons.book,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
