import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/errors/app_exceptions.dart';
import '../../core/errors/failure.dart';
import '../models/notification_model.dart';

abstract class NotificationService {
  Future<void> initialize();
  Future<Result<void>> requestPermissions();
  Future<Result<String?>> getFcmToken();
  Future<Result<void>> subscribeToTopic(final String topic);
  Future<Result<void>> unsubscribeFromTopic(final String topic);
  Future<Result<List<NotificationModel>>> getNotifications({
    final String? userId,
    final bool? unreadOnly,
    final int? limit,
  });
  Future<Result<void>> markAsRead(final String notificationId);
  Future<Result<void>> markAllAsRead(final String userId);
  Future<Result<void>> sendLocalNotification({
    required final String title,
    required final String body,
    final Map<String, dynamic>? payload,
  });
  Stream<RemoteMessage> get onMessage;
  Stream<RemoteMessage> get onMessageOpenedApp;
}

class NotificationServiceImpl implements NotificationService {
  final SupabaseClient _client;
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();
  
  NotificationServiceImpl(this._client);
  
  @override
  Future<void> initialize() async {
    // Initialize FCM
    await _messaging.setAutoInitEnabled(true);
    
    // Initialize local notifications
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings();
    const initSettings = InitializationSettings(android: androidSettings, iOS: iosSettings);
    
    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );
    
    // Request permissions
    await requestPermissions();
    
    // Listen for foreground messages
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
    
    // Listen for background messages opened
    FirebaseMessaging.onMessageOpenedApp.listen(_handleBackgroundMessage);
  }
  
  @override
  Future<Result<void>> requestPermissions() async {
    return runCatching(() async {
      await _messaging.requestPermission();
      
      // Android 13+ notification permission
      await _localNotifications
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
    });
  }
  
  @override
  Future<Result<String?>> getFcmToken() async {
    return runCatching(() async {
      return _messaging.getToken();
    });
  }
  
  @override
  Future<Result<void>> subscribeToTopic(final String topic) async {
    return runCatching(() async {
      await _messaging.subscribeToTopic(topic);
    });
  }
  
  @override
  Future<Result<void>> unsubscribeFromTopic(final String topic) async {
    return runCatching(() async {
      await _messaging.unsubscribeFromTopic(topic);
    });
  }
  
  @override
  Future<Result<List<NotificationModel>>> getNotifications({
    final String? userId,
    final bool? unreadOnly,
    final int? limit,
  }) async {
    return runCatching(() async {
      final targetUserId = userId ?? _client.auth.currentUser?.id;
      if (targetUserId == null) throw const SessionExpiredException();
      
      var filterQuery = _client
          .from('notifications')
          .select()
          .eq('user_id', targetUserId);
      
      if (unreadOnly == true) {
        filterQuery = filterQuery.isFilter('read_at', null);
      }
      
      final orderedQuery = filterQuery.order('created_at', ascending: false);
      final response = limit != null
          ? await orderedQuery.limit(limit)
          : await orderedQuery;
      return response.map(_mapNotificationJson).toList();
    });
  }

  NotificationModel _mapNotificationJson(final Map<String, dynamic> row) {
    return NotificationModel(
      id: row['id'] as String,
      userId: row['user_id'] as String,
      businessId: row['business_id'] as String?,
      title: row['title'] as String,
      message: row['message'] as String,
      notificationType: row['notification_type'] as String,
      readAt: row['read_at'] != null ? DateTime.parse(row['read_at'] as String) : null,
      createdAt: row['created_at'] != null ? DateTime.parse(row['created_at'] as String) : DateTime.now(),
      metadata: row['metadata'] as Map<String, dynamic>?,
    );
  }
  
  @override
  Future<Result<void>> markAsRead(final String notificationId) async {
    return runCatching(() async {
      await _client
          .from('notifications')
          .update({'read_at': DateTime.now().toIso8601String()})
          .eq('id', notificationId);
    });
  }
  
  @override
  Future<Result<void>> markAllAsRead(final String userId) async {
    return runCatching(() async {
      await _client
          .from('notifications')
          .update({'read_at': DateTime.now().toIso8601String()})
          .eq('user_id', userId)
          .isFilter('read_at', null);
    });
  }
  
  @override
  Future<Result<void>> sendLocalNotification({
    required final String title,
    required final String body,
    final Map<String, dynamic>? payload,
  }) async {
    return runCatching(() async {
      const androidDetails = AndroidNotificationDetails(
        'vyapariq_default',
        'VyaparIQ Notifications',
        channelDescription: 'General notifications from VyaparIQ',
        importance: Importance.high,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
      );
      
      const iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );
      
      const details = NotificationDetails(android: androidDetails, iOS: iosDetails);
      
      await _localNotifications.show(
        DateTime.now().millisecondsSinceEpoch ~/ 1000,
        title,
        body,
        details,
        payload: payload?.toString(),
      );
    });
  }
  
  @override
  Stream<RemoteMessage> get onMessage => FirebaseMessaging.onMessage;
  
  @override
  Stream<RemoteMessage> get onMessageOpenedApp => FirebaseMessaging.onMessageOpenedApp;
  
  void _onNotificationTapped(final NotificationResponse response) {
    // Handle notification tap
    if (response.payload != null) {
      // Navigate based on payload
    }
  }
  
  void _handleForegroundMessage(final RemoteMessage message) {
    // Show local notification when app is in foreground
    sendLocalNotification(
      title: message.notification?.title ?? 'VyaparIQ',
      body: message.notification?.body ?? 'New notification',
      payload: message.data,
    );
  }
  
  void _handleBackgroundMessage(final RemoteMessage message) {
    // Handle background message tap
    if (message.data.isNotEmpty) {
      // Navigate based on data
    }
  }
  
  // Static method for background handler (must be top-level or static)
  static Future<void> firebaseMessagingBackgroundHandler(final RemoteMessage message) async {
    // Handle background messages
    debugPrint('Handling background message: ${message.messageId}');
  }
}