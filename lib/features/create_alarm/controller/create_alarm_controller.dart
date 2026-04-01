import 'package:alero_alarm/core/models/alarm_models.dart';
import 'package:alero_alarm/core/services/alarm_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:uuid/uuid.dart';

import '../../../core/services/local_storage_service.dart';

class CreateAlarmController extends GetxController {
  final LocalStorageService _storage = Get.find<LocalStorageService>();
  final AlarmService _alarmService = Get.find<AlarmService>();

  // Form State
  var selectedTime = DateTime.now().add(const Duration(minutes: 5)).obs;
  var labelController = TextEditingController(text: 'Morning Mission');

  // Day Selection (0 = Mon, 6 = Sun)
  var selectedDays = <int>[].obs;

  // Futuristic Features State
  var isSmartWakeEnabled = false.obs;
  var wakeWindowMinutes = 30.obs; // Default 30 min window

  var requiresShake = false.obs;
  var shakeTarget = 20.obs; // Default 20 shakes

  var requiresQr = false.obs;
  // Snooze
  var snoozeDurationMinutes = 5.obs;

  // Editing Mode
  String? _editingAlarmId;

  @override
  void onInit() {
    super.onInit();
    // Check if an alarm was passed for editing
    if (Get.arguments is AlarmModel) {
      final AlarmModel alarm = Get.arguments;
      _editingAlarmId = alarm.id;

      // Load existing data into reactive variables
      selectedTime.value = alarm.time;
      labelController.text = alarm.label;
      selectedDays.assignAll(alarm.repeatDays);

      // Fix: Load Smart Wake and other features
      isSmartWakeEnabled.value = alarm.isSmartWakeEnabled;
      wakeWindowMinutes.value = alarm.wakeWindowMinutes;
      requiresShake.value = alarm.requiresShake;
      shakeTarget.value = alarm.shakeTarget;
      snoozeDurationMinutes.value = alarm.snoozeDurationMinutes;
    }
  }

  void toogleDay(int day) {
    if (selectedDays.contains(day)) {
      selectedDays.remove(day);
    } else {
      selectedDays.add(day);
    }
  }

  // ---- Actions ----

  void updateTime(TimeOfDay newTime) {
    final now = DateTime.now();
    final dt = DateTime(
      now.year,
      now.month,
      now.day,
      newTime.hour,
      newTime.minute,
    );
    selectedTime.value = dt.isBefore(now)
        ? dt.add(const Duration(days: 1))
        : dt;

    debugPrint(
      '[CreateAlarmController] Time updated to: ${selectedTime.value}',
    );
  }

  void toggleDay(int dayIndex) {
    if (selectedDays.contains(dayIndex)) {
      selectedDays.remove(dayIndex);
    } else {
      selectedDays.add(dayIndex);
    }
    // Sort to keep UI consistent
    selectedDays.sort();
  }

  // ---- SAVE ALARM ----

  Future<void> saveAlarm() async {
    debugPrint('[CreateAlarmController] Attempting to save...');

    try {
      final id = _editingAlarmId ?? const Uuid().v4();

      final newAlarm = AlarmModel(
        id: id,
        time: selectedTime.value,
        label: labelController.text,
        isEnabled: true,
        repeatDays: List<int>.from(selectedDays),
        isSmartWakeEnabled: isSmartWakeEnabled.value,
        wakeWindowMinutes: wakeWindowMinutes.value,
        requiresShake: requiresShake.value,
        shakeTarget: shakeTarget.value,
        requiresQrScan: requiresQr.value,
        qrTargetData: 'any',
        snoozeDurationMinutes: snoozeDurationMinutes.value,
      );

      await _storage.saveAlarm(newAlarm);

      // FIX: Cancel any existing background tasks for this ID before scheduling the new one
      // This guarantees no old Smart Wake instances are left lingering.
      await _alarmService.cancelAlarm(id.hashCode);

      // Schedule the fresh, updated alarm
      await _alarmService.scheduleAlarm(newAlarm);

      debugPrint('[CreateAlarmController] Alarm saved. Navigating back.');
      Get.back(result: true);
    } catch (e) {
      debugPrint('[CreateAlarmController] Save failed: $e');
      Get.snackbar("Error", "Could not save alarm");
    }
  }

  @override
  void onClose() {
    labelController.dispose();
    super.onClose();
  }
}
