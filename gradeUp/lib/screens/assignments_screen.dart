import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/utils.dart';
import '../models/assignment.dart';
import '../providers/dashboard_provider.dart';
import '../providers/language_provider.dart';
import '../providers/student_provider.dart';

/// The "View All" destination for deadlines: every assignment, with the create,
/// status-change and delete actions the REST API has always supported.
class AssignmentsScreen extends StatelessWidget {
  const AssignmentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<LanguageProvider, StudentProvider>(
      builder: (context, languageProvider, studentProvider, child) {
        final isEnglish = languageProvider.currentLanguage == 'en';
        final assignments = studentProvider.assignments;

        return Scaffold(
          backgroundColor: const Color(0xFFF8FAFC),
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            title: Text(
              isEnglish ? 'Assignments' : 'অ্যাসাইনমেন্ট',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Color(0xFF1F2937),
              ),
            ),
            iconTheme: const IconThemeData(color: Color(0xFF1F2937)),
          ),
          body: RefreshIndicator(
            onRefresh: studentProvider.refresh,
            child: assignments.isEmpty
                ? ListView(
                    children: [
                      const SizedBox(height: 120),
                      Center(
                        child: Text(
                          isEnglish
                              ? 'No assignments yet'
                              : 'এখনো কোন অ্যাসাইনমেন্ট নেই',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ),
                    ],
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: assignments.length,
                    itemBuilder: (context, index) => _AssignmentTile(
                      assignment: assignments[index],
                      isEnglish: isEnglish,
                    ),
                  ),
          ),
          floatingActionButton: FloatingActionButton.extended(
            backgroundColor: const Color(0xFF667EEA),
            onPressed: () => _showAddSheet(context, studentProvider, isEnglish),
            icon: const Icon(Icons.add, color: Colors.white),
            label: Text(
              isEnglish ? 'Add' : 'যোগ করুন',
              style: const TextStyle(color: Colors.white),
            ),
          ),
        );
      },
    );
  }

  void _showAddSheet(
    BuildContext context,
    StudentProvider studentProvider,
    bool isEnglish,
  ) {
    final titleController = TextEditingController();
    final courseController = TextEditingController();
    final descriptionController = TextEditingController();
    var dueDate = DateTime.now().add(const Duration(days: 7));
    var priority = 'medium';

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
                  isEnglish ? 'New Assignment' : 'নতুন অ্যাসাইনমেন্ট',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: titleController,
                  decoration: InputDecoration(
                    labelText: isEnglish ? 'Title' : 'শিরোনাম',
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: courseController,
                  decoration: InputDecoration(
                    labelText: isEnglish ? 'Course code' : 'কোর্স কোড',
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descriptionController,
                  decoration: InputDecoration(
                    labelText: isEnglish ? 'Description' : 'বিবরণ',
                    border: const OutlineInputBorder(),
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.calendar_today, size: 16),
                        label: Text(AppUtils.formatDate(dueDate)),
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: sheetContext,
                            initialDate: dueDate,
                            firstDate: DateTime.now()
                                .subtract(const Duration(days: 365)),
                            lastDate:
                                DateTime.now().add(const Duration(days: 730)),
                          );
                          if (picked != null) {
                            setSheetState(() => dueDate = picked);
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: priority,
                        decoration: InputDecoration(
                          labelText: isEnglish ? 'Priority' : 'অগ্রাধিকার',
                          border: const OutlineInputBorder(),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                        ),
                        items: const [
                          DropdownMenuItem(value: 'high', child: Text('High')),
                          DropdownMenuItem(
                              value: 'medium', child: Text('Medium')),
                          DropdownMenuItem(value: 'low', child: Text('Low')),
                        ],
                        onChanged: (value) =>
                            setSheetState(() => priority = value ?? 'medium'),
                      ),
                    ),
                  ],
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
                      final title = titleController.text.trim();
                      final course = courseController.text.trim();
                      if (title.isEmpty || course.isEmpty) return;

                      final saved = await studentProvider.addAssignment(
                        Assignment(
                          title: title,
                          course: course,
                          dueDate: dueDate,
                          status: 'Not Started',
                          description: descriptionController.text.trim(),
                          priority: priority,
                        ),
                      );
                      if (!sheetContext.mounted) return;
                      Navigator.pop(sheetContext);
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(saved
                              ? (isEnglish ? 'Assignment added' : 'যোগ হয়েছে')
                              : (isEnglish
                                  ? 'Could not save the assignment'
                                  : 'সংরক্ষণ করা যায়নি')),
                          backgroundColor: saved
                              ? const Color(0xFF10B981)
                              : const Color(0xFFEF4444),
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

class _AssignmentTile extends StatelessWidget {
  final Assignment assignment;
  final bool isEnglish;

  const _AssignmentTile({required this.assignment, required this.isEnglish});

  Color get _priorityColor {
    switch (assignment.priority) {
      case 'high':
        return const Color(0xFFEF4444);
      case 'low':
        return const Color(0xFF10B981);
      default:
        return const Color(0xFFF59E0B);
    }
  }

  @override
  Widget build(BuildContext context) {
    final studentProvider = context.read<StudentProvider>();

    return Dismissible(
      key: ValueKey(assignment.id ?? assignment.title),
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
      onDismissed: (_) async {
        final ok = await studentProvider.deleteAssignment(assignment);
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(ok
                ? (isEnglish ? 'Assignment deleted' : 'মুছে ফেলা হয়েছে')
                : (isEnglish ? 'Delete failed' : 'মুছে ফেলা যায়নি')),
            backgroundColor:
                ok ? const Color(0xFF10B981) : const Color(0xFFEF4444),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.withOpacity(0.15)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: _priorityColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    assignment.title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      decoration: assignment.isCompleted
                          ? TextDecoration.lineThrough
                          : null,
                      color: assignment.isCompleted
                          ? Colors.grey
                          : const Color(0xFF1F2937),
                    ),
                  ),
                ),
                Text(
                  AppUtils.formatDate(assignment.dueDate),
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              assignment.description.isEmpty
                  ? assignment.course
                  : '${assignment.course} — ${assignment.description}',
              style: TextStyle(fontSize: 13, color: Colors.grey[600]),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: Assignment.statuses.map((status) {
                final selected = assignment.status == status;
                return ChoiceChip(
                  label: Text(status, style: const TextStyle(fontSize: 12)),
                  selected: selected,
                  onSelected: (_) async {
                    if (selected) return;
                    final ok = await studentProvider.setAssignmentStatus(
                        assignment, status);
                    if (!context.mounted) return;
                    if (ok) {
                      context.read<DashboardProvider>().refreshActivities();
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(isEnglish
                              ? 'Could not update the status'
                              : 'স্ট্যাটাস আপডেট করা যায়নি'),
                          backgroundColor: const Color(0xFFEF4444),
                        ),
                      );
                    }
                  },
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
