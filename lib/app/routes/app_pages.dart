import 'package:alero_alarm/features/alarm_list/alarm_list_binding.dart';
import 'package:alero_alarm/features/alarm_list/view/alarm_list_view.dart';
import 'package:alero_alarm/features/create_alarm/bindings/create_alarm_binding.dart';
import 'package:alero_alarm/features/create_alarm/views/create_alarm_views.dart';
import 'package:alero_alarm/features/splash/splash_view.dart';
import 'package:alero_alarm/features/wake_challenge/bindings/wake_challenges_bindings.dart';
import 'package:alero_alarm/features/wake_challenge/views/wake_challenge_views.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'app_routes.dart';

class AppPages {
  // The starting route of the app
  static const initial = AppRoutes.splash;

  static final routes = [
    // ... HOME route
    GetPage(name: AppRoutes.splash, page: () => const SplashView()),
    GetPage(
      name: AppRoutes.home,
      page: () => const AlarmListView(),
      binding: AlarmListBinding(),
    ),
    GetPage(
      name: AppRoutes.createAlarm,
      page: () => const CreateAlarmView(),
      binding: CreateAlarmBinding(),
      transition: Transition.downToUp, // Nice animation
    ),
    GetPage(
  name: AppRoutes.wakeChallenge,
  page: () => const WakeChallengeView(),
  binding: WakeChallengeBinding(),
  transition: Transition.fadeIn,
),
  ];
}

// A simple middleware to log navigation actions (Senior Dev practice)
class RouteLoggingMiddleware extends GetMiddleware {
  @override
  GetPage? onPageCalled(GetPage? page) {
    debugPrint('🚢 [Router] Navigating to: ${page?.name}');
    return super.onPageCalled(page);
  }
}
