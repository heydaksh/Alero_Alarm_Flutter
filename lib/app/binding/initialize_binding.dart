import 'package:alero_alarm/core/services/local_storage_service.dart';
import 'package:get/get.dart';

import '../../core/services/alarm_service.dart';
// ... imports

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.putAsync(() => LocalStorageService().init());
    Get.putAsync(() => AlarmService().init()); // Add this line
  }
}
