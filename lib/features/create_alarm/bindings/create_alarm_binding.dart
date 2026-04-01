import 'package:alero_alarm/features/create_alarm/controller/create_alarm_controller.dart';
import 'package:get/get.dart';

class CreateAlarmBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CreateAlarmController>(() => CreateAlarmController());
  }
}