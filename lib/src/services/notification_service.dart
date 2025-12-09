// lib/src/services/notification_service.dart

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/notification_model.dart';

class NotificationService {
  static const String _key = 'notifications';

  /// ✅ Fetch all stored notifications
  static Future<List<NotificationModel>> getNotifications() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getStringList(_key) ?? [];

    final notifications = <NotificationModel>[];
    for (final entry in data) {
      try {
        final jsonMap = jsonDecode(entry) as Map<String, dynamic>;
        notifications.add(NotificationModel.fromJson(jsonMap));
      } catch (e) {
        debugPrint('⚠️ Failed to decode notification entry: $e');
      }
    }

    notifications.sort((a, b) {
      final aTime = a.timestamp ?? DateTime.fromMillisecondsSinceEpoch(0);
      final bTime = b.timestamp ?? DateTime.fromMillisecondsSinceEpoch(0);
      return bTime.compareTo(aTime); // newest first
    });

    return notifications;
  }

  /// ✅ Add a new notification
  static Future<NotificationModel> addNotification(
    String title,
    String message, {
    Map<String, dynamic>? referralData,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    final notif = NotificationModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      message: message,
      timestamp: DateTime.now(),
      isRead: false,
      referralData: referralData,
    );

    final existing = prefs.getStringList(_key) ?? <String>[];
    existing.add(jsonEncode(notif.toJson()));
    await prefs.setStringList(_key, existing);

    return notif;
  }

  /// ✅ Mark a notification as read
  static Future<bool> markAsRead(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getStringList(_key) ?? [];

    bool updatedAny = false;
    final updated = data.map((n) {
      try {
        final jsonMap = jsonDecode(n) as Map<String, dynamic>;
        if (jsonMap['id']?.toString() == id) {
          jsonMap['isRead'] = true;
          updatedAny = true;
        }
        return jsonEncode(jsonMap);
      } catch (e) {
        debugPrint('⚠️ Failed to mark notification as read: $e');
        return n;
      }
    }).toList();

    if (updatedAny) {
      await prefs.setStringList(_key, updated);
    }

    return updatedAny;
  }

  /// ✅ Clear all notifications (optional use)
  static Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
