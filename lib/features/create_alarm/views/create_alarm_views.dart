import 'package:alero_alarm/features/create_alarm/controller/create_alarm_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class CreateAlarmView extends GetView<CreateAlarmController> {
  const CreateAlarmView({super.key});

  @override
  Widget build(BuildContext context) {
    debugPrint('[CreateAlarmView] Building UI...');
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('CONFIGURE MISSION'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.check, color: Color(0xFF00E5FF)),
            onPressed: controller.saveAlarm,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // 1. Time Selection (Big & Bold)
            _buildTimePickerSection(context),

            const SizedBox(height: 30),

            // 2. Day Repeater
            _buildDaySelector(colorScheme),

            const SizedBox(height: 30),

            // 3. Label Input
            TextField(
              controller: controller.labelController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Mission Name',
                labelStyle: TextStyle(color: theme.disabledColor),
                enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: theme.disabledColor),
                ),
                focusedBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: colorScheme.primary),
                ),
              ),
            ),

            const SizedBox(height: 30),

            // 4. Futuristic Settings Cards
            _buildSmartWakeCard(colorScheme, theme),
            const SizedBox(height: 16),
            _buildChallengeCard(colorScheme, theme),

            const SizedBox(height: 16),
            _buildSnoozeCard(colorScheme),
          ],
        ),
      ),
    );
  }

  // ---- Sub-Widgets (Clean Code Strategy) ----

  Widget _buildTimePickerSection(BuildContext context) {
    return Center(
      child: GestureDetector(
        onTap: () async {
          final TimeOfDay? picked = await showTimePicker(
            context: context,
            initialTime: TimeOfDay.fromDateTime(controller.selectedTime.value),
            builder: (context, child) {
              return Theme(
                data: ThemeData.dark().copyWith(
                  colorScheme: const ColorScheme.dark(
                    primary: Color(0xFF00E5FF),
                    onPrimary: Colors.black,
                    surface: Color(0xFF1E293B),
                    onSurface: Colors.white,
                  ),
                ),
                child: child!,
              );
            },
          );
          if (picked != null) controller.updateTime(picked);
        },
        child: Obx(
          () => Text(
            DateFormat('hh:mm a').format(controller.selectedTime.value),
            style: const TextStyle(
              fontSize: 64,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: 2,
              shadows: [Shadow(blurRadius: 20, color: Color(0x6600E5FF))],
            ),
          ),
        ),
      ),
    );
  }

  // snooze card

  Widget _buildSnoozeCard(ColorScheme colorScheme) {
    return Container(
      padding: .all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: .circular(16),
      ),
      child: Row(
        mainAxisAlignment: .spaceBetween,
        children: [
          Row(
            children: [
              Icon(Icons.snooze, color: colorScheme.secondary),
              const SizedBox(width: 12),
              const Text(
                'Snooze Duration',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          Obx(
            () => DropdownButton<int>(
              value: controller.snoozeDurationMinutes.value,
              dropdownColor: const Color(0xFF1E293B),
              items: [5, 10, 15, 20, 25, 30].map((int value) {
                return DropdownMenuItem<int>(
                  value: value,
                  child: Text(
                    "$value mins",
                    style: const TextStyle(color: Colors.white),
                  ),
                );
              }).toList(),
              onChanged: (val) => controller.snoozeDurationMinutes.value = val!,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDaySelector(ColorScheme colorScheme) {
    final days = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(7, (index) {
        final dayValue = index == 0 ? 7 : index;
        return Obx(() {
          final isSelected = controller.selectedDays.contains(dayValue);
          return GestureDetector(
            onTap: () => controller.toggleDay(dayValue),
            child: _buildDayCircle(days[index], isSelected, colorScheme),
          );
        });
      }),
    );
  }

  Widget _buildDayCircle(
    String lable,
    bool isSelected,
    ColorScheme colorScheme,
  ) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: isSelected ? colorScheme.primary : Colors.transparent,
        shape: BoxShape.circle,
        border: Border.all(
          color: isSelected
              ? colorScheme.primary
              : Colors.grey.withValues(alpha: 0.5),
        ),
        boxShadow: isSelected
            ? [
                BoxShadow(
                  color: colorScheme.primary.withValues(alpha: 0.4),
                  blurRadius: 8,
                ),
              ]
            : [],
      ),
      alignment: Alignment.center,
      child: Text(
        lable,
        style: TextStyle(
          color: isSelected ? Colors.black : Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildSmartWakeCard(ColorScheme colorScheme, ThemeData theme) {
    return Obx(
      () => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: controller.isSmartWakeEnabled.value
                ? colorScheme.secondary
                : Colors.transparent,
          ),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.auto_awesome, color: colorScheme.secondary),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Text(
                              "Smart Wake",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            SizedBox(width: 10),
                            Container(
                              height: 30,
                              width: 30,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.1),
                                shape: BoxShape.circle,
                              ),
                              alignment: .center,

                              child: IconButton(
                                onPressed: () {
                                  Get.dialog(
                                    AlertDialog(
                                      title: const Text("Smart Wake"),
                                      content: const Text(
                                        "Smart Wake wakes you gently during light sleep",
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () => Get.back(),
                                          child: const Text("OK"),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                                icon: Icon(Icons.question_mark, size: 15),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 5),
                        Text(
                          "Wakes you gently during light sleep",
                          style: TextStyle(
                            color: theme.disabledColor,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Switch(
                  value: controller.isSmartWakeEnabled.value,
                  onChanged: (val) => controller.isSmartWakeEnabled.value = val,
                  activeThumbColor: colorScheme.secondary,
                ),
              ],
            ),
            // Expandable settings for wake window
            if (controller.isSmartWakeEnabled.value) ...[
              const Divider(color: Colors.white10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Wake Window"),
                  DropdownButton<int>(
                    value: controller.wakeWindowMinutes.value,
                    dropdownColor: const Color(0xFF1E293B),
                    items: [15, 30, 45, 60].map((int value) {
                      return DropdownMenuItem<int>(
                        value: value,
                        child: Text('$value mins'),
                      );
                    }).toList(),
                    onChanged: (val) =>
                        controller.wakeWindowMinutes.value = val!,
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildChallengeCard(ColorScheme colorScheme, ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "WAKE CHALLENGES",
            style: TextStyle(
              color: Colors.grey,
              fontSize: 12,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 16),

          // Shake Challenge Toggle
          Obx(
            () => _buildToggleRow(
              "Shake to Dismiss",
              Icons.vibration,
              controller.requiresShake.value,
              (val) => controller.requiresShake.value = val,
              colorScheme.primary,
            ),
          ),

          // QR Challenge Toggle
          const SizedBox(height: 8),
          Obx(
            () => _buildToggleRow(
              "QR Scan Required",
              Icons.qr_code_scanner,
              controller.requiresQr.value,
              (val) => controller.requiresQr.value = val,
              colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToggleRow(
    String label,
    IconData icon,
    bool value,
    Function(bool) onChanged,
    Color activeThumbColor,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(icon, size: 20, color: Colors.white70),
            const SizedBox(width: 12),
            Text(label, style: const TextStyle(fontSize: 15)),
          ],
        ),
        Switch(
          value: value,
          onChanged: onChanged,
          activeThumbColor: activeThumbColor,
        ),
      ],
    );
  }
}
