import 'package:alero_alarm/core/models/alarm_models.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';

class LocalStorageService extends GetxService {
  static const String _boxName = 'alarms_box';
  late Box<AlarmModel> _alarmBox;

  /// Initialize Hive and Open Box
  Future<LocalStorageService> init() async {
    try {
      debugPrint('🔵 [StorageService] Initializing Hive...');
      await Hive.initFlutter();

      // Register Adapters (We will generate this later)
      Hive.registerAdapter(AlarmModelAdapter());

      // Open the box
      _alarmBox = await Hive.openBox<AlarmModel>(_boxName);
      debugPrint(
        '🟢 [StorageService] Hive Box "$_boxName" Opened. Count: ${_alarmBox.length}',
      );
    } catch (e, stackTrace) {
      debugPrint('🔴 [StorageService] Initialization Failed: $e');
      debugPrint(stackTrace.toString());
    }
    return this;
  }

  // ---------------- CRUD Operations ----------------

  /// Get all alarms
  List<AlarmModel> getAllAlarms() {
    final alarms = _alarmBox.values.toList();
    debugPrint('🟡 [StorageService] Fetched ${alarms.length} alarms');
    return alarms;
  }

  /// Save or Update an alarm
  Future<void> saveAlarm(AlarmModel alarm) async {
    try {
      debugPrint('🔵 [StorageService] Saving alarm: ${alarm.id}');
      await _alarmBox.put(alarm.id, alarm);
      debugPrint('🟢 [StorageService] Alarm saved successfully.');
    } catch (e) {
      debugPrint('🔴 [StorageService] Failed to save alarm: $e');
    }
  }

  /// Delete an alarm
  Future<void> deleteAlarm(String id) async {
    try {
      debugPrint('🔵 [StorageService] Deleting alarm: $id');
      await _alarmBox.delete(id);
      debugPrint('🟢 [StorageService] Alarm deleted.');
    } catch (e) {
      debugPrint('🔴 [StorageService] Failed to delete alarm: $e');
    }
  }

  /// Clear all data (Useful for debugging)
  Future<void> clearAll() async {
    debugPrint('⚠️ [StorageService] Clearing all data...');
    await _alarmBox.clear();
  }
}
