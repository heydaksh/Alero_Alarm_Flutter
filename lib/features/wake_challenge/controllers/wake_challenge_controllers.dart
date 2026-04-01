import 'dart:async';
import 'dart:math';

import 'package:alero_alarm/core/models/alarm_models.dart';
import 'package:alero_alarm/core/services/alarm_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_ringtone_player/flutter_ringtone_player.dart';
import 'package:get/get.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:vibration/vibration.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

class WakeChallengeController extends GetxController {
  final AlarmService _alarmService = Get.find<AlarmService>();
  // Challenge State
  var shakeCount = 0.obs;
  var snoozeDurationMinutes = 5;

  var targetShakes = 20; // Default, will load from arguments
  var isShakeCompleted = false.obs;
  var isQrCompleted = false.obs;
  var requiresQr = false; // Load from args

  var debugSensorValue = 'Waiting...'.obs;
  // Sensor Subscription
  StreamSubscription? _accelerometerSubscription;

  @override
  void onInit() {
    super.onInit();
    debugPrint('[WakeChallenge] Controller Initialized. ALARM IS RINGING!');

    // 1. Get arguments (Alarm Configuration)
    if (Get.arguments != null) {
      final args = Get.arguments as Map<String, dynamic>;
      targetShakes = args['shakeTarget'] ?? 20;
      requiresQr = args['requiresQr'] ?? false;
    }

    // 2. Start Shake Detection
    _initShakeDetection();

    //force scree on
    WakelockPlus.enable();
    // Redundant Play (Safety)
    FlutterRingtonePlayer().playAlarm(
      looping: true,
      volume: 1.0,
      asAlarm: true,
    );
  }

  void _initShakeDetection() {
    // FIX: Use accelerometerEventStream() instead of accelerometerEvents
    _accelerometerSubscription = accelerometerEventStream().listen((
      AccelerometerEvent event,
    ) {
      if (isShakeCompleted.value) return;

      // 1. Calculate g-force
      // Earth gravity is ~9.8. We detect spikes above that.
      double gForce = sqrt(
        event.x * event.x + event.y * event.y + event.z * event.z,
      );

      // Update Debug Text
      debugSensorValue.value = "Force: ${gForce.toStringAsFixed(1)}";

      // 2. Threshold Logic
      // 13.0 is a moderate shake (9.8 is resting)
      if (gForce > 13.0) {
        shakeCount.value++;

        // Check if target reached
        if (shakeCount.value >= targetShakes) {
          _completeShakeChallenge();
        }
      }
    });
  }

  void _completeShakeChallenge() {
    isShakeCompleted.value = true;
    Vibration.vibrate(duration: 500); // Long vibrate on success
    _checkAllChallenges();
    debugPrint('✅ [WakeChallenge] SHAKE Challenge Completed');
  }

  void onQrScanned(String? code) {
    if (code != null && !isQrCompleted.value) {
      isQrCompleted.value = true;
      Vibration.vibrate(duration: 500);
      debugPrint('✅ [WakeChallenge] QR Challenge Completed');
      _checkAllChallenges();
    }
  }

  void snooze() async {
    debugPrint(
      "[WAKE CHALLENGE] snoozing for $snoozeDurationMinutes minutes..",
    );

    // stop current ringing..
    await _alarmService.stopAlarm();
    //schedule a temoporary alarm
    final snoozeTime = DateTime.now().add(
      Duration(minutes: snoozeDurationMinutes),
    );
    final snoozeAlarm = AlarmModel(
      id: "snooze_${DateTime.now().millisecondsSinceEpoch}",
      time: snoozeTime,
      label: "Snooze",
      snoozeDurationMinutes: snoozeDurationMinutes,
    );
    await _alarmService.scheduleAlarm(snoozeAlarm);
    Get.snackbar(
      "Snoozed",
      "Alarm will ring again in $snoozeDurationMinutes minutes.",
    );
    _cleanUpAndExit();
  }

  // ---- Clean up (Snooze) and exit ----

  void _cleanUpAndExit() {
    WakelockPlus.disable(); // release the screen wake lock.
    _accelerometerSubscription?.cancel();
    //close app activity and lock again.
    SystemNavigator.pop();
  }

  void _checkAllChallenges() {
    bool shakeDone = isShakeCompleted.value;
    bool qrDone = !requiresQr || isQrCompleted.value;

    if (shakeDone && qrDone) {
      dismissAlarm();
    }
  }

  // PUBLIC Method for View to call

  void dismissAlarm() async {
    debugPrint('🎉 [WakeChallenge] DISMISSING ALARM...');

    // 1. Send Direct Signal
    await _alarmService.stopAlarm();

    // 2. Disable Wakelock
    WakelockPlus.disable();

    _accelerometerSubscription?.cancel();
    SystemNavigator.pop();
  }

  @override
  void onClose() {
    WakelockPlus.disable();
    _accelerometerSubscription?.cancel();
    super.onClose();
  }
}
