import 'package:flutter/material.dart';
import 'package:gradeup/screens/performance_screen.dart';
import 'package:gradeup/screens/profile_screen.dart';
import 'package:gradeup/screens/resources_screen.dart';
import 'package:provider/provider.dart';

import '../providers/language_provider.dart';
import 'chat_screen.dart';
import 'home_screen.dart';
class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const HomeView(),
    const PerformanceView(),
    const ChatView(),
    const ResourcesView(),
    const ProfileView(),
  ];

  @override
  Widget build(BuildContext context) {
    return Consumer<LanguageProvider>(
      builder: (context, languageProvider, child) {
        final isEnglish = languageProvider.currentLanguage == 'en';

        return Scaffold(
          body: _screens[_currentIndex],
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: (index) => setState(() => _currentIndex = index),
            type: BottomNavigationBarType.fixed,
            selectedItemColor: Theme.of(context).primaryColor,
            items: [
              BottomNavigationBarItem(
                icon: const Icon(Icons.home_outlined),
                activeIcon: const Icon(Icons.home),
                label: isEnglish ? 'Home' : 'হোম',
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.analytics_outlined),
                activeIcon: const Icon(Icons.analytics),
                label: isEnglish ? 'Performance' : 'পারফরমেন্স',
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.chat_bubble_outline),
                activeIcon: const Icon(Icons.chat_bubble),
                label: isEnglish ? 'AI Chat' : 'এআই চ্যাট',
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.library_books_outlined),
                activeIcon: const Icon(Icons.library_books),
                label: isEnglish ? 'Resources' : 'রিসোর্স',
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.person_outline),
                activeIcon: const Icon(Icons.person),
                label: isEnglish ? 'Profile' : 'প্রোফাইল',
              ),
            ],
          ),
        );
      },
    );
  }
}
