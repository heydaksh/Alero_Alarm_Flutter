import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';
import 'dart:ui';

import 'package:alero_alarm/core/models/alarm_models.dart';
import 'package:android_alarm_manager_plus/android_alarm_manager_plus.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_ringtone_player/flutter_ringtone_player.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vibration/vibration.dart';

// --- BACKGROUND NOTIFICATION RECEIVER (Fires when buttons are tapped) ---
@pragma('vm:entry-point')
void notificationTapBackground(NotificationResponse response) async {
  WidgetsFlutterBinding.ensureInitialized();
  debugPrint(
    '👆 [Background] Notification Button Tapped: ${response.actionId}',
  );

  // 1. Instantly kill audio and vibration
  final SendPort? sendPort = IsolateNameServer.lookupPortByName(
    'ALARM_STOP_PORT',
  );
  sendPort?.send('STOP');
  FlutterRingtonePlayer().stop();
  Vibration.cancel();

  // 2. Handle specific actions
  if (response.actionId == 'stop_action') {
    // Mute the alarm. Do NOT cancel the notification!
    // We leave the notification so the user must tap the body to do the challenge
    debugPrint('🛑 [Background] Alarm audio muted via STOP button.');
  } else if (response.actionId == 'snooze_action') {
    FlutterLocalNotificationsPlugin().cancelAll();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_ringing', false);
    int snoozeDuration = 5;
    if (response.payload != null) {
      final id = int.tryParse(response.payload!);
      if (id != null) {
        final prefs = await SharedPreferences.getInstance();
        snoozeDuration = prefs.getInt('snooze_duration_$id') ?? 5;
      }
    }
    debugPrint('💤 [Background] Snoozing for $snoozeDuration minutes...');
    final snoozeTime = DateTime.now().add(Duration(minutes: snoozeDuration));

    // IMPORTANT: Ensure AndroidAlarmManager is initialized in this isolate
    await AndroidAlarmManager.initialize();

    // Schedule a temporary background alarm
    await AndroidAlarmManager.oneShotAt(
      snoozeTime,
      999999, // Temp ID
      alarmCallback,
      exact: true,
      wakeup: true,
      allowWhileIdle: true,
      alarmClock: true,
    );
  }
}

// --- MAIN ALARM CALLBACK ---
@pragma('vm:entry-point')
void alarmCallback(int id) async {
  WidgetsFlutterBinding.ensureInitialized();
  debugPrint('⏰ [AlarmService] ALARM FIRED! ID: $id');

  // FIX: Save that the alarm is ringing so SplashController routes to Challenge!
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool('is_ringing', true);
  final snoozeDuration = prefs.getInt('snooze_duration_$id') ?? 5;

  // Cleanup Smart Wake isolate if it was running
  final swSendPort = IsolateNameServer.lookupPortByName(
    'SMART_WAKE_PORT_${id + 100000}',
  );
  swSendPort?.send('STOP');

  final ReceivePort receivePort = ReceivePort();
  IsolateNameServer.removePortNameMapping('ALARM_STOP_PORT');
  IsolateNameServer.registerPortWithName(
    receivePort.sendPort,
    'ALARM_STOP_PORT',
  );

  await FlutterRingtonePlayer().playAlarm(
    looping: true,
    volume: 1.0,
    asAlarm: true,
  );
  if (await Vibration.hasVibrator()) {
    Vibration.vibrate(pattern: [500, 1000, 500, 1000], repeat: 0);
  }

  receivePort.listen((message) async {
    if (message == "STOP") {
      await FlutterRingtonePlayer().stop();
      Vibration.cancel();
      IsolateNameServer.removePortNameMapping('ALARM_STOP_PORT');
      receivePort.close();
    }
  });

  final notifPlugin = FlutterLocalNotificationsPlugin();
  // FIX: Added Action Buttons!
  final androidDetails = AndroidNotificationDetails(
    'alarm_channel_v5', // Bumped version for fresh settings
    'Alarms',
    importance: Importance.max,
    priority: Priority.max,
    fullScreenIntent: true,
    ongoing: true,
    autoCancel: false,
    actions: [
      AndroidNotificationAction(
        'stop_action',
        'STOP',
        showsUserInterface: false,
        cancelNotification: false,
      ),
      AndroidNotificationAction(
        'snooze_action',
        'SNOOZE (${snoozeDuration}m)',
        showsUserInterface: false,
        cancelNotification: true,
      ),
    ],
  );

  await notifPlugin.show(
    id: id,
    title: "WAKE UP!",
    body: "Tap body to open challenge, or use buttons.",
    notificationDetails: NotificationDetails(android: androidDetails),
    payload: id.toString(),
  );
}

// --- SMART WAKE CALLBACK ---
@pragma('vm:entry-point')
void smartWakeCallback(int smartWakeId) async {
  WidgetsFlutterBinding.ensureInitialized();
  final mainAlarmId = smartWakeId - 100000;
  bool hasTriggered = false;

  final ReceivePort swPort = ReceivePort();
  IsolateNameServer.removePortNameMapping('SMART_WAKE_PORT_$smartWakeId');
  IsolateNameServer.registerPortWithName(
    swPort.sendPort,
    'SMART_WAKE_PORT_$smartWakeId',
  );

  StreamSubscription? subscription;

  void stopMonitoring() {
    subscription?.cancel();
    IsolateNameServer.removePortNameMapping('SMART_WAKE_PORT_$smartWakeId');
    swPort.close();
  }

  swPort.listen((message) {
    if (message == 'STOP') stopMonitoring();
  });

  subscription = accelerometerEventStream().listen((event) async {
    if (hasTriggered) return;
    double gForce = sqrt(
      event.x * event.x + event.y * event.y + event.z * event.z,
    );
    if (gForce > 11.5) {
      hasTriggered = true;
      stopMonitoring();
      await AndroidAlarmManager.cancel(mainAlarmId);
      alarmCallback(mainAlarmId);
    }
  });
}

// --- SERVICE CLASS ---
class AlarmService extends GetxService {
  final FlutterLocalNotificationsPlugin _notifPlugin =
      FlutterLocalNotificationsPlugin();

  Future<AlarmService> init() async {
    await _requestPermission();
    await _initNotifications();
    return this;
  }
  // lib/core/services/alarm_service.dart

  Future<void> _initNotifications() async {
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidInit);

    const channel = AndroidNotificationChannel(
      'alarm_channel_v5',
      'Alarms',
      importance: Importance.max,
      playSound: false,
      enableVibration: true,
    );

    await _notifPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(channel);

    await _notifPlugin.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) async {
        debugPrint(
          '👆 [Foreground] Notification Button Tapped: ${response.actionId}',
        );

        if (response.actionId == 'stop_action') {
          // Just mute, do NOT call stopAlarm() because it destroys the notification
          // The user still needs to tap the payload to open the Wake Challenge!
          final SendPort? sendPort = IsolateNameServer.lookupPortByName('ALARM_STOP_PORT');
          sendPort?.send('STOP');
          await FlutterRingtonePlayer().stop();
          Vibration.cancel();
          debugPrint('🛑 [Foreground] Alarm audio muted via STOP button.');
        } else if (response.actionId == 'snooze_action') {
          await stopAlarm();

          int snoozeDuration = 5;
          if (response.payload != null) {
            final id = int.tryParse(response.payload!);
            if (id != null) {
              final prefs = await SharedPreferences.getInstance();
              snoozeDuration = prefs.getInt('snooze_duration_$id') ?? 5;
            }
          }

          debugPrint('💤 [Foreground] Snoozing for $snoozeDuration minutes...');
          final snoozeTime = DateTime.now().add(
            Duration(minutes: snoozeDuration),
          );

          // Schedule the temporary snooze alarm
          await AndroidAlarmManager.oneShotAt(
            snoozeTime,
            999999, // Temporary Snooze ID
            alarmCallback,
            exact: true,
            wakeup: true,
            allowWhileIdle: true,
            alarmClock: true,
          );

          // Optional: Show a quick snackbar if the app happens to be visible
          if (Get.isSnackbarOpen == false) {
            Get.snackbar(
              "Snoozed",
              "Alarm will ring again in $snoozeDuration minutes",
            );
          }
        } else {
          // If they tap the body of the notification, go to the challenge
          Get.offAllNamed('/wake-challenge');
        }
      },
      // BACKGROUND TAP (User taps buttons while app is fully closed)
      onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
    );
  }

  Future<void> _requestPermission() async {
    if (Platform.isAndroid) {
      if (await Permission.scheduleExactAlarm.isDenied) {
        await Permission.scheduleExactAlarm.request();
      }
      if (await Permission.notification.isDenied) {
        await Permission.notification.request();
      }
      if (await Permission.ignoreBatteryOptimizations.isDenied) {
        await Permission.ignoreBatteryOptimizations.request();
      }
      if (await Permission.systemAlertWindow.isDenied) {
        await Permission.systemAlertWindow.request(); // Needed for lock screen
      }
    }
  }

  Future<void> scheduleAlarm(AlarmModel alarm) async {
    DateTime triggerTime = alarm.getNextTriggerAlarm() ?? alarm.time;
    final mainId = alarm.id.hashCode;

    // Save snooze configuration into SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('snooze_duration_$mainId', alarm.snoozeDurationMinutes);

    await AndroidAlarmManager.oneShotAt(
      triggerTime,
      mainId,
      alarmCallback,
      exact: true,
      wakeup: true,
      rescheduleOnReboot: true,
      alarmClock: true,
      allowWhileIdle: true,
    );

    if (alarm.isSmartWakeEnabled) {
      final smartWakeStartTime = triggerTime.subtract(
        Duration(minutes: alarm.wakeWindowMinutes),
      );
      if (smartWakeStartTime.isAfter(DateTime.now())) {
        await AndroidAlarmManager.oneShotAt(
          smartWakeStartTime,
          mainId + 100000,
          smartWakeCallback,
          exact: true,
          wakeup: true,
          allowWhileIdle: true,
        );
      }
    }
  }

  Future<void> cancelAlarm(int alarmId) async {
    debugPrint('🚫 [AlarmService] Canceling Alarm #$alarmId');
    await AndroidAlarmManager.cancel(alarmId);
    await AndroidAlarmManager.cancel(alarmId + 100000);

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('snooze_duration_$alarmId');

    // FIX: Actually stop the background isolate from playing!
    await stopAlarm();
  }

  Future<void> stopAlarm() async {
    final SendPort? sendPort = IsolateNameServer.lookupPortByName(
      'ALARM_STOP_PORT',
    );
    sendPort?.send('STOP'); // This kills the background isolate's audio

    await FlutterRingtonePlayer().stop();
    Vibration.cancel();
    await _notifPlugin.cancelAll();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_ringing', false);
  }
}
