import 'package:alero_alarm/features/alarm_list/controllers/alarm_list_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AlarmListBinding extends Bindings {
  @override
  void dependencies() {
    debugPrint('🔗 [Binding] AlarmListBinding initialized');
    // LazyPut ensures the controller is created only when needed
    Get.lazyPut<AlarmListController>(() => AlarmListController());
  }
}
