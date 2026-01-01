import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/expense_item.dart';
import '../utils/hive_constants.dart';

class NotificationService {
  final FlutterLocalNotificationsPlugin _notificationsPlugin = FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    // 1. Timezone Init
    tz.initializeTimeZones();
    try {
      final dynamic timeZoneResult = await FlutterTimezone.getLocalTimezone();
      final String timeZoneName = timeZoneResult.toString();
      tz.setLocalLocation(tz.getLocation(timeZoneName));
    } catch (e) {
      // Fallback to UTC if local fails
      tz.setLocalLocation(tz.getLocation('UTC'));
    }

    // 2. Android Init
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // 3. iOS Init
    const DarwinInitializationSettings initializationSettingsDarwin =
        DarwinInitializationSettings(
      requestSoundPermission: false, 
      requestBadgePermission: false,
      requestAlertPermission: false,
    );

    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsDarwin,
    );

    await _notificationsPlugin.initialize(initializationSettings);
  }
  
  // ... existing code ...

  Future<void> scheduleNotification(int id, String title, String body, DateTime scheduledDate) async {
    // Ensure future date
    if (scheduledDate.isBefore(DateTime.now())) return;

    try {
      await _notificationsPlugin.zonedSchedule(
        id,
        title,
        body,
        tz.TZDateTime.from(scheduledDate, tz.local),
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'scheduled_channel',
            'Bill Reminders',
            channelDescription: 'Notifications for upcoming bills',
            importance: Importance.high,
            priority: Priority.high,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      );
      debugPrint('Notification Scheduled for $scheduledDate');
    } catch (e) {
      debugPrint('Error scheduling notification: $e');
    }
  }
  Future<void> checkUpcomingUnpaidBills() async {
    // Open box if not open (safety check)
    if (!Hive.isBoxOpen(HiveConstants.expenseBox)) {
       await Hive.openBox<ExpenseItem>(HiveConstants.expenseBox);
    }
    final expenseBox = Hive.box<ExpenseItem>(HiveConstants.expenseBox);
    final now = DateTime.now();
    
    // Find unpaid bills due in the last 5 days or next 3 days
    final unpaid = expenseBox.values.where((e) {
      if (e.isPaid || e.type != 'expense') return false;
      
      final difference = e.date.difference(now).inDays;
      // -5 means 5 days ago. 3 means in 3 days.
      return difference >= -5 && difference <= 3; 
    }).toList();

    if (unpaid.isNotEmpty) {
      final prefs = await SharedPreferences.getInstance();
      final lastNotif = prefs.getInt('last_due_soon_notif_day') ?? 0;
      
      if (lastNotif != now.day) {
        await _notificationsPlugin.show(
          888, // Special ID for summary
          'تذكير الفواتير',
          'لديك ${unpaid.length} فواتير/أقساط تستحق قريباً',
          const NotificationDetails(
            android: AndroidNotificationDetails(
              'reminders_channel',
              'Bill Reminders',
              channelDescription: 'General reminders for bills',
              importance: Importance.high,
              priority: Priority.high,
            ),
          ),
        );
        await prefs.setInt('last_due_soon_notif_day', now.day);
      }
    }
  }
}

final notificationServiceProvider = Provider<NotificationService>((ref) {
  throw UnimplementedError(); // Overridden in main
});
