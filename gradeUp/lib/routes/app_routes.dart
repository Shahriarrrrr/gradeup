// import 'package:flutter/material.dart';
// import '../screens/home/home_page.dart';
// import '../screens/performance/performance_page.dart';
// import '../screens/ai_chat/ai_chat_page.dart';
// import '../screens/resources/resources_page.dart';
// import '../screens/profile/profile_page.dart';
//
// class AppRoutes {
//   static const String home = '/';
//   static const String performance = '/performance';
//   static const String aiChat = '/ai-chat';
//   static const String resources = '/resources';
//   static const String profile = '/profile';
//
//   static Route<dynamic> generateRoute(RouteSettings settings) {
//     switch (settings.name) {
//       case home:
//         return MaterialPageRoute(
//           builder: (_) => const HomePage(),
//           settings: settings,
//         );
//       case performance:
//         return MaterialPageRoute(
//           builder: (_) => const PerformancePage(),
//           settings: settings,
//         );
//       case aiChat:
//         return MaterialPageRoute(
//           builder: (_) => const AIChatPage(),
//           settings: settings,
//         );
//       case resources:
//         return MaterialPageRoute(
//           builder: (_) => const ResourcesPage(),
//           settings: settings,
//         );
//       case profile:
//         return MaterialPageRoute(
//           builder: (_) => const ProfilePage(),
//           settings: settings,
//         );
//       default:
//         return MaterialPageRoute(
//           builder: (_) => const Scaffold(
//             body: Center(
//               child: Text('Route not found'),
//             ),
//           ),
//         );
//     }
//   }
// }