import 'package:android_alarm_manager_plus/android_alarm_manager_plus.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'app/routes/app_pages.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AndroidAlarmManager.initialize();
  runApp(const FuturisticAlarmApp());
}

class FuturisticAlarmApp extends StatelessWidget {
  const FuturisticAlarmApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Futuristic Alarm',
      debugShowCheckedModeBanner: false,

      // Theme Configuration
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0F172A),
        primaryColor: const Color(0xFF00E5FF),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF00E5FF),
          secondary: Color(0xFF7C4DFF),
          surface: Color(0xFF1E293B),
        ),
      ),

      // Routing: Start at Splash, let Splash handle the logic
      initialRoute: AppPages.initial,
      getPages: AppPages.routes,
    );
  }
}
