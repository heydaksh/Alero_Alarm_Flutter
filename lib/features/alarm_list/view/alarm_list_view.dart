import 'package:alero_alarm/app/routes/app_routes.dart';
import 'package:alero_alarm/core/models/alarm_models.dart';
import 'package:alero_alarm/core/widget/double_back_to_exit.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart'; // Add intl: ^0.19.0 to pubspec for date formatting

import '../controllers/alarm_list_controller.dart';

class AlarmListView extends GetView<AlarmListController> {
  const AlarmListView({super.key});

  @override
  Widget build(BuildContext context) {
    debugPrint('[AlarmListView] Building UI...');

    // Use the theme defined in main.dart
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return DoubleBackToExit(
      child: Scaffold(
        // Futuristic Gradient Background
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                const Color(0xFF0F172A), // Deep dark blue
                const Color(0xFF1E293B), // Slightly lighter dark
              ],
            ),
          ),
          child: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildCustomAppBar(theme),
                Expanded(
                  // Obx makes this part rebuild whenever controller.alarms changes
                  child: Obx(() {
                    if (controller.isLoading.value) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (controller.alarms.isEmpty) {
                      return _buildEmptyState(theme);
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: controller.alarms.length,
                      itemBuilder: (context, index) {
                        final alarm = controller.alarms[index];
                        return _buildAlarmTile(
                          alarm,
                          index,
                          colorScheme,
                          theme,
                        );
                      },
                    );
                  }),
                ),
              ],
            ),
          ),
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () async {
            // Navigate to Create Page
            final result = await Get.toNamed(AppRoutes.createAlarm);

            // If result is true, it means we saved a new alarm. Refresh list.
            if (result == true) {
              controller.loadAlarms();
            }
          },
          backgroundColor: colorScheme.primary,
          child: const Icon(Icons.add, color: Colors.black),
        ),
      ),
    );
  }

  // ---- UI Components (Broken down for cleanliness) ----

  Widget _buildCustomAppBar(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Text(
        'MY ALARMS',
        style: theme.textTheme.headlineMedium?.copyWith(
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.alarm_off, size: 64, color: theme.disabledColor),
          const SizedBox(height: 16),
          Text("No alarms set yet.", style: theme.textTheme.bodyLarge),
        ],
      ),
    );
  }

  Widget _buildAlarmTile(
    AlarmModel alarm,
    int index,
    ColorScheme colorScheme,
    ThemeData theme,
  ) {
    final timeString = DateFormat('hh:mm').format(alarm.time);
    final amPmString = DateFormat('a').format(alarm.time);

    return GestureDetector(
      onTap: () => controller.editAlarm(alarm),
      onLongPress: () {
        Get.dialog(
          AlertDialog(
            title: const Text("Delete Alarm"),
            content: const Text("Are you sure you want to delete this alarm?"),
            actions: [
              TextButton(
                onPressed: () => Get.back(),
                child: const Text("Cancel"),
              ),
              TextButton(
                onPressed: () {
                  controller.deleteAlarm(alarm.id);
                  Get.back();
                },
                child: const Text("Delete"),
              ),
            ],
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        // Glassmorphism-like card style
        decoration: BoxDecoration(
          color: colorScheme.surface.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: alarm.isEnabled
                ? colorScheme.primary.withValues(alpha: 0.5)
                : Colors.transparent,
            width: 1,
          ),
          boxShadow: [
            if (alarm.isEnabled)
              BoxShadow(
                color: colorScheme.primary.withValues(alpha: 0.2),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Time Display
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        timeString,
                        style: theme.textTheme.displayMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: alarm.isEnabled
                              ? Colors.white
                              : theme.disabledColor,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        amPmString,
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: alarm.isEnabled
                              ? colorScheme.primary
                              : theme.disabledColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  // Label and Smart Wake indicator
                  Row(
                    children: [
                      Text(alarm.label, style: theme.textTheme.bodyMedium),
                      if (alarm.isSmartWakeEnabled) ...[
                        const SizedBox(width: 8),
                        Icon(
                          Icons.auto_awesome,
                          size: 14,
                          color: colorScheme.secondary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Smart Wake',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.secondary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
              // The Toggle Switch
              Transform.scale(
                scale: 1.2,
                child: Switch(
                  value: alarm.isEnabled,
                  onChanged: (val) => controller.toggleAlarmStatus(index, val),
                  activeThumbColor: colorScheme.primary,
                  activeTrackColor: colorScheme.primary.withValues(alpha: 0.3),
                  inactiveThumbColor: theme.disabledColor,
                  inactiveTrackColor: Colors.transparent,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
