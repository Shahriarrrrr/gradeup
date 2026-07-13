import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/helpers.dart';
import '../models/course.dart';
import '../models/teaching.dart';
import '../providers/dashboard_provider.dart';
import '../providers/language_provider.dart';
import '../providers/student_provider.dart';

/// The student's enrolments: enrol in a catalogue course, record a grade, drop it.
class CoursesScreen extends StatefulWidget {
  const CoursesScreen({super.key});

  @override
  State<CoursesScreen> createState() => _CoursesScreenState();
}

class _CoursesScreenState extends State<CoursesScreen> {
  @override
  void initState() {
    super.initState();
    // The picker enrols against the shared catalogue, so fetch it up front.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<StudentProvider>().loadCatalog();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<LanguageProvider, StudentProvider>(
      builder: (context, languageProvider, studentProvider, child) {
        final isEnglish = languageProvider.currentLanguage == 'en';
        final courses = studentProvider.courses;

        return Scaffold(
          backgroundColor: const Color(0xFFF8FAFC),
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            iconTheme: const IconThemeData(color: Color(0xFF1F2937)),
            title: Text(
              isEnglish ? 'My Courses' : 'আমার কোর্স',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Color(0xFF1F2937),
              ),
            ),
          ),
          body: RefreshIndicator(
            onRefresh: studentProvider.refresh,
            child: courses.isEmpty
                ? ListView(
                    children: [
                      const SizedBox(height: 120),
                      Center(
                        child: Text(
                          isEnglish ? 'No courses yet' : 'এখনো কোন কোর্স নেই',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ),
                    ],
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: courses.length,
                    itemBuilder: (context, index) {
                      final course = courses[index];
                      return Dismissible(
                        key: ValueKey(course.id ?? course.code),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEF4444),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.delete_outline, color: Colors.white),
                        ),
                        onDismissed: (_) => studentProvider.deleteCourse(course),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey.withOpacity(0.15)),
                          ),
                          child: ListTile(
                            onTap: () =>
                                _showGradeSheet(context, studentProvider, isEnglish, course),
                            leading: Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: getGradeColor(course.grade).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Center(
                                child: Text(
                                  course.grade.isEmpty ? '—' : course.grade,
                                  style: TextStyle(
                                    color: getGradeColor(course.grade),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            title: Text(
                              course.name,
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            subtitle: Text(
                              '${course.code} · ${course.credits} '
                              '${isEnglish ? 'credits' : 'ক্রেডিট'}'
                              '${course.teacher.isEmpty ? '' : ' · ${course.teacher}'}',
                            ),
                            trailing: const Icon(Icons.edit_outlined, size: 18),
                          ),
                        ),
                      );
                    },
                  ),
          ),
          floatingActionButton: FloatingActionButton.extended(
            backgroundColor: const Color(0xFF667EEA),
            onPressed: () => _showEnrollSheet(context, studentProvider, isEnglish),
            icon: const Icon(Icons.add, color: Colors.white),
            label: Text(
              isEnglish ? 'Enrol' : 'কোর্স যোগ করুন',
              style: const TextStyle(color: Colors.white),
            ),
          ),
        );
      },
    );
  }

  /// Enrol in a catalogue course. The course code must exist in the catalogue,
  /// so this is a picker rather than a free-text field.
  void _showEnrollSheet(
    BuildContext context,
    StudentProvider studentProvider,
    bool isEnglish,
  ) {
    final available = studentProvider.enrollableCourses;
    CatalogCourse? selected = available.isEmpty ? null : available.first;
    final semesterController = TextEditingController(
      text: studentProvider.courses.isEmpty ? '' : studentProvider.courses.first.semester,
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheetState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
          ),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  isEnglish ? 'Enrol in a course' : 'কোর্সে ভর্তি হন',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                if (available.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Text(
                      isEnglish
                          ? 'You are already enrolled in every course in the catalogue.'
                          : 'ক্যাটালগের সব কোর্সে আপনি ইতিমধ্যে ভর্তি আছেন।',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  )
                else ...[
                  DropdownButtonFormField<CatalogCourse>(
                    value: selected,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: isEnglish ? 'Course' : 'কোর্স',
                      border: const OutlineInputBorder(),
                    ),
                    items: available
                        .map((c) => DropdownMenuItem(
                              value: c,
                              child: Text(c.label, overflow: TextOverflow.ellipsis),
                            ))
                        .toList(),
                    onChanged: (value) => setSheetState(() => selected = value),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: semesterController,
                    decoration: InputDecoration(
                      labelText: isEnglish ? 'Trimester' : 'ট্রাইমেস্টার',
                      hintText: 'Summer 2026',
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF667EEA),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: () async {
                        final course = selected;
                        if (course == null) return;

                        final ok = await studentProvider.addCourse(
                          Course(
                            name: course.name,
                            code: course.code,
                            grade: '',
                            credits: course.credits,
                            semester: semesterController.text.trim(),
                          ),
                        );
                        if (!sheetContext.mounted) return;
                        Navigator.pop(sheetContext);
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(ok
                                ? (isEnglish ? 'Enrolled' : 'ভর্তি সম্পন্ন')
                                : (isEnglish
                                    ? 'Could not enrol in that course'
                                    : 'ভর্তি হওয়া যায়নি')),
                            backgroundColor: ok
                                ? const Color(0xFF10B981)
                                : const Color(0xFFEF4444),
                          ),
                        );
                      },
                      child: Text(
                        isEnglish ? 'Enrol' : 'ভর্তি হন',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Name, code and credits belong to the catalogue entry — only the grade and
  /// the trimester are the student's to edit.
  void _showGradeSheet(
    BuildContext context,
    StudentProvider studentProvider,
    bool isEnglish,
    Course course,
  ) {
    String grade = course.grade;
    final semesterController = TextEditingController(text: course.semester);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheetState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
          ),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  course.name,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(
                  '${course.code}${course.teacher.isEmpty ? '' : ' · ${course.teacher}'}',
                  style: TextStyle(color: Colors.grey[600], fontSize: 13),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: grade.isEmpty ? null : grade,
                  decoration: InputDecoration(
                    labelText: isEnglish ? 'Grade' : 'গ্রেড',
                    border: const OutlineInputBorder(),
                  ),
                  items: kGradeOptions
                      .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                      .toList(),
                  onChanged: (value) => setSheetState(() => grade = value ?? ''),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: semesterController,
                  decoration: InputDecoration(
                    labelText: isEnglish ? 'Trimester' : 'ট্রাইমেস্টার',
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF667EEA),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: () async {
                      final ok = await studentProvider.updateCourse(course, {
                        'grade': grade,
                        'semester': semesterController.text.trim(),
                      });
                      if (!sheetContext.mounted) return;
                      Navigator.pop(sheetContext);
                      if (!context.mounted) return;
                      if (ok) {
                        // A grade change writes an activity entry server-side.
                        context.read<DashboardProvider>().refreshActivities();
                      }
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(ok
                              ? (isEnglish ? 'Course saved' : 'কোর্স সংরক্ষিত')
                              : (isEnglish
                                  ? 'Could not save the course'
                                  : 'কোর্স সংরক্ষণ করা যায়নি')),
                          backgroundColor:
                              ok ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                        ),
                      );
                    },
                    child: Text(
                      isEnglish ? 'Save' : 'সংরক্ষণ',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
