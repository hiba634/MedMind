import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_10y.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter/foundation.dart';
import 'package:medmind/models/models.dart';
import 'package:medmind/services/database_service.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  // Background callback for notification actions when app is terminated
  @pragma('vm:entry-point')
  static Future<void> notificationTapBackground(NotificationResponse response) async {
    WidgetsFlutterBinding.ensureInitialized();
    
    // Automatically cancel the notification if it is an ongoing alarm
    if (response.id != null) {
      await FlutterLocalNotificationsPlugin().cancel(id: response.id!);
    }

    final id = response.payload;
    if (id != null) {
      if (response.actionId == 'take') {
        await DatabaseService().markAsTaken(id);
      } else if (response.actionId == 'dismiss') {
        await DatabaseService().markAsMissed(id);
      }
    }
  }

  Future<void> init() async {
    if (kIsWeb) {
      debugPrint('NotificationService: Web platform detected. Skipping local notifications initialization.');
      return;
    }

    // 1. Initialize timezone database
    tz.initializeTimeZones();

    // 2. Initialize local notifications
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
    );

    await _notificationsPlugin.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) async {
        // Dismiss the notification upon user interaction
        if (response.id != null) {
          await _notificationsPlugin.cancel(id: response.id!);
        }
        
        final id = response.payload;
        if (id != null) {
          if (response.actionId == 'take') {
            await DatabaseService().markAsTaken(id);
          } else if (response.actionId == 'dismiss') {
            await DatabaseService().markAsMissed(id);
          } else {
            debugPrint("Notification clicked: $id");
          }
        }
      },
      onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
    );

    // 3. Request permissions automatically on start
    await requestPermissions();
  }

  Future<void> requestPermissions() async {
    if (kIsWeb) return;
    final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
        _notificationsPlugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    if (androidImplementation != null) {
      // Request post notifications permission (Android 13+)
      await androidImplementation.requestNotificationsPermission();
      // Request exact alarms permission (Android 12+)
      await androidImplementation.requestExactAlarmsPermission();
    }
  }

  /// Schedule a repeating daily notification for the given medication reminder
  Future<void> scheduleReminder(ReminderModel reminder) async {
    if (kIsWeb) return;
    if (!reminder.isActive) {
      await cancelReminder(reminder);
      return;
    }

    try {
      final parts = reminder.time.split(':');
      if (parts.length != 2) return;
      final int hour = int.parse(parts[0]);
      final int minute = int.parse(parts[1]);

      // Create a local DateTime for the target hour & minute
      final nowLocal = DateTime.now();
      var scheduledLocal = DateTime(
        nowLocal.year,
        nowLocal.month,
        nowLocal.day,
        hour,
        minute,
      );

      // If scheduled time is in the past, schedule it for the next day
      if (scheduledLocal.isBefore(nowLocal)) {
        scheduledLocal = scheduledLocal.add(const Duration(days: 1));
      }

      // Convert local DateTime to UTC
      final scheduledUtc = scheduledLocal.toUtc();

      // Create TZDateTime in UTC timezone (which is robust and doesn't depend on device localization database names)
      final scheduledDate = tz.TZDateTime(
        tz.UTC,
        scheduledUtc.year,
        scheduledUtc.month,
        scheduledUtc.day,
        scheduledUtc.hour,
        scheduledUtc.minute,
      );

      // Convert reminder.id string into a positive 32-bit int
      final int notificationId = reminder.id.hashCode & 0x7FFFFFFF;

      // Define Notification Details with High Priority, Alarm Ringtone, and Sound Looping
      const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
        'medmind_alarms_channel_v2', // Incremented channel ID to force update settings on existing devices
        'Medicine Reminders',
        channelDescription: 'Highly visible notification channel with repeating system alarm sound to remind medicine intake',
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        sound: RawResourceAndroidNotificationSound('alarm'), // System Alarm Ringtone
        enableVibration: true,
        fullScreenIntent: true,
        actions: <AndroidNotificationAction>[
          AndroidNotificationAction(
            'take',
            'Take',
            showsUserInterface: false,
            cancelNotification: true,
          ),
          AndroidNotificationAction(
            'dismiss',
            'Dismiss',
            showsUserInterface: false,
            cancelNotification: true,
          ),
        ],
    visibility: NotificationVisibility.public,
    ticker: 'Medicine Alarm',
    ongoing: true,
    autoCancel: false,
    category: AndroidNotificationCategory.alarm,
   audioAttributesUsage: AudioAttributesUsage.alarm,
    styleInformation: BigTextStyleInformation(''),
      );

      const NotificationDetails platformDetails = NotificationDetails(
        android: androidDetails,
      );

      await _notificationsPlugin.zonedSchedule(
        id: notificationId,
        title: '💊 Medicine Reminder: ${reminder.medicineName}',
        body: 'It is time to take your dose: ${reminder.dosage}',
        scheduledDate: scheduledDate,
        notificationDetails: platformDetails,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        payload: reminder.id,
      );
      Future.delayed(const Duration(minutes: 1), () async {
         if (reminder.isActive) {
         scheduleReminder(reminder);
         }
      });

      debugPrint('Alarm scheduled successfully for ${reminder.medicineName} at ${reminder.time} (Local) -> $scheduledDate (UTC) (ID: $notificationId)');
    } catch (e) {
      debugPrint('Failed to schedule alarm notification: $e');
    }
  }

  /// Cancel a scheduled notification for the given reminder
  Future<void> cancelReminder(ReminderModel reminder) async {
    if (kIsWeb) return;
    final int notificationId = reminder.id.hashCode & 0x7FFFFFFF;
    await _notificationsPlugin.cancel(id: notificationId);
    debugPrint('Alarm notification canceled for reminder ID: $notificationId');
  }

  /// Cancel all scheduled alarms
  Future<void> cancelAll() async {
    if (kIsWeb) return;
    await _notificationsPlugin.cancelAll();
    debugPrint('All alarm notifications canceled.');
  }
}
Future<void> markAsTaken(String reminderId) async {
  debugPrint("Medicine marked as TAKEN: $reminderId");
}

Future<void> dismissReminder(String reminderId) async {
  debugPrint("Reminder dismissed: $reminderId");
}