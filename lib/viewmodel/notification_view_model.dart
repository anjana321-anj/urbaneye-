import 'package:flutter/material.dart';
import 'package:urban_eye/model/notification_model.dart';
import 'package:urban_eye/repository/notification_repo.dart';

/// US-63 In-app notification centre
class NotificationViewModel extends ChangeNotifier {
  final NotificationRepo _notificationRepo;

  NotificationViewModel({required NotificationRepo notificationRepo})
      : _notificationRepo = notificationRepo;

  bool _loading = false;

  bool get loading => _loading;

  setLoading(bool value) {
    _loading = value;
    notifyListeners();
  }

  String? _error = "";

  String? get error => _error;

  setErrorMessage(String? value) {
    _error = value;
    notifyListeners();
  }

  List<NotificationModel> _notifications = [];

  List<NotificationModel> get notifications => _notifications;

  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  Future<void> getMyNotifications(String userId) async {
    setLoading(true);
    setErrorMessage(null);
    try {
      _notifications = await _notificationRepo.getMyNotifications(userId);
    } on Exception catch (e) {
      setErrorMessage(e.toString().replaceFirst("Exception: ", ""));
    } finally {
      setLoading(false);
    }
  }

  Future<void> markAsRead(NotificationModel n) async {
    if (n.isRead) return;
    n.isRead = true;
    notifyListeners();
    try {
      await _notificationRepo.markAsRead(n.id);
    } catch (_) {}
  }

  Future<void> markAllAsRead(String userId) async {
    for (final n in _notifications) {
      n.isRead = true;
    }
    notifyListeners();
    try {
      await _notificationRepo.markAllAsRead(userId);
    } catch (_) {}
  }
}
