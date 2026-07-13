import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/language_provider.dart';
import '../providers/student_provider.dart';
import 'assignments_screen.dart';
import 'courses_screen.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animationController, curve: Curves.easeOutBack));

    _animationController.forward();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<LanguageProvider, StudentProvider>(
      builder: (context, languageProvider, studentProvider, child) {
        final isEnglish = languageProvider.currentLanguage == 'en';
        final profile = studentProvider.profile;

        return Scaffold(
          backgroundColor: const Color(0xFFF8FAFC),
          body: RefreshIndicator(
            onRefresh: studentProvider.refresh,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                // Modern App Bar with gradient
                SliverAppBar(
                  expandedHeight: 280,
                  pinned: true,
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  flexibleSpace: FlexibleSpaceBar(
                    background: Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xFF667EEA),
                            Color(0xFF764BA2),
                            Color(0xFF8B5FBF),
                          ],
                        ),
                      ),
                      child: SafeArea(
                        child: FadeTransition(
                          opacity: _fadeAnimation,
                          child: SlideTransition(
                            position: _slideAnimation,
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  // Profile Avatar — initials come from the real name.
                                  Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.white.withOpacity(0.3),
                                        width: 3,
                                      ),
                                    ),
                                    child: CircleAvatar(
                                      radius: 50,
                                      backgroundColor: Colors.white,
                                      backgroundImage: profile.profileImage.isNotEmpty
                                          ? NetworkImage(profile.profileImage)
                                          : null,
                                      child: profile.profileImage.isNotEmpty
                                          ? null
                                          : Text(
                                              profile.initials,
                                              style: const TextStyle(
                                                fontSize: 28,
                                                fontWeight: FontWeight.bold,
                                                color: Color(0xFF667EEA),
                                              ),
                                            ),
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    profile.name,
                                    style: const TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${isEnglish ? 'ID' : 'আইডি'}: ${profile.studentId}',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 16, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      profile.department,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  // Decoded from the student ID by the server.
                                  Text(
                                    '${profile.intake} intake · '
                                    '${isEnglish ? 'Trimester' : 'ট্রাইমেস্টার'} '
                                    '${profile.semester}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.white.withOpacity(0.85),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  actions: [
                    Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: IconButton(
                        icon: const Icon(Icons.edit_outlined, color: Colors.white),
                        onPressed: () =>
                            _showEditProfileSheet(context, studentProvider, isEnglish),
                      ),
                    ),
                  ],
                ),

                // Content
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        _buildStatsSection(context, studentProvider, isEnglish),
                        const SizedBox(height: 24),
                        _buildQuickActionsSection(context, studentProvider, isEnglish),
                        const SizedBox(height: 24),
                        _buildSettingsSection(
                            context, languageProvider, studentProvider, isEnglish),
                        const SizedBox(height: 24),
                        _buildAdditionalSection(context, isEnglish),
                        const SizedBox(height: 100),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatsSection(
      BuildContext context, StudentProvider studentProvider, bool isEnglish) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            isEnglish ? 'Academic Overview' : 'একাডেমিক ওভারভিউ',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildModernStatCard(
                context,
                isEnglish ? 'CGPA' : 'সিজিপিএ',
                studentProvider.currentGPA.toStringAsFixed(2),
                Icons.star_rounded,
                const Color(0xFFF59E0B),
                const Color(0xFFFEF3C7),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildModernStatCard(
                context,
                isEnglish ? 'Credits' : 'ক্রেডিট',
                '${studentProvider.completedCredits}/${studentProvider.totalCredits}',
                Icons.book_rounded,
                const Color(0xFF10B981),
                const Color(0xFFD1FAE5),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildModernStatCard(
                context,
                isEnglish ? 'Courses' : 'কোর্স',
                studentProvider.courses.length.toString(),
                Icons.school_rounded,
                const Color(0xFF667EEA),
                const Color(0xFFE0E7FF),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildModernStatCard(BuildContext context, String title, String value,
      IconData icon, Color color, Color bgColor) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 12),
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
            title,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionsSection(
      BuildContext context, StudentProvider studentProvider, bool isEnglish) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            isEnglish ? 'Quick Actions' : 'দ্রুত কাজ',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildActionCard(
                context,
                Icons.person_outline_rounded,
                isEnglish ? 'Edit Profile' : 'প্রোফাইল এডিট',
                const Color(0xFF667EEA),
                () => _showEditProfileSheet(context, studentProvider, isEnglish),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildActionCard(
                context,
                Icons.menu_book_rounded,
                isEnglish ? 'My Courses' : 'আমার কোর্স',
                const Color(0xFF10B981),
                () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CoursesScreen()),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildActionCard(
                context,
                Icons.assignment_outlined,
                isEnglish ? 'Assignments' : 'অ্যাসাইনমেন্ট',
                const Color(0xFFF59E0B),
                () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AssignmentsScreen()),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionCard(BuildContext context, IconData icon, String title,
      Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.2)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.grey[700],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsSection(BuildContext context, LanguageProvider languageProvider,
      StudentProvider studentProvider, bool isEnglish) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            isEnglish ? 'Settings & Preferences' : 'সেটিংস ও পছন্দ',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937),
            ),
          ),
        ),
        const SizedBox(height: 16),
        _buildModernMenuItem(
          context,
          Icons.notifications_outlined,
          isEnglish ? 'Notifications' : 'বিজ্ঞপ্তি',
          isEnglish
              ? 'Manage your notification preferences'
              : 'আপনার বিজ্ঞপ্তি পছন্দ পরিচালনা করুন',
          const Color(0xFF667EEA),
          () => _showNotificationSettings(context, studentProvider, isEnglish),
        ),
        _buildModernMenuItem(
          context,
          Icons.language_outlined,
          isEnglish ? 'Language' : 'ভাষা',
          isEnglish ? 'Currently: English' : 'বর্তমানে: বাংলা',
          const Color(0xFF10B981),
          () async {
            await languageProvider.toggleLanguage();
            // Persist the choice on the profile too, so it survives a reinstall.
            await studentProvider
                .updateProfile({'language': languageProvider.currentLanguage});
            if (!context.mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(isEnglish
                    ? 'Language changed to Bangla'
                    : 'Language changed to English'),
                backgroundColor: const Color(0xFF10B981),
              ),
            );
          },
        ),
        _buildModernMenuItem(
          context,
          Icons.flag_outlined,
          isEnglish ? 'Target GPA' : 'লক্ষ্য জিপিএ',
          '${isEnglish ? 'Currently' : 'বর্তমানে'}: '
              '${studentProvider.targetGPA.toStringAsFixed(2)}',
          const Color(0xFF8B5CF6),
          () => _showTargetGPADialog(context, studentProvider, isEnglish),
        ),
      ],
    );
  }

  Widget _buildAdditionalSection(BuildContext context, bool isEnglish) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            isEnglish ? 'Support & Information' : 'সহায়তা ও তথ্য',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937),
            ),
          ),
        ),
        const SizedBox(height: 16),
        _buildModernMenuItem(
          context,
          Icons.info_outline_rounded,
          isEnglish ? 'About GradeUp' : 'গ্রেডআপ সম্পর্কে',
          isEnglish ? 'App version 1.0.0' : 'অ্যাপ সংস্করণ ১.০.০',
          const Color(0xFF6B7280),
          () => _showAboutDialog(context, isEnglish),
        ),
        _buildModernMenuItem(
          context,
          Icons.logout_rounded,
          isEnglish ? 'Sign Out' : 'সাইন আউট',
          isEnglish ? 'Sign out of your account' : 'আপনার অ্যাকাউন্ট থেকে সাইন আউট করুন',
          const Color(0xFFEF4444),
          () => _showLogoutDialog(context, isEnglish),
          isDestructive: true,
        ),
      ],
    );
  }

  Widget _buildModernMenuItem(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle,
    Color color,
    VoidCallback onTap, {
    bool isDestructive = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 16,
            color: isDestructive ? const Color(0xFFEF4444) : const Color(0xFF1F2937),
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[600],
          ),
        ),
        trailing: Icon(
          Icons.arrow_forward_ios_rounded,
          size: 16,
          color: Colors.grey[400],
        ),
        onTap: onTap,
      ),
    );
  }

  /// The edit sheet now round-trips through `PATCH /api/profile/`.
  void _showEditProfileSheet(
      BuildContext context, StudentProvider studentProvider, bool isEnglish) {
    final profile = studentProvider.profile;
    final nameController = TextEditingController(text: profile.name);
    final emailController = TextEditingController(text: profile.email);
    final studentIdController = TextEditingController(text: profile.studentId);
    final universityController = TextEditingController(text: profile.university);
    final departmentController = TextEditingController(text: profile.department);
    var saving = false;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheetState) => Padding(
          padding:
              EdgeInsets.only(bottom: MediaQuery.of(sheetContext).viewInsets.bottom),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    isEnglish ? 'Edit Profile' : 'প্রোফাইল সম্পাদনা',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: nameController,
                    decoration: InputDecoration(
                      labelText: isEnglish ? 'Full Name' : 'পূর্ণ নাম',
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      labelText: isEnglish ? 'Email' : 'ইমেইল',
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: studentIdController,
                    decoration: InputDecoration(
                      labelText: isEnglish ? 'Student ID' : 'শিক্ষার্থী আইডি',
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: universityController,
                    decoration: InputDecoration(
                      labelText: isEnglish ? 'University' : 'বিশ্ববিদ্যালয়',
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: departmentController,
                    decoration: InputDecoration(
                      labelText: isEnglish ? 'Department' : 'বিভাগ',
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: saving
                          ? null
                          : () async {
                              setSheetState(() => saving = true);
                              final ok = await studentProvider.updateProfile({
                                'name': nameController.text.trim(),
                                'email': emailController.text.trim(),
                                'studentId': studentIdController.text.trim(),
                                'university': universityController.text.trim(),
                                'department': departmentController.text.trim(),
                              });
                              if (!sheetContext.mounted) return;
                              Navigator.pop(sheetContext);
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(ok
                                      ? (isEnglish
                                          ? 'Profile saved'
                                          : 'প্রোফাইল সংরক্ষিত হয়েছে')
                                      : (isEnglish
                                          ? 'Could not save your profile'
                                          : 'প্রোফাইল সংরক্ষণ করা যায়নি')),
                                  backgroundColor: ok
                                      ? const Color(0xFF10B981)
                                      : const Color(0xFFEF4444),
                                ),
                              );
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF667EEA),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: saving
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              isEnglish ? 'Save Changes' : 'পরিবর্তন সংরক্ষণ করুন',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The three switches persist to the profile, and the backend honours them
  /// when deciding whether to raise a notification.
  void _showNotificationSettings(
      BuildContext context, StudentProvider studentProvider, bool isEnglish) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => Consumer<StudentProvider>(
        builder: (sheetContext, provider, child) {
          final profile = provider.profile;
          return Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  isEnglish ? 'Notification Settings' : 'বিজ্ঞপ্তি সেটিংস',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                SwitchListTile(
                  title: Text(isEnglish ? 'Push Notifications' : 'পুশ বিজ্ঞপ্তি'),
                  subtitle: Text(
                      isEnglish ? 'Receive app notifications' : 'অ্যাপ বিজ্ঞপ্তি গ্রহণ করুন'),
                  value: profile.pushNotifications,
                  onChanged: (value) =>
                      provider.updateProfile({'pushNotifications': value}),
                ),
                SwitchListTile(
                  title: Text(isEnglish ? 'Email Notifications' : 'ইমেইল বিজ্ঞপ্তি'),
                  subtitle: Text(
                      isEnglish ? 'Receive email updates' : 'ইমেইল আপডেট গ্রহণ করুন'),
                  value: profile.emailNotifications,
                  onChanged: (value) =>
                      provider.updateProfile({'emailNotifications': value}),
                ),
                SwitchListTile(
                  title: Text(isEnglish ? 'Grade Updates' : 'গ্রেড আপডেট'),
                  subtitle: Text(isEnglish
                      ? 'Notify when grades change'
                      : 'গ্রেড পরিবর্তনের সময় জানান'),
                  value: profile.gradeUpdates,
                  onChanged: (value) => provider.updateProfile({'gradeUpdates': value}),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showTargetGPADialog(
      BuildContext context, StudentProvider studentProvider, bool isEnglish) {
    final controller = TextEditingController(
      text: studentProvider.targetGPA.toStringAsFixed(2),
    );

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(isEnglish ? 'Target GPA' : 'লক্ষ্য জিপিএ'),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            hintText: '4.00',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(isEnglish ? 'Cancel' : 'বাতিল'),
          ),
          ElevatedButton(
            onPressed: () async {
              final value = double.tryParse(controller.text.trim());
              if (value == null || value < 0 || value > 4) {
                ScaffoldMessenger.of(dialogContext).showSnackBar(
                  SnackBar(
                    content: Text(isEnglish
                        ? 'Enter a GPA between 0.00 and 4.00'
                        : '০.০০ থেকে ৪.০০ এর মধ্যে দিন'),
                    backgroundColor: const Color(0xFFEF4444),
                  ),
                );
                return;
              }
              await studentProvider.updateProfile({'targetGPA': value});
              if (!dialogContext.mounted) return;
              Navigator.pop(dialogContext);
            },
            child: Text(isEnglish ? 'Save' : 'সংরক্ষণ'),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog(BuildContext context, bool isEnglish) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isEnglish ? 'About GradeUp' : 'গ্রেডআপ সম্পর্কে'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isEnglish
                  ? 'GradeUp is an AI-powered academic performance prediction and tracking app designed for Bangladeshi university students.'
                  : 'গ্রেডআপ একটি এআই চালিত একাডেমিক পারফরম্যান্স প্রেডিকশন এবং ট্র্যাকিং অ্যাপ যা বাংলাদেশী বিশ্ববিদ্যালয়ের শিক্ষার্থীদের জন্য ডিজাইন করা।',
            ),
            const SizedBox(height: 16),
            Text(
              isEnglish ? 'Version: 1.0.0' : 'সংস্করণ: ১.০.০',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(isEnglish ? 'Close' : 'বন্ধ করুন'),
          ),
        ],
      ),
    );
  }

  /// Really signs out: invalidates the token server-side and drops it locally,
  /// which sends the app back to the login screen.
  void _showLogoutDialog(BuildContext context, bool isEnglish) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(isEnglish ? 'Sign Out' : 'সাইন আউট'),
        content: Text(
          isEnglish
              ? 'Are you sure you want to sign out of your account?'
              : 'আপনি কি নিশ্চিত যে আপনি আপনার অ্যাকাউন্ট থেকে সাইন আউট করতে চান?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(isEnglish ? 'Cancel' : 'বাতিল'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              context.read<AuthProvider>().logout();
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFEF4444)),
            child: Text(
              isEnglish ? 'Sign Out' : 'সাইন আউট',
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }
}
