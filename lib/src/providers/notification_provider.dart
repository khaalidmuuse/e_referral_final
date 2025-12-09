// lib/src/providers/notification_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/notification_model.dart';
import '../services/notification_service.dart';

final notificationProvider =
    StateNotifierProvider<
      NotificationNotifier,
      AsyncValue<List<NotificationModel>>
    >((ref) => NotificationNotifier());

class NotificationNotifier
    extends StateNotifier<AsyncValue<List<NotificationModel>>> {
  NotificationNotifier() : super(const AsyncValue.loading()) {
    _init();
  }

  Future<void> _init() async {
    await fetchNotifications(forceRefresh: true);
  }

  Future<void> fetchNotifications({bool forceRefresh = false}) async {
    if (forceRefresh) {
      state = const AsyncValue.loading();
    }
    try {
      final notifications = await NotificationService.getNotifications();
      state = AsyncValue.data(notifications);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addNotification({
    required String title,
    required String message,
    Map<String, dynamic>? referralData,
  }) async {
    try {
      final created = await NotificationService.addNotification(
        title,
        message,
        referralData: referralData,
      );

      final current = state.valueOrNull ?? <NotificationModel>[];
      final updated = [created, ...current];
      state = AsyncValue.data(updated);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> markAsRead(String id) async {
    try {
      final didUpdate = await NotificationService.markAsRead(id);
      if (!didUpdate) return;

      state = state.whenData(
        (notifications) => notifications
            .map((n) => n.id == id ? n.copyWith(isRead: true) : n)
            .toList(),
      );
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> clearAll() async {
    try {
      await NotificationService.clearAll();
      state = const AsyncValue.data(<NotificationModel>[]);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}
