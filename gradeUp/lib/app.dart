import 'package:flutter/material.dart';
import 'package:gradeup/screens/bottombar.dart';
import 'package:provider/provider.dart';

import 'core/theme.dart';
import 'providers/auth_provider.dart';
import 'providers/chat_provider.dart';
import 'providers/dashboard_provider.dart';
import 'providers/language_provider.dart';
import 'providers/mood_provider.dart';
import 'providers/notification_provider.dart';
import 'providers/resource_provider.dart';
import 'providers/student_provider.dart';
import 'providers/teacher_provider.dart';
import 'screens/admin_screen.dart';
import 'screens/login_screen.dart';
import 'screens/teacher_home_screen.dart';

class GradeUpApp extends StatelessWidget {
  const GradeUpApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
        // Owns the session and the ApiService that carries the token.
        ChangeNotifierProvider(create: (_) => AuthProvider()),
      ],
      child: Consumer<LanguageProvider>(
        builder: (context, languageProvider, child) {
          return MaterialApp(
            title: 'GradeUp',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: ThemeMode.system,
            home: const AuthGate(),
            builder: (context, child) {
              return MediaQuery(
                // Ensure text scaling doesn't break the UI
                data: MediaQuery.of(context).copyWith(
                  textScaler: TextScaler.linear(
                    MediaQuery.textScalerOf(context).scale(1.0).clamp(0.8, 1.2),
                  ),
                ),
                child: child!,
              );
            },
          );
        },
      ),
    );
  }
}

/// Decides what the app shows: a splash while the saved token is checked, the
/// login screen when signed out, and a role-appropriate home when signed in.
///
/// The data providers are created *below* this gate and keyed on the token, so
/// signing in as someone else builds a fresh set — one user's data can never be
/// left on screen for the next.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    if (auth.isRestoring) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (!auth.isLoggedIn) {
      return const LoginScreen();
    }

    final api = auth.api;
    final sessionKey = ValueKey(auth.token);
    final user = auth.user!;

    if (user.isTeacher) {
      return ChangeNotifierProvider(
        key: sessionKey,
        create: (_) => TeacherProvider(api: api),
        child: const TeacherHomeScreen(),
      );
    }

    if (user.isAdmin) {
      return const AdminScreen();
    }

    if (!user.isStudent) {
      return _UnknownRoleScreen(role: user.role);
    }

    return MultiProvider(
      key: sessionKey,
      providers: [
        ChangeNotifierProvider(create: (_) => StudentProvider(api: api)),
        ChangeNotifierProvider(create: (_) => DashboardProvider(api: api)),
        ChangeNotifierProvider(create: (_) => NotificationProvider(api: api)),
        ChangeNotifierProvider(create: (_) => ChatProvider(api: api)),
        ChangeNotifierProvider(create: (_) => MoodProvider(api: api)),
        ChangeNotifierProvider(create: (_) => ResourceProvider(api: api)),
      ],
      child: const MainApp(),
    );
  }
}

/// A user account with no student or teacher record behind it — better to say so
/// than to render an empty dashboard.
class _UnknownRoleScreen extends StatelessWidget {
  final String role;

  const _UnknownRoleScreen({required this.role});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.help_outline, size: 64, color: Color(0xFF9CA3AF)),
              const SizedBox(height: 16),
              Text(
                'This account ($role) has no student or faculty record linked to it. '
                'Ask an administrator to set one up.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey[700], height: 1.5),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => context.read<AuthProvider>().logout(),
                child: const Text('Sign out'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
