import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../controllers/wake_challenge_controllers.dart';

class WakeChallengeView extends GetView<WakeChallengeController> {
  const WakeChallengeView({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 40, bottom: 20),
                child: GestureDetector(
                  onLongPress: controller.dismissAlarm, // Emergency bypass
                  child: const Text(
                    "WAKE UP",
                    style: TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF00E5FF),
                      letterSpacing: 4,
                    ),
                  ),
                ),
              ),

              Expanded(
                child: Obx(() {
                  if (!controller.isShakeCompleted.value) {
                    return _buildShakeInterface();
                  }
                  if (controller.requiresQr &&
                      !controller.isQrCompleted.value) {
                    return _buildQrScanner();
                  }
                  return const Center(child: CircularProgressIndicator());
                }),
              ),

              // SNOOZE BUTTON
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.snooze, color: Colors.white),
                  label: Text(
                    "SNOOZE (${controller.snoozeDurationMinutes}m)",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF7C4DFF),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 40,
                      vertical: 20,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  onPressed: controller.snooze,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildShakeInterface() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.vibration, size: 100, color: Colors.white),
          const SizedBox(height: 30),
          Obx(
            () => Text(
              "${controller.shakeCount.value} / ${controller.targetShakes}",
              style: const TextStyle(
                fontSize: 60,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            "SHAKE TO DISMISS",
            style: TextStyle(color: Colors.grey, letterSpacing: 2),
          ),
        ],
      ),
    );
  }

  Widget _buildQrScanner() {
    return Column(
      children: [
        Expanded(
          child: Container(
            margin: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFF00E5FF), width: 2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: MobileScanner(
                onDetect: (capture) {
                  for (final barcode in capture.barcodes) {
                    controller.onQrScanned(barcode.rawValue);
                  }
                },
              ),
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsets.all(20.0),
          child: Text(
            "SCAN ANY QR CODE",
            style: TextStyle(color: Colors.white, fontSize: 18),
          ),
        ),
      ],
    );
  }
}
