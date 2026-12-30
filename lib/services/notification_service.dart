import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../models/appointment.dart';

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> init() async {
    if (kIsWeb || _initialized) return;

    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Kolkata'));

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _plugin.initialize(settings: settings);

    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();

    _initialized = true;
  }

  int _idPrimary(String appointmentId) => appointmentId.hashCode & 0x3FFFFFFF;
  int _idDayBefore(String appointmentId) => _idPrimary(appointmentId) + 100000;

  Future<void> scheduleReminder({
    required Appointment appointment,
    required int hoursBefore,
    bool sendDayBefore = true,
  }) async {
    if (kIsWeb || !_initialized) return;

    if (appointment.status == AppointmentStatus.cancelled ||
        appointment.status == AppointmentStatus.completed ||
        appointment.status == AppointmentStatus.noShow) {
      await cancelReminder(appointment.id);
      return;
    }

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'bookease_reminders',
        'Clinic Appointment Reminders',
        channelDescription: 'Upcoming OPD and dental appointment alerts',
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    );

    // 1. Short-term reminder (e.g., 2 hours before)
    final primaryTime = appointment.dateTime.subtract(
      Duration(hours: hoursBefore),
    );
    if (primaryTime.isAfter(DateTime.now())) {
      await _plugin.zonedSchedule(
        id: _idPrimary(appointment.id),
        title: 'Token #${appointment.tokenNumber} •${appointment.customerName}',
        body:
            '${appointment.serviceName} with ${appointment.staffName} in$hoursBefore hour(s).',
        scheduledDate: tz.TZDateTime.from(primaryTime, tz.local),
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }

    // 2. Optional 24-hour advance reminder to reduce no-shows
    if (sendDayBefore && hoursBefore != 24) {
      final dayBeforeTime = appointment.dateTime.subtract(
        const Duration(hours: 24),
      );
      if (dayBeforeTime.isAfter(DateTime.now())) {
        await _plugin.zonedSchedule(
          id: _idDayBefore(appointment.id),
          title:
              'Tomorrow: ${appointment.customerName} (#${appointment.tokenNumber})',
          body:
              '${appointment.serviceName} with${appointment.staffName} tomorrow. Tap to confirm.',
          scheduledDate: tz.TZDateTime.from(dayBeforeTime, tz.local),
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      }
    }
  }

  Future<void> cancelReminder(String appointmentId) async {
    if (kIsWeb || !_initialized) return;
    await _plugin.cancel(id: _idPrimary(appointmentId));
    await _plugin.cancel(id: _idDayBefore(appointmentId));
  }

  Future<void> cancelAll() async {
    if (kIsWeb || !_initialized) return;
    await _plugin.cancelAll();
  }
}
