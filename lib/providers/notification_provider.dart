import 'package:flutter/material.dart';
import 'package:vetcompagnon/core/utils/result.dart';
import 'package:vetcompagnon/data/models/notification_model.dart';
import 'package:vetcompagnon/data/repositories/notification_repository.dart';

class NotificationProvider extends ChangeNotifier {
  final NotificationRepository _repo;
  NotificationProvider(this._repo);

  List<AppNotification> _notifications = [];
  int _unreadCount = 0;
  bool _isLoading = false;
  String? _error;

  List<AppNotification> get notifications => _notifications;
  int get unreadCount => _unreadCount;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadNotifications() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    final result = await _repo.getNotifications();
    switch (result) {
      case Success(:final data):
        _notifications = data.notifications;
        _unreadCount = data.unreadCount;
      case Failure(:final message):
        _error = message;
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> markAsRead(String id) async {
    final result = await _repo.markAsRead(id);
    if (result is Success) {
      final idx = _notifications.indexWhere((n) => n.id == id);
      if (idx >= 0) {
        _notifications[idx] = _notifications[idx].copyWith(isRead: true);
      }
      if (_unreadCount > 0) _unreadCount--;
      notifyListeners();
      await loadNotifications();
    } else if (result is Failure) {
      _error = (result as Failure).message;
      notifyListeners();
    }
  }

  Future<void> markAllAsRead() async {
    final result = await _repo.markAllAsRead();
    if (result is Success) {
      _unreadCount = 0;
      _notifications =
          _notifications.map((n) => n.copyWith(isRead: true)).toList();
      notifyListeners();
      await loadNotifications();
    } else if (result is Failure) {
      _error = (result as Failure).message;
      notifyListeners();
    }
  }
}
