import 'package:alero_alarm/features/wake_challenge/controllers/wake_challenge_controllers.dart';
import 'package:get/get.dart';

class WakeChallengeBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(WakeChallengeController());
  }
}
