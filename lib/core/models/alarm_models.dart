import 'package:hive/hive.dart';

part 'alarm_models.g.dart';

@HiveType(typeId: 0)
class AlarmModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  DateTime time;

  @HiveField(2)
  bool isEnabled;

  @HiveField(3)
  String label;

  // Smart Wake Features [cite: 7]
  @HiveField(4)
  bool isSmartWakeEnabled;

  @HiveField(5)
  int wakeWindowMinutes; // e.g., 30 mins

  // Challenge Configuration [cite: 13]
  @HiveField(6)
  bool requiresShake;

  @HiveField(7)
  int shakeTarget;

  @HiveField(8)
  bool requiresQrScan;

  @HiveField(9)
  String? qrTargetData;

  // Recurring days (1 = Mon, 7 = Sun)
  @HiveField(10)
  List<int> repeatDays;

  @HiveField(11)
  int snoozeDurationMinutes;

  /// Calculates the next trigger time based on selected repeatDays
  DateTime? getNextTriggerAlarm() {
    final now = DateTime.now();
    // 1. If no days selected, run standard "Today vs Tomorrow" logic
    if (repeatDays.isEmpty) {
      final todayTime = DateTime(
        now.year,
        now.month,
        now.day,
        time.hour,
        time.minute,
      );
      // If time passed today, schedule for tomorrow
      return todayTime.isAfter(now)
          ? todayTime
          : todayTime.add(const Duration(days: 1));
    }
    // 2. Sort days to ensure order (1=Mon, ..., 7=Sun)
    repeatDays.sort();
    // 3. Check the next 7 days to find the first match
    for (int i = 0; i <= 7; i++) {
      final nextDay = now.add(Duration(days: i));
      // Reconstruct the alarm time for this specific day
      final nextTime = DateTime(
        nextDay.year,
        nextDay.month,
        nextDay.day,
        time.hour,
        time.minute,
      );
      // We use <= because if it's today, we must check if time has passed
      if (nextTime.isAfter(now)) {
        // Check if this day of week (1-7) is in our selected list
        if (repeatDays.contains(nextDay.weekday)) {
          return nextTime;
        }
      }
    }
    // Fallback (shouldn't be reached if logic is correct)
    return now.add(const Duration(hours: 1));
  }

  AlarmModel({
    required this.id,
    required this.time,
    this.isEnabled = true,
    this.label = 'Wake Up',
    this.isSmartWakeEnabled = false,
    this.wakeWindowMinutes = 30,
    this.requiresShake = false,
    this.shakeTarget = 20,
    this.requiresQrScan = false,
    this.qrTargetData,
    this.repeatDays = const [],
    this.snoozeDurationMinutes = 5,
  });

  // Helper to copy object for updates
  AlarmModel copyWith({
    DateTime? time,
    bool? isEnabled,
    String? label,
    bool? isSmartWakeEnabled,
    int? wakeWindowMinutes,
    bool? requiresShake,
    int? shakeTarget,
    bool? requiresQrScan,
    String? qrTargetData,
    List<int>? repeatDays,
    int? snoozeDurationMinutes,
  }) {
    return AlarmModel(
      id: id,
      time: time ?? this.time,
      isEnabled: isEnabled ?? this.isEnabled,
      label: label ?? this.label,
      isSmartWakeEnabled: isSmartWakeEnabled ?? this.isSmartWakeEnabled,
      wakeWindowMinutes: wakeWindowMinutes ?? this.wakeWindowMinutes,
      requiresShake: requiresShake ?? this.requiresShake,
      shakeTarget: shakeTarget ?? this.shakeTarget,
      requiresQrScan: requiresQrScan ?? this.requiresQrScan,
      qrTargetData: qrTargetData ?? this.qrTargetData,
      repeatDays: repeatDays ?? this.repeatDays,
      snoozeDurationMinutes:
          snoozeDurationMinutes ?? this.snoozeDurationMinutes,
    );
  }

  @override
  String toString() {
    return 'AlarmModel(id: $id, time: $time, enabled: $isEnabled, label: $label)';
  }
}
