// lib/src/screens/notifications/notifications_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../models/notification_model.dart';
import '../../providers/notification_provider.dart';
import '../referrals/referral_detail_screen.dart';
import '../../models/referral_model.dart';
import '../../config/app_theme.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  @override
  Widget build(BuildContext context) {
    final notifications = ref.watch(notificationProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        centerTitle: true,
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await ref.read(notificationProvider.notifier).fetchNotifications();
        },
        child: notifications.when(
          data: (notificationList) {
            if (notificationList.isEmpty) {
              return const Center(child: Text('No notifications available'));
            }
            return ListView.builder(
              padding: const EdgeInsets.all(10),
              itemCount: notificationList.length,
              itemBuilder: (context, index) {
                final n = notificationList[index];
                return _buildNotificationCard(context, n);
              },
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) =>
              Center(child: Text('Error loading notifications: $err')),
        ),
      ),
    );
  }

  Widget _buildNotificationCard(BuildContext context, NotificationModel n) {
    final formattedTime = _formatTimestamp(n.timestamp);
    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        leading: CircleAvatar(
          backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
          child: Icon(Icons.notifications, color: AppTheme.primaryColor),
        ),
        title: Text(
          n.title,
          style: TextStyle(
            fontWeight: n.isRead ? FontWeight.w600 : FontWeight.w800,
            fontSize: 16,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(n.message, style: const TextStyle(fontSize: 14)),
            const SizedBox(height: 4),
            Text(
              formattedTime,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
          ],
        ),
        trailing: n.isRead
            ? null
            : Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor,
                  shape: BoxShape.circle,
                ),
              ),
        onTap: () {
          if (!n.isRead) {
            ref.read(notificationProvider.notifier).markAsRead(n.id);
          }
          if (n.referralData != null) {
            // Open detailed referral info
            final referral = Referral.fromJson(n.referralData!);
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ReferralDetailScreen(referral: referral),
              ),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'No referral data available for this notification',
                ),
              ),
            );
          }
        },
      ),
    );
  }

  String _formatTimestamp(DateTime? timestamp) {
    if (timestamp == null) return '';
    return DateFormat('MMM dd, yyyy  hh:mm a').format(timestamp);
  }
}
