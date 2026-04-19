import 'dart:developer';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../constants/firebase_constants.dart';
import '../../main.dart' show kDemoMode;

/// Background message handler
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  log('Handling background message: ${message.messageId}');
}

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();
  
  bool _isInitialized = false;

  Future<void> init() async {
    if (_isInitialized || kDemoMode) return;

    // Timezone setup for scheduling
    tz.initializeTimeZones();

    // 1. Setup Background Handler
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // 2. Request Permissions
    final settings = await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    if (settings.authorizationStatus != AuthorizationStatus.authorized) {
      log('User declined or has not accepted notification permissions');
      return;
    }

    // 3. Initialize Local Notifications (for foreground parsing)
    const androidInit = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(),
    );

    await _localNotifications.initialize(androidInit);

    // Create Notification Channel for Android
    const androidChannel = AndroidNotificationChannel(
      FirebaseConstants.parkingChannelId,
      FirebaseConstants.parkingChannelName,
      description: 'Important notifications about parking bookings',
      importance: Importance.high,
    );

    await _localNotifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(androidChannel);

    // 4. Listeners
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      _showForegroundNotification(message, androidChannel);
    });

    _isInitialized = true;
  }

  void _showForegroundNotification(RemoteMessage message, AndroidNotificationChannel channel) {
    final notification = message.notification;
    final android = message.notification?.android;

    if (notification != null && android != null) {
      _localNotifications.show(
        notification.hashCode,
        notification.title,
        notification.body,
        NotificationDetails(
          android: AndroidNotificationDetails(
            channel.id,
            channel.name,
            channelDescription: channel.description,
            icon: '@mipmap/ic_launcher',
          ),
          iOS: const DarwinNotificationDetails(),
        ),
      );
    }
  }

  /// Refreshes and saves the FCM token to the user document
  Future<void> saveTokenToDatabase(String userId) async {
    if (kDemoMode) return;
    try {
      final token = await _fcm.getToken();
      if (token != null) {
        await FirebaseFirestore.instance
            .collection(FirebaseConstants.usersCollection)
            .doc(userId)
            .set({'fcmToken': token}, SetOptions(merge: true));
            
        _fcm.onTokenRefresh.listen((newToken) {
          FirebaseFirestore.instance
              .collection(FirebaseConstants.usersCollection)
              .doc(userId)
              .set({'fcmToken': newToken}, SetOptions(merge: true));
        });
      }
    } catch (e) {
      log('Failed to save FCM token: $e', name: 'NotificationService');
    }
  }

  /// Schedules a local notification 15 minutes before the booking starts
  Future<void> scheduleBookingReminder({
    required String bookingId,
    required DateTime startTime,
    required String spotName,
  }) async {
    if (kDemoMode) return;
    
    final reminderTime = startTime.subtract(const Duration(minutes: 15));
    
    // Only schedule if it's in the future
    if (reminderTime.isBefore(DateTime.now())) return;

    try {
      await _localNotifications.zonedSchedule(
        bookingId.hashCode, // Unique ID per booking
        'Upcoming Parking Booking',
        'Your spot at $spotName opens in 15 minutes!',
        tz.TZDateTime.from(reminderTime, tz.local),
        const NotificationDetails(
          android: AndroidNotificationDetails(
            FirebaseConstants.parkingChannelId,
            FirebaseConstants.parkingChannelName,
            importance: Importance.high,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      );
      log('Scheduled reminder for booking $bookingId at $reminderTime');
    } catch(e) {
      log('Failed to schedule reminder: $e', name: 'NotificationService');
    }
  }
}
