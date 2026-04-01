import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app/routes/app_routes.dart';
import '../../core/services/alarm_service.dart';
import '../../core/services/local_storage_service.dart';

class SplashController extends GetxController {
  @override
  void onInit() {
    super.onInit();
    _initServices();
  }

  Future<void> _initServices() async {
    debugPrint('🚀 [Splash] Initializing App...');

    // 1. Initialize Storage
    await Get.putAsync(() => LocalStorageService().init());

    // 2. Initialize Alarm Service
    await Get.putAsync(() => AlarmService().init());

    // 3. Artificial delay (optional, for smooth UX)
    await Future.delayed(const Duration(milliseconds: 500));

    debugPrint('🟢 [Splash] Services Ready. Navigating to Home.');

    final prefs = await SharedPreferences.getInstance();
    final isRinging = prefs.getBool('is_ringing') ?? false;

    if (isRinging) {
      debugPrint("[SPLASH] Alarm is Ringing!.. Redirecting to challenge.. ");
      Get.offNamed(AppRoutes.wakeChallenge);
    } else {
      debugPrint("[SPLASH] normal launching. Going to Home..");
      Get.offNamed(AppRoutes.home);
    }
  }
}
