import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../data/models/notification.dart' as app_notification;
import 'storage_service.dart';
import 'dart:convert';
import 'dart:io';

class NotificationService with ChangeNotifier {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _localNotifications =
  FlutterLocalNotificationsPlugin();
  final StorageService _storageService = StorageService();

  bool _isInitialized = false;
  bool _permissionGranted = false;
  StreamController<app_notification.AppNotification> _notificationStream =
  StreamController<app_notification.AppNotification>.broadcast();

  Stream<app_notification.AppNotification> get notificationStream =>
      _notificationStream.stream;

  bool get isInitialized => _isInitialized;
  bool get permissionGranted => _permissionGranted;

  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      // Initialize local notifications with basic settings
      const AndroidInitializationSettings androidSettings =
      AndroidInitializationSettings('@mipmap/ic_launcher');

      // Initialize settings without platform-specific types
      final InitializationSettings initializationSettings = InitializationSettings(
        android: androidSettings,
        // iOS and macOS will use default settings
      );

      await _localNotifications.initialize(
        initializationSettings,
        onDidReceiveNotificationResponse: _onNotificationTapped,
      );

      // Request basic permissions
      _permissionGranted = true; // For simplicity, assume granted

      // Load stored notifications
      await _loadStoredNotifications();

      _isInitialized = true;
      notifyListeners();

      print('✅ Notification service initialized');
    } catch (e) {
      print('❌ Error initializing notification service: $e');
    }
  }

  void _onNotificationTapped(NotificationResponse response) {
    if (response.payload != null) {
      try {
        final data = json.decode(response.payload!);
        _handleNotificationTap(Map<String, dynamic>.from(data));
      } catch (e) {
        print('Error parsing notification payload: $e');
      }
    }
  }

  void _handleNotificationTap(Map<String, dynamic> data) {
    final type = data['type'] ?? 'SYSTEM';
    final notificationId = data['notificationId'];

    // Mark as read
    if (notificationId != null) {
      markAsRead(notificationId.toString());
    }

    print('Notification tapped: $type');
    print('Data: $data');
  }

  // Simple local notification method
  Future<void> showLocalNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
    try {
      const AndroidNotificationDetails androidDetails =
      AndroidNotificationDetails(
        'default_channel',
        'Notifications',
        channelDescription: 'Default notification channel',
        importance: Importance.high,
        priority: Priority.high,
        playSound: true,
      );

      const NotificationDetails platformDetails = NotificationDetails(
        android: androidDetails,
      );

      await _localNotifications.show(
        DateTime.now().millisecondsSinceEpoch,
        title,
        body,
        platformDetails,
        payload: payload,
      );
    } catch (e) {
      print('Error showing local notification: $e');
    }
  }

  // ... [Keep storage methods from previous version] ...

  Future<void> _loadStoredNotifications() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final notificationsJson = prefs.getStringList('notifications') ?? [];

      for (final jsonString in notificationsJson) {
        try {
          final notification = app_notification.AppNotification.fromJson(
            json.decode(jsonString),
          );
          _notificationStream.add(notification);
        } catch (e) {
          print('Error parsing stored notification: $e');
        }
      }
    } catch (e) {
      print('Error loading stored notifications: $e');
    }
  }

  Future<void> _saveNotification(app_notification.AppNotification notification) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final notificationsJson = prefs.getStringList('notifications') ?? [];

      notificationsJson.add(json.encode(notification));

      if (notificationsJson.length > 100) {
        notificationsJson.removeAt(0);
      }

      await prefs.setStringList('notifications', notificationsJson);
      notifyListeners();
    } catch (e) {
      print('Error saving notification: $e');
    }
  }

  Future<List<app_notification.AppNotification>> getNotifications({
    bool unreadOnly = false,
    int limit = 20,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final notificationsJson = prefs.getStringList('notifications') ?? [];

      final notifications = <app_notification.AppNotification>[];

      for (final jsonString in notificationsJson.reversed) {
        try {
          final notification = app_notification.AppNotification.fromJson(
            json.decode(jsonString),
          );

          if (!unreadOnly || !notification.isRead) {
            notifications.add(notification);
          }

          if (notifications.length >= limit) break;
        } catch (e) {
          print('Error parsing notification: $e');
        }
      }

      return notifications;
    } catch (e) {
      print('Error getting notifications: $e');
      return [];
    }
  }

  Future<void> markAsRead(String notificationId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final notificationsJson = prefs.getStringList('notifications') ?? [];

      final updatedNotifications = <String>[];

      for (final jsonString in notificationsJson) {
        try {
          final notificationMap = json.decode(jsonString);

          if (notificationMap['id'] == notificationId) {
            notificationMap['isRead'] = true;
            notificationMap['readAt'] = DateTime.now().toIso8601String();
          }

          updatedNotifications.add(json.encode(notificationMap));
        } catch (e) {
          print('Error updating notification: $e');
          updatedNotifications.add(jsonString);
        }
      }

      await prefs.setStringList('notifications', updatedNotifications);
      notifyListeners();
    } catch (e) {
      print('Error marking notification as read: $e');
    }
  }

  // ... [Add other utility methods as needed] ...

  @override
  void dispose() {
    _notificationStream.close();
    super.dispose();
  }

  void updateBadgeCount(int i) {

  }
}