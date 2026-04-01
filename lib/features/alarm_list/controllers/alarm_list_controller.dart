import 'package:alero_alarm/app/routes/app_routes.dart';
import 'package:alero_alarm/core/models/alarm_models.dart';
import 'package:alero_alarm/core/services/alarm_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:uuid/uuid.dart';

import '../../../core/services/local_storage_service.dart';

class AlarmListController extends GetxController {
  // Get the storage service instance
  final LocalStorageService _storage = Get.find<LocalStorageService>();
  final AlarmService _alarmService = Get.find<AlarmService>();

  // Reactive list of alarms that the UI will listen to
  final RxList<AlarmModel> alarms = <AlarmModel>[].obs;

  // Loading state for UI feedback
  final RxBool isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    debugPrint('🎮 [AlarmListController] onInit called');
    loadAlarms();
  }

  @override
  void onReady() {
    super.onReady();
    debugPrint('🎮 [AlarmListController] onReady - View is rendered');
  }

  // ---- Business Logic ----

  /// Fetches alarms from Hive and updates the reactive list
  void loadAlarms() {
    try {
      isLoading.value = true;
      debugPrint('🔵 [Controller] Loading alarms from storage...');

      final fetchedAlarms = _storage.getAllAlarms();
      alarms.assignAll(fetchedAlarms); // Update the reactive list

      debugPrint('🟢 [Controller] Loaded ${alarms.length} alarms.');
    } catch (e) {
      debugPrint('🔴 [Controller] Error loading alarms: $e');
      Get.snackbar("Error", "Failed to load alarms");
    } finally {
      isLoading.value = false;
    }
  }

  // Toggles alarm enabled state

  Future<void> toggleAlarmStatus(int index, bool value) async {
    final alarm = alarms[index];
    debugPrint('🔵 [Controller] Toggling alarm ${alarm.id} to $value');

    DateTime nextTime = alarm.time;

    if (value) {
      // Get exact next trigger time if we are turning it ON
      nextTime = alarm.getNextTriggerAlarm() ?? alarm.time;
      debugPrint('🔵 [Controller] Next trigger time: $nextTime');
    }

    // Create a copy with updated status
    final updatedAlarm = alarm.copyWith(isEnabled: value, time: nextTime);

    // Update local list instantly for UI responsiveness
    alarms[index] = updatedAlarm;

    // Save to storage asynchronously
    await _storage.saveAlarm(updatedAlarm);

    // FIX: Properly handle Android Alarm Manager Scheduling/Canceling
    if (value) {
      // If turned ON, schedule it
      await _alarmService.scheduleAlarm(updatedAlarm);
    } else {
      // If turned OFF, strictly cancel it (this kills the main alarm AND Smart Wake)
      await _alarmService.cancelAlarm(updatedAlarm.id.hashCode);
    }
  }

  /// TEMPORARY: Adds a dummy alarm to test the list functionality
  Future<void> addDummyAlarm() async {
    debugPrint('🔵 [Controller] Adding dummy alarm...');
    const uuid = Uuid();
    final newAlarm = AlarmModel(
      id: uuid.v4(), // Generate unique ID
      time: DateTime.now().add(const Duration(hours: 8)), // 8 hours from now
      label: 'Morning Hustle',
      isEnabled: true,
      isSmartWakeEnabled: true,
    );

    alarms.add(newAlarm); // Update UI instantly
    await _storage.saveAlarm(newAlarm); // Save to DB
    Get.snackbar(
      "Success",
      "Dummy Alarm Added",
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  void deleteAlarm(String id) async {
    await _storage.deleteAlarm(id);
    await _alarmService.cancelAlarm(id.hashCode);
    alarms.removeWhere((a) => a.id == id);
    Get.snackbar(
      'Success',
      'Alarm deleted successfully',
      snackPosition: .BOTTOM,
      backgroundColor: Colors.redAccent.withValues(alpha: 0.8),
      colorText: Colors.white,
    );
  }

  void editAlarm(AlarmModel alarm) async {
    final result = await Get.toNamed(AppRoutes.createAlarm, arguments: alarm);
    if (result == true) {
      loadAlarms();
    }
  }
}
