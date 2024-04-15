import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:permission_handler/permission_handler.dart';

import '../config/app_config.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();
  static final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;

  static Future<void> initialize() async {
    // Request notification permissions
    await _requestPermissions();

    // Initialize local notifications
    await _initializeLocalNotifications();

    // Initialize Firebase messaging
    await _initializeFirebaseMessaging();
  }

  static Future<void> _requestPermissions() async {
    // Request local notification permission
    final localPermission = await Permission.notification.request();
    if (localPermission.isDenied) {
      throw Exception('Notification permission denied');
    }

    // Request Firebase messaging permission
    final messagingPermission = await _firebaseMessaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    if (messagingPermission.authorizationStatus != AuthorizationStatus.authorized) {
      throw Exception('Firebase messaging permission denied');
    }
  }

  static Future<void> _initializeLocalNotifications() async {
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      settings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // Create notification channel for Android
    await _createNotificationChannel();
  }

  static Future<void> _initializeFirebaseMessaging() async {
    // Handle background messages
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // Handle foreground messages
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // Handle notification taps when app is in background
    FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationTap);

    // Get initial message if app was opened from notification
    final initialMessage = await _firebaseMessaging.getInitialMessage();
    if (initialMessage != null) {
      _handleNotificationTap(initialMessage);
    }

    // Get FCM token
    final token = await _firebaseMessaging.getToken();
    if (token != null) {
      // Send token to server
      await _sendTokenToServer(token);
    }

    // Listen for token refresh
    _firebaseMessaging.onTokenRefresh.listen(_sendTokenToServer);
  }

  static Future<void> _createNotificationChannel() async {
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      AppConfig.notificationChannelId,
      AppConfig.notificationChannelName,
      description: AppConfig.notificationChannelDescription,
      importance: Importance.high,
      playSound: true,
      enableVibration: true,
    );

    await _localNotifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
  }

  static void _onNotificationTapped(NotificationResponse response) {
    // Handle local notification tap
    final payload = response.payload;
    if (payload != null) {
      _handleNotificationPayload(payload);
    }
  }

  static Future<void> _handleForegroundMessage(RemoteMessage message) async {
    // Show local notification when app is in foreground
    await showLocalNotification(
      title: message.notification?.title ?? 'Finance AI',
      body: message.notification?.body ?? '',
      payload: message.data.toString(),
    );
  }

  static void _handleNotificationTap(RemoteMessage message) {
    // Handle notification tap
    _handleNotificationPayload(message.data.toString());
  }

  static void _handleNotificationPayload(String payload) {
    // Parse payload and navigate to appropriate screen
    // This would be implemented based on your navigation system
  }

  static Future<void> _sendTokenToServer(String token) async {
    // Send FCM token to your server
    // This would be implemented based on your API structure
  }

  // Public methods for showing notifications
  static Future<void> showLocalNotification({
    required String title,
    required String body,
    String? payload,
    int id = 0,
  }) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      AppConfig.notificationChannelId,
      AppConfig.notificationChannelName,
      channelDescription: AppConfig.notificationChannelDescription,
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
      enableVibration: true,
      playSound: true,
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      id,
      title,
      body,
      details,
      payload: payload,
    );
  }

  static Future<void> showScheduledNotification({
    required String title,
    required String body,
    required DateTime scheduledDate,
    String? payload,
    int id = 0,
  }) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      AppConfig.notificationChannelId,
      AppConfig.notificationChannelName,
      channelDescription: AppConfig.notificationChannelDescription,
      importance: Importance.high,
      priority: Priority.high,
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.zonedSchedule(
      id,
      title,
      body,
      scheduledDate,
      details,
      payload: payload,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  static Future<void> cancelNotification(int id) async {
    await _localNotifications.cancel(id);
  }

  static Future<void> cancelAllNotifications() async {
    await _localNotifications.cancelAll();
  }

  // Financial notification helpers
  static Future<void> showBudgetAlert({
    required String category,
    required double spent,
    required double budget,
  }) async {
    final percentage = (spent / budget * 100).round();
    await showLocalNotification(
      title: 'Budget Alert',
      body: 'You\'ve spent $percentage% of your $category budget (\$${spent.toStringAsFixed(2)}/\$${budget.toStringAsFixed(2)})',
      payload: 'budget_alert:$category',
    );
  }

  static Future<void> showSavingsGoalUpdate({
    required String goalName,
    required double current,
    required double target,
  }) async {
    final percentage = (current / target * 100).round();
    await showLocalNotification(
      title: 'Goal Progress',
      body: 'You\'re $percentage% towards your $goalName goal (\$${current.toStringAsFixed(2)}/\$${target.toStringAsFixed(2)})',
      payload: 'goal_progress:$goalName',
    );
  }

  static Future<void> showUnusualSpendingAlert({
    required String merchant,
    required double amount,
  }) async {
    await showLocalNotification(
      title: 'Unusual Spending Detected',
      body: 'A \$${amount.toStringAsFixed(2)} transaction at $merchant seems unusual for your spending pattern',
      payload: 'unusual_spending:$merchant',
    );
  }

  static Future<void> showBillReminder({
    required String billName,
    required DateTime dueDate,
  }) async {
    await showScheduledNotification(
      title: 'Bill Reminder',
      body: '$billName is due in 3 days',
      scheduledDate: dueDate.subtract(const Duration(days: 3)),
      payload: 'bill_reminder:$billName',
    );
  }

  static Future<void> showWeeklySummary({
    required double totalSpent,
    required double budget,
    required String topCategory,
  }) async {
    await showLocalNotification(
      title: 'Weekly Summary',
      body: 'You spent \$${totalSpent.toStringAsFixed(2)} this week. Top category: $topCategory',
      payload: 'weekly_summary',
    );
  }
}

// Background message handler
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Handle background message
  print('Handling background message: ${message.messageId}');
}
