import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Displays real-time order alerts when Supabase Realtime streams report
/// new orders (for Cashier/Kitchen) or status updates (for Customers).
class OrderNotificationService {
  OrderNotificationService._();

  static final OrderNotificationService instance = OrderNotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;
  int _nextId = 100;

  static const String _channelId = 'wecafe_orders_channel';
  static const String _channelName = 'WeCafe Order Updates';
  static const String _channelDescription =
      'Notifikasi status pesanan secara realtime';

  Future<void> init() async {
    if (_initialized || kIsWeb) return;
    try {
      const androidSettings =
          AndroidInitializationSettings('@mipmap/ic_launcher');
      const darwinSettings = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );
      const linuxSettings = LinuxInitializationSettings(
        defaultActionName: 'Buka WeCafe',
      );

      const settings = InitializationSettings(
        android: androidSettings,
        iOS: darwinSettings,
        macOS: darwinSettings,
        linux: linuxSettings,
      );

      await _plugin.initialize(settings);

      final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await androidPlugin?.requestNotificationsPermission();

      _initialized = true;
    } catch (_) {
      // Keep app running cleanly on unsupported desktop/test targets.
      _initialized = false;
    }
  }

  Future<void> showOrderAlert({
    required String title,
    required String body,
  }) async {
    if (!_initialized || kIsWeb) return;
    try {
      const androidDetails = AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDescription,
        importance: Importance.high,
        priority: Priority.high,
      );
      const darwinDetails = DarwinNotificationDetails();
      const details = NotificationDetails(
        android: androidDetails,
        iOS: darwinDetails,
        macOS: darwinDetails,
      );

      _nextId += 1;
      await _plugin.show(_nextId, title, body, details);
    } catch (_) {
      // Non-fatal in test or unsupported environments.
    }
  }
}
