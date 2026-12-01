import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Recordatorios locales (RF-06 en plan gratuito Spark): no requieren
/// servidor y funcionan sin conexión.
class ReminderService {
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  Future<void> _init() async {
    if (_ready) return;
    tzdata.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Pacific/Easter'));
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(),
      ),
    );
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
    _ready = true;
  }

  /// Avisa a las 18:00 del día anterior al retiro.
  Future<void> schedulePickupReminder({
    required int id,
    required DateTime pickupDate,
    required String slot,
  }) async {
    try {
      await _init();
      final day = pickupDate.subtract(const Duration(days: 1));
      final when = tz.TZDateTime(tz.local, day.year, day.month, day.day, 18);
      if (when.isBefore(tz.TZDateTime.now(tz.local))) return;
      await _plugin.zonedSchedule(
        id: id,
        title: 'Mañana es tu retiro a domicilio',
        body: 'Deja tus reciclables listos para el bloque $slot.',
        scheduledDate: when,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'retiros',
            'Retiros a domicilio',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    } catch (_) {
      // Un recordatorio fallido no debe impedir la solicitud.
    }
  }
}

final reminderServiceProvider = Provider((ref) => ReminderService());
