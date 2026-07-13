// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import '../core/theme.dart';
// import '../providers/language_provider.dart';
// import '../providers/student_provider.dart';
// import '../providers/chat_provider.dart';
// import '../providers/mood_provider.dart';
// import '../providers/resource_provider.dart';
// import '../routes/app_routes.dart';
// import '../screens/home_screen.dart';
// import '../screens/performance_screen.dart';
// import '../screens/chat_screen.dart';
// import '../screens/resources_screen.dart';
// import '../screens/profile_screen.dart';
//
// class GradeUpApp extends StatelessWidget {
//   const GradeUpApp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return MultiProvider(
//       providers: [
//         ChangeNotifierProvider(create: (_) => LanguageProvider()),
//         ChangeNotifierProvider(create: (_) => StudentProvider()),
//         ChangeNotifierProvider(create: (_) => ChatProvider()),
//         ChangeNotifierProvider(create: (_) => MoodProvider()),
//         ChangeNotifierProvider(create: (_) => ResourceProvider()),
//       ],
//       child: Consumer<LanguageProvider>(
//         builder: (context, languageProvider, child) {
//           return MaterialApp(
//             title: 'GradeUp',
//             debugShowCheckedModeBanner: false,
//             theme: AppTheme.lightTheme,
//             darkTheme: AppTheme.darkTheme,
//             themeMode: ThemeMode.system,
//             home: const MainNavigation(),
//             // routes: AppRoutes.routes,
//           );
//         },
//       ),
//     );
//   }
// }
//
// class MainNavigation extends StatefulWidget {
//   const MainNavigation({super.key});
//
//   @override
//   State<MainNavigation> createState() => _MainNavigationState();
// }
//
// class _MainNavigationState extends State<MainNavigation> {
//   int _currentIndex = 0;
//   late PageController _pageController;
//
//   final List<Widget> _screens = [
//     const HomeScreen(),
//     const PerformanceScreen(),
//     const ChatScreen(),
//     const ResourcesScreen(),
//     const ProfileScreen(),
//   ];
//
//   @override
//   void initState() {
//     super.initState();
//     _pageController = PageController(initialPage: _currentIndex);
//
//     // Initialize providers
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       _initializeProviders();
//     });
//   }
//
//   @override
//   void dispose() {
//     _pageController.dispose();
//     super.dispose();
//   }
//
//   void _initializeProviders() {
//     Provider.of<LanguageProvider>(context, listen: false).loadLanguage();
//     Provider.of<StudentProvider>(context, listen: false).loadStudent();
//     Provider.of<MoodProvider>(context, listen: false).loadMoodEntries();
//     Provider.of<ResourceProvider>(context, listen: false).loadResources();
//   }
//
//   void _onBottomNavTapped(int index) {
//     setState(() {
//       _currentIndex = index;
//     });
//     _pageController.animateToPage(
//       index,
//       duration: const Duration(milliseconds: 300),
//       curve: Curves.easeInOut,
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Consumer<LanguageProvider>(
//       builder: (context, languageProvider, child) {
//         final isEnglish = languageProvider.currentLanguage == 'en';
//
//         return Scaffold(
//           body: PageView(
//             controller: _pageController,
//             onPageChanged: (index) {
//               setState(() {
//                 _currentIndex = index;
//               });
//             },
//             children: _screens,
//           ),
//           bottomNavigationBar: Container(
//             decoration: BoxDecoration(
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.black.withOpacity(0.1),
//                   blurRadius: 10,
//                   offset: const Offset(0, -2),
//                 ),
//               ],
//             ),
//             child: BottomNavigationBar(
//               currentIndex: _currentIndex,
//               onTap: _onBottomNavTapped,
//               type: BottomNavigationBarType.fixed,
//               selectedItemColor: Theme.of(context).primaryColor,
//               unselectedItemColor: Colors.grey,
//               selectedFontSize: 12,
//               unselectedFontSize: 12,
//               items: [
//                 BottomNavigationBarItem(
//                   icon: const Icon(Icons.home_outlined),
//                   activeIcon: const Icon(Icons.home),
//                   label: isEnglish ? 'Home' : 'হোম',
//                 ),
//                 BottomNavigationBarItem(
//                   icon: const Icon(Icons.analytics_outlined),
//                   activeIcon: const Icon(Icons.analytics),
//                   label: isEnglish ? 'Performance' : 'পারফরমেন্স',
//                 ),
//                 BottomNavigationBarItem(
//                   icon: const Icon(Icons.chat_bubble_outline),
//                   activeIcon: const Icon(Icons.chat_bubble),
//                   label: isEnglish ? 'AI Chat' : 'এআই চ্যাট',
//                 ),
//                 BottomNavigationBarItem(
//                   icon: const Icon(Icons.library_books_outlined),
//                   activeIcon: const Icon(Icons.library_books),
//                   label: isEnglish ? 'Resources' : 'রিসোর্স',
//                 ),
//                 BottomNavigationBarItem(
//                   icon: const Icon(Icons.person_outline),
//                   activeIcon: const Icon(Icons.person),
//                   label: isEnglish ? 'Profile' : 'প্রোফাইল',
//                 ),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }
// }