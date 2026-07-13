import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/utils.dart';
import '../providers/language_provider.dart';
import '../providers/notification_provider.dart';

/// Opened from the bell in the home app bar. The badge that sits on that bell is
/// this screen's unread count.
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<LanguageProvider, NotificationProvider>(
      builder: (context, languageProvider, notifications, child) {
        final isEnglish = languageProvider.currentLanguage == 'en';
        final items = notifications.notifications;

        return Scaffold(
          backgroundColor: const Color(0xFFF8FAFC),
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            iconTheme: const IconThemeData(color: Color(0xFF1F2937)),
            title: Text(
              isEnglish ? 'Notifications' : 'বিজ্ঞপ্তি',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Color(0xFF1F2937),
              ),
            ),
            actions: [
              if (notifications.unreadCount > 0)
                TextButton(
                  onPressed: notifications.markAllRead,
                  child: Text(
                    isEnglish ? 'Mark all read' : 'সব পড়া হয়েছে',
                    style: const TextStyle(color: Color(0xFF667EEA)),
                  ),
                ),
            ],
          ),
          body: RefreshIndicator(
            onRefresh: notifications.refresh,
            child: items.isEmpty
                ? ListView(
                    children: [
                      const SizedBox(height: 120),
                      Icon(Icons.notifications_none,
                          size: 64, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      Center(
                        child: Text(
                          isEnglish ? 'No notifications' : 'কোন বিজ্ঞপ্তি নেই',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ),
                    ],
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final item = items[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: item.isRead
                              ? Colors.white
                              : const Color(0xFF667EEA).withOpacity(0.06),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: item.isRead
                                ? Colors.grey.withOpacity(0.15)
                                : const Color(0xFF667EEA).withOpacity(0.3),
                          ),
                        ),
                        child: ListTile(
                          onTap: () => notifications.markRead(item),
                          leading: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: item.color.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(item.icon, color: item.color, size: 20),
                          ),
                          title: Text(
                            item.title,
                            style: TextStyle(
                              fontWeight: item.isRead
                                  ? FontWeight.w500
                                  : FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                          subtitle: Text(item.body),
                          trailing: Text(
                            AppUtils.getTimeAgo(item.createdAt),
                            style: TextStyle(
                                fontSize: 11, color: Colors.grey[500]),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        );
      },
    );
  }
}
