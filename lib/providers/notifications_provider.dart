import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/application.dart';
import '../services/firestore_service.dart';

/// In-app substitute for push notifications: FCM would need a Cloud
/// Function (Blaze plan) to fire on status changes server-side, which
/// this project deliberately stays off of. Instead this watches the
/// same applications stream the Applications tab already uses, and
/// surfaces status changes live while the app is open, plus an unread
/// count backed by a locally persisted "last seen" timestamp.
class NotificationsProvider extends ChangeNotifier {
  final FirestoreService _service = FirestoreService();
  final _statusChangeController = StreamController<JobApplication>.broadcast();

  Stream<JobApplication> get statusChanges => _statusChangeController.stream;

  List<JobApplication> _apps = [];
  final Map<String, ApplicationStatus> _lastKnownStatus = {};
  DateTime? _lastSeenAt;
  String? _uid;
  bool isLoading = true;
  String? errorMessage;
  StreamSubscription<List<JobApplication>>? _sub;

  List<JobApplication> get feed {
    final sorted = [..._apps];
    sorted.sort((a, b) => (b.updatedAt ?? DateTime(0)).compareTo(a.updatedAt ?? DateTime(0)));
    return sorted;
  }

  int get unreadCount {
    if (_lastSeenAt == null) return _apps.isEmpty ? 0 : _apps.length;
    return _apps.where((a) => a.updatedAt != null && a.updatedAt!.isAfter(_lastSeenAt!)).length;
  }

  Future<void> listenForStudent(String uid) async {
    if (_uid == uid) return;
    _uid = uid;
    _lastKnownStatus.clear();

    final prefs = await SharedPreferences.getInstance();
    final ms = prefs.getInt('lastSeenNotifications_$uid');
    _lastSeenAt = ms != null ? DateTime.fromMillisecondsSinceEpoch(ms) : null;

    _sub?.cancel();
    errorMessage = null;
    _sub = _service.watchApplicationsForStudent(uid).listen(
      (items) {
        for (final a in items) {
          final previous = _lastKnownStatus[a.id];
          if (previous != null && previous != a.status) {
            _statusChangeController.add(a);
          }
          _lastKnownStatus[a.id] = a.status;
        }
        _apps = items;
        isLoading = false;
        notifyListeners();
      },
      onError: (Object e) {
        isLoading = false;
        errorMessage = e.toString();
        notifyListeners();
      },
    );
  }

  Future<void> markAllSeen() async {
    _lastSeenAt = DateTime.now();
    notifyListeners();
    final uid = _uid;
    if (uid == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('lastSeenNotifications_$uid', _lastSeenAt!.millisecondsSinceEpoch);
  }

  @override
  void dispose() {
    _sub?.cancel();
    _statusChangeController.close();
    super.dispose();
  }
}
