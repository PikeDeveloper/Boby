import 'dart:async';

import 'package:boby/controllers/app_controller.dart';
import 'package:boby/ui/screens/main_screen/main_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'services/storage_service.dart';
import 'services/firebase_service.dart';
import 'services/daily_report_service.dart';

import 'utils/routes.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!kIsWeb) {
    unawaited(
      SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]),
    );
  }

  // Initialize local storage before first frame so persisted UI settings are ready
  await Get.putAsync<StorageService>(() => StorageService.init());
  Get.put(AppController());

  runApp(const MainApp());

  // Defer Firebase init and daily report until after the first frame renders
  WidgetsBinding.instance.addPostFrameCallback((_) {
    unawaited(
      FirebaseService()
          .initialize()
          .then((_) => DailyReportService.checkAndSendDailyReport())
          .catchError((Object e) {
            debugPrint('Firebase initialization skipped/failed: $e');
          }),
    );
  });
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Material App',
      initialRoute: MainScreen.route,
      getPages: Routes.routes,
      theme: ThemeData(
        textTheme: GoogleFonts.comicNeueTextTheme(),
        useMaterial3: true,
      ),
    );
  }
}
