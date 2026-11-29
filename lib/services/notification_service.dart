import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../models/product.dart';
import 'storage_service.dart';

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  final StorageService _storage = StorageService();
  bool _enabled = false;

  bool get isEnabled => _enabled;

  static const String _channelId = 'expiry_alerts';
  static const String _channelName = 'Expiration alerts';

  static const NotificationDetails _details = NotificationDetails(
    android: AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: 'Reminders before your products expire',
      importance: Importance.high,
      priority: Priority.high,
    ),
  );

  Future<void> init() async {
    tz_data.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Africa/Tunis'));

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const settings = InitializationSettings(android: androidSettings);

    await _plugin.initialize(settings: settings);

    final saved = await _storage.loadNotificationsEnabled();
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    final allowed = await android?.areNotificationsEnabled() ?? false;
    _enabled = saved && allowed;
  }

  Future<bool> requestPermission() async {
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    final granted = await android?.requestNotificationsPermission();
    return granted ?? false;
  }

  Future<void> showNow({required String title, required String body}) async {
    await _plugin.show(
      id: 0,
      title: title,
      body: body,
      notificationDetails: _details,
    );
  }

  int _notificationId(String productId) {
    return productId.codeUnits.fold(
      1,
      (hash, unit) => (hash * 31 + unit) & 0x7fffffff,
    );
  }

  Future<void> scheduleExpiryReminder(Product product) async {
    final id = _notificationId(product.id);

    await _plugin.cancel(id: id);
    if (!_enabled) return;

    final expiry = product.expirationDate;
    final dayBefore = DateTime(
      expiry.year,
      expiry.month,
      expiry.day,
    ).subtract(const Duration(days: 1));

    final reminder = tz.TZDateTime(
      tz.local,
      dayBefore.year,
      dayBefore.month,
      dayBefore.day,
      9,
    );

    // The plugin refuses dates in the past
    if (!reminder.isAfter(tz.TZDateTime.now(tz.local))) {
      await _logPending('skipped (date passed) for ${product.name}');
      return;
    }

    await _plugin.zonedSchedule(
      id: id,
      title: 'Product expiring tomorrow',
      body: '${product.name} expires tomorrow.',
      scheduledDate: reminder,
      notificationDetails: _details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
    await _logPending('scheduled ${product.name} for $reminder');
  }

  Future<void> cancelReminder(String productId) async {
    await _plugin.cancel(id: _notificationId(productId));
    await _logPending('cancelled product $productId');
  }

  Future<void> syncReminders(List<Product> products) async {
    await _plugin.cancelAllPendingNotifications();
    if (!_enabled) return;

    for (final product in products) {
      await scheduleExpiryReminder(product);
    }
  }

  Future<bool> setAlertsEnabled(bool value, List<Product> products) async {
    if (value) {
      final granted = await requestPermission();
      if (!granted) {
        _enabled = false;
        await _storage.saveNotificationsEnabled(false);
        return false;
      }
      _enabled = true;
      await _storage.saveNotificationsEnabled(true);
      await syncReminders(products);
      return true;
    }

    _enabled = false;
    await _storage.saveNotificationsEnabled(false);
    await _plugin.cancelAllPendingNotifications();
    return true;
  }

  Future<void> cancelAllReminders() async {
    await _plugin.cancelAllPendingNotifications();
    await _logPending('cancelled all');
  }

  Future<void> scheduleTestReminder() async {
    await _plugin.zonedSchedule(
      id: 999999,
      title: 'Test reminder',
      body: 'Scheduled notifications are working.',
      scheduledDate: tz.TZDateTime.now(tz.local)
          .add(const Duration(seconds: 30)),
      notificationDetails: _details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  Future<void> _logPending(String message) async {
    final pending = await _plugin.pendingNotificationRequests();
    debugPrint('Reminders: $message | pending = ${pending.length}');
  }
}
