import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:just_audio/just_audio.dart';
import 'package:vibration/vibration.dart';
import '../config/translations.dart';
import 'mercure_service.dart';
import 'web_notification_stub.dart'
    if (dart.library.html) 'web_notification_impl.dart';

@pragma('vm:entry-point')
void notificationTapBackground(NotificationResponse response) {
  debugPrint('[Notifications] Background tap: ${response.payload}');
}

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _initialized = false;
  bool _permissionsGranted = false;

  static const _androidChannel = AndroidNotificationChannel(
    'giveats_orders',
    'Commandes Giveats',
    description: 'Notifications pour les nouvelles commandes et annulations',
    importance: Importance.max,
    playSound: false,
    enableVibration: true,
    showBadge: true,
  );

  static const _androidUrgentChannel = AndroidNotificationChannel(
    'giveats_urgent',
    'Commandes Urgentes',
    description: 'Notifications urgentes avec son et vibration',
    importance: Importance.max,
    playSound: false,
    enableVibration: true,
    showBadge: true,
  );

  Future<void> init() async {
    if (_initialized) return;

    if (kIsWeb) {
      _initialized = true;
      _permissionsGranted = false;
      debugPrint('[Notifications] Web notification service initialized');
      return;
    }

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
      requestCriticalPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidInit,
      iOS: iosInit,
    );

    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTap,
      onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
    );

    final androidPlugin = _localNotifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.createNotificationChannel(_androidChannel);
    await androidPlugin?.createNotificationChannel(_androidUrgentChannel);

    _initialized = true;
    debugPrint('[Notifications] Service initialized with max importance channels');

    await requestAllPermissions();
  }

  void _onNotificationTap(NotificationResponse response) {
    debugPrint('[Notifications] Tapped: ${response.payload}');
  }

  Future<Map<String, bool>> requestAllPermissions() async {
    if (_permissionsGranted) {
      return {};
    }

    final permissions = <String, bool>{};

    if (kIsWeb) {
      final granted = await requestWebNotificationPermission();
      permissions['web_notifications'] = granted;
      _permissionsGranted = true;
      return permissions;
    }

    final androidPlugin = _localNotifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin != null) {
      final granted = await androidPlugin.requestNotificationsPermission() ?? false;
      permissions['android_notifications'] = granted;

      final exactAlarms = await androidPlugin.requestExactAlarmsPermission() ?? false;
      permissions['android_exact_alarms'] = exactAlarms;
      debugPrint('[Notifications] Android permissions: notifications=$granted, exactAlarms=$exactAlarms');
    }

    final iosPlugin = _localNotifications
        .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
    if (iosPlugin != null) {
      final granted = await iosPlugin.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
        critical: true,
      );
      permissions['ios_permissions'] = granted ?? false;
      debugPrint('[Notifications] iOS permissions granted: $granted');
    }

    try {
      final hasVibrator = await Vibration.hasVibrator();
      permissions['vibration_available'] = hasVibrator;
    } catch (e) {
      permissions['vibration_available'] = false;
    }

    _permissionsGranted = true;
    debugPrint('[Notifications] All permission requests completed');
    return permissions;
  }

  Future<void> requestPermission() async {
    if (kIsWeb) {
      await requestWebNotificationPermission();
      return;
    }
    final androidPlugin = _localNotifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.requestNotificationsPermission();
  }

  Future<void> showLocalNotification({
    required String title,
    required String body,
    NotificationType type = NotificationType.newOrder,
    String? payload,
    bool urgent = false,
  }) async {
    if (kIsWeb) {
      await showWebNotification(title: title, body: body);
      debugPrint('[Notifications-Web] Shown: $title - $body');
      return;
    }

    final channel = urgent ? _androidUrgentChannel : _androidChannel;

    final androidDetails = AndroidNotificationDetails(
      channel.id,
      channel.name,
      channelDescription: channel.description,
      importance: Importance.max,
      priority: Priority.max,
      icon: '@mipmap/ic_launcher',
      color: type == NotificationType.newOrder
          ? const Color(0xFF4CAF50)
          : const Color(0xFFE53935),
      fullScreenIntent: urgent,
      category: AndroidNotificationCategory.message,
      visibility: NotificationVisibility.public,
      autoCancel: true,
      showWhen: true,
      ticker: title,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      interruptionLevel: InterruptionLevel.timeSensitive,
    );

    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      details,
      payload: payload,
    );

    debugPrint('[Notifications] Shown: $title - $body (urgent=$urgent)');
  }

  Future<void> playSound(NotificationType type) async {
    try {
      final assetPath = type == NotificationType.newOrder
          ? 'assets/sounds/new_order.mp3'
          : 'assets/sounds/cancel_order.mp3';

      await _audioPlayer.setAsset(assetPath);
      await _audioPlayer.play();
    } catch (e) {
      debugPrint('[Notifications] Sound error: $e');
    }
  }

  Future<void> vibrate(NotificationType type) async {
    if (kIsWeb) return;
    try {
      final hasVibrator = await Vibration.hasVibrator();
      if (hasVibrator != true) return;

      if (type == NotificationType.newOrder) {
        await Vibration.vibrate(pattern: [0, 300, 150, 300, 150, 300], intensities: [0, 200, 0, 255, 0, 200]);
      } else {
        await Vibration.vibrate(duration: 800, amplitude: 255);
      }
    } catch (e) {
      debugPrint('[Notifications] Vibration error: $e');
    }
  }

  Future<void> handleMercureEvent(MercureEvent event) async {
    final isNewOrder = event.type == NotificationType.newOrder;

    final title = isNewOrder
        ? AppTranslations.get('notif_new_order_title')
        : AppTranslations.get('notif_cancelled_order_title');
    final body = isNewOrder
        ? AppTranslations.get('notif_order_body')
            .replaceAll('{num}', event.order.numeroCommande)
            .replaceAll('{client}', event.order.client)
            .replaceAll('{price}', event.order.prix.toStringAsFixed(2))
        : AppTranslations.get('notif_cancelled_body')
            .replaceAll('{num}', event.order.numeroCommande)
            .replaceAll('{client}', event.order.client);

    await showLocalNotification(
      title: title,
      body: body,
      type: event.type,
      payload: event.order.apiId,
      urgent: true,
    );

    await playSound(event.type);
    await vibrate(event.type);
  }

  Future<int> getPendingNotificationCount() async {
    if (kIsWeb) return 0;
    final pending = await _localNotifications.pendingNotificationRequests();
    return pending.length;
  }

  Future<void> cancelAll() async {
    if (kIsWeb) return;
    await _localNotifications.cancelAll();
  }

  Future<void> dispose() async {
    await _audioPlayer.dispose();
  }
}
