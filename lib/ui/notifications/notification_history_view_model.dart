
import 'package:flutter/material.dart';

import '../../data/models/notification_history.dart';
import '../../data/repositories/notification_repository.dart';

class NotificationHistoryViewModel extends ChangeNotifier {
  NotificationHistoryViewModel(this._repository) {
    loadNotifications();
  }

  final NotificationRepository _repository;

  List<NotificationHistory> _notifications = [];
  bool _isLoading = false;
  String? _error;

  List<NotificationHistory> get notifications => _notifications;
  bool get isLoading => _isLoading;
  String? get error => _error;

  int get unreadCount =>
      _notifications.where((notification) => !notification.isRead).length;

  Future<void> loadNotifications() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _notifications = await _repository.getNotifications();
    } catch (e) {
      _error = 'Failed to load notifications.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> markAsRead(int id) async {
    await _repository.markAsRead(id);
    await loadNotifications();
  }

  Future<void> deleteNotification(int id) async {
    await _repository.deleteNotification(id);
    await loadNotifications();
  }

  Future<void> clearHistory() async {
    await _repository.clearHistory();
    await loadNotifications();
  }
}
