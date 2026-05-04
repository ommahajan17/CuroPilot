import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'Controller/language_controller.dart';
import 'Controller/auth_controller.dart';
import 'Localization/app_translations.dart';

import 'Services/database_service.dart';
import 'Controller/notification_controller.dart';
import 'View/curopilot_splash_screen.dart';

// 🔥 BACKGROUND FCM HANDLER
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint("Background FCM: ${message.messageId}");
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1️⃣ CRITICAL: Initialize storage first
  await GetStorage.init();
  Get.put(LanguageController(), permanent: true);

  // 2️⃣ CRITICAL: Load environment variables
  try {
    await dotenv.load(fileName: ".env");
  } catch (e) {
    debugPrint("⚠️ .env not found: $e");
  }

  // 3️⃣ CRITICAL: Initialize Firebase BEFORE runApp()
  try {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "AIzaSyAugYm-svHlg5bbhD_HJSmEzokXQ3gIZcQ",
        appId: "1:435609901360:android:afeb7c437b4806c6e6d0f5",
        messagingSenderId: "435609901360",
        projectId: "curopilot-healthcare",
        storageBucket: "curopilot-healthcare.firebasestorage.app",
      ),
    );
    debugPrint("✅ Firebase initialized successfully");
  } catch (e) {
    debugPrint("❌ Firebase initialization error: $e");
  }

  // 4️⃣ REGISTER FCM HANDLER
  try {
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  } catch (e) {
    debugPrint("⚠️ FCM handler registration failed: $e");
  }

  runApp(const MainApp());

  // 5️⃣ BACKGROUND SERVICES
  Future.delayed(const Duration(milliseconds: 500), () async {
    try {
      Get.put(AuthController(), permanent: true);
      Get.put(DatabaseService(), permanent: true);
      Get.put(NotificationController(), permanent: true);
      debugPrint("✅ Services initialized");
    } catch (e) {
      debugPrint("⚠️ Services error: $e");
    }
  });
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    final languageController = Get.find<LanguageController>();

    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      translations: AppTranslations(),
      locale: languageController.selectedLocale.value,
      fallbackLocale: AppTranslations.fallbackLocale,

      /// 🔥 GLOBAL RESPONSIVENESS FIX
      builder: (context, child) {
        final mediaQuery = MediaQuery.of(context);

        /// 🔥 LOCK FONT SCALE (CRITICAL UI STABILITY FIX)
        /// Prevents users with large font accessibility settings on their tablet
        /// from completely breaking the medical UI layout.
        return MediaQuery(
          data: mediaQuery.copyWith(textScaler: const TextScaler.linear(1.0)),
          child: child!,
        );
      },

      home: const SplashView(),

      /// 🔥 CLEAN + SAFE PRODUCTION THEME
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1E4FBF)),
        scaffoldBackgroundColor: Colors.white,
      ),
    );
  }
}
