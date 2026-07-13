import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/api_config.dart';
import '../providers/auth_provider.dart';

/// Admins manage data through the Django admin, not the student app — this
/// screen says so plainly instead of dropping them into a student dashboard
/// with no data behind it.
class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  /// The API base is ".../api"; the admin lives next to it at ".../admin/".
  String get _adminUrl {
    final base = ApiConfig.baseUrl;
    final root = base.endsWith('/api') ? base.substring(0, base.length - 4) : base;
    return '${root.isEmpty ? '' : root}/admin/';
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Administrator',
          style: TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF1F2937)),
        ),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            icon: const Icon(Icons.logout_rounded, color: Color(0xFF1F2937)),
            onPressed: () => context.read<AuthProvider>().logout(),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.admin_panel_settings_outlined,
                    size: 72, color: Color(0xFF667EEA)),
                const SizedBox(height: 16),
                Text(
                  'Signed in as ${auth.user?.name ?? 'admin'}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1F2937),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Departments, faculty, the course catalogue and student records '
                  'are managed from the Django admin.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey[700], height: 1.5),
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.withOpacity(0.2)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.open_in_new, size: 18, color: Color(0xFF667EEA)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SelectableText(
                          _adminUrl,
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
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
