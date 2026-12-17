import 'package:boby/controllers/app_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class Background extends StatelessWidget {
  const Background({super.key});

  @override
  Widget build(BuildContext context) {
    final appController = Get.find<AppController>();
    final media = MediaQuery.of(context);
    final decodeWidth = (media.size.width * media.devicePixelRatio)
        .round()
        .clamp(320, 1280);
    return Obx(
      () => SizedBox(
        width: double.infinity,
        height: double.infinity,
        child: Image.asset(
          appController.backGroundImage.value == ""
              ? "assets/backgrounds/grass.jpg"
              : appController.backGroundImage.value,
          fit: BoxFit.cover,
          cacheWidth: decodeWidth,
          gaplessPlayback: true,
        ),
      ),
    );
  }
}
