import 'package:flutter/material.dart';

class NotificationListScreen extends StatelessWidget {
  final List<Map<String, String>> notifications = [
    {'title': 'Referral received', 'body': 'From Central Hospital'},
    {
      'title': 'Referral accepted',
      'body': 'Green Valley Clinic accepted referral #R123',
    },
    {'title': 'System update', 'body': 'Facility data successfully synced.'},
  ];

  NotificationListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: ListView.builder(
        itemCount: notifications.length,
        itemBuilder: (context, index) {
          final notif = notifications[index];
          return ListTile(
            leading: const Icon(Icons.notifications),
            title: Text(notif['title'] ?? ''),
            subtitle: Text(notif['body'] ?? ''),
          );
        },
      ),
    );
  }
}
