import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:curopilot_healthcare/View/login_page_view.dart';
import 'package:curopilot_healthcare/View/main_bottom_container.dart';
import 'package:curopilot_healthcare/View/pending_approval_view.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../View/onboarding_screen.dart';

class SplashController extends GetxController {
  final box = GetStorage();

  @override
  void onInit() {
    super.onInit();
    _navigate();
  }

  /// ✅ Lazy getters to ensure Firebase is initialized
  FirebaseAuth get auth {
    try {
      return FirebaseAuth.instance;
    } catch (e) {
      debugPrint("❌ Firebase Auth not ready: $e");
      rethrow;
    }
  }

  FirebaseFirestore get firestore {
    try {
      return FirebaseFirestore.instance;
    } catch (e) {
      debugPrint("❌ Firestore not ready: $e");
      rethrow;
    }
  }

  void _navigate() async {
    try {
      // ✅ Wait for Firebase to be initialized
      // Firebase is initialized in main.dart before runApp()
      await _ensureFirebaseInitialized();

      // Read local cache (no Firebase needed)
      final bool isFirstTime = box.read('first_time') ?? true;
      final bool isLoggedIn = box.read('logged_in') ?? false;

      /// Add 2 second delay to let splash animations play
      await Future.delayed(const Duration(milliseconds: 2000));

      /// 🔥 DECISION ENGINE
      if (isFirstTime) {
        Get.offAll(() => OnboardingView());
      } else if (!isLoggedIn) {
        Get.offAll(() => LoginView());
      } else {
        /// Verify Firebase session
        await _verifyAndRestoreSession();
      }
    } catch (e) {
      debugPrint("❌ Navigation error: $e");
      // Fallback to login on any error
      Get.offAll(() => LoginView());
    }
  }

  /// ✅ Ensure Firebase is initialized
  Future<void> _ensureFirebaseInitialized() async {
    try {
      if (Firebase.apps.isEmpty) {
        debugPrint("⚠️ Firebase not initialized, initializing now...");
        await Firebase.initializeApp();
      }
      debugPrint("✅ Firebase ready");
    } catch (e) {
      debugPrint("❌ Firebase initialization failed: $e");
      rethrow;
    }
  }

  /// 🔐 VERIFY STORED SESSION
  Future<void> _verifyAndRestoreSession() async {
    try {
      final currentUser = auth.currentUser;
      final storedUid = box.read('uid') as String?;

      if (currentUser == null || storedUid == null) {
        _routeToLogin("session_expired_title", "error_session_expired");
        return;
      }

      if (currentUser.uid != storedUid) {
        await auth.signOut();
        box.erase();
        _routeToLogin("session_mismatch_title", "error_session_mismatch");
        return;
      }

      final doc =
          await firestore.collection('users').doc(currentUser.uid).get();

      if (!doc.exists) {
        await auth.signOut();
        box.erase();
        _routeToLogin("User Record Missing", "Please register again.");
        return;
      }

      // ✅ ADDED: Null safety check before accessing data()
      if (doc.data() == null) {
        await auth.signOut();
        box.erase();
        _routeToLogin("Invalid User Data", "Please register again.");
        return;
      }

      final userData = doc.data()!;
      final status = userData['status'] as String? ?? 'unknown';
      final role = userData['role'] as String? ?? '';
      final hospitalId = userData['hospitalId'] as String? ?? '';

      if (status == 'rejected' || status == 'suspended') {
        await auth.signOut();
        box.erase();
        final msg =
            status == 'rejected'
                ? "Your access request was rejected."
                : "Your access has been suspended.";
        _routeToLogin("Access Denied", msg);
        return;
      }

      if (status != 'active') {
        Get.offAll(() => const PendingApprovalView());
        return;
      }

      final cachedRole = box.read('role') as String? ?? '';
      if (cachedRole.toLowerCase() != role.toLowerCase()) {
        await auth.signOut();
        box.erase();
        _routeToLogin("Role Mismatch", "Your registered role doesn't match.");
        return;
      }

      final cachedHospitalId = box.read('hospitalId') as String? ?? '';
      if (cachedHospitalId.isEmpty || cachedHospitalId != hospitalId) {
        await auth.signOut();
        box.erase();
        _routeToLogin(
          "Hospital Changed",
          "Your hospital assignment has changed.",
        );
        return;
      }

      /// 📱 Device binding for tablets - ✅ Use safer size calculation
      try {
        final screenSize = MediaQueryData.fromView(
          WidgetsBinding.instance.window,
        );
        final isTablet = screenSize.size.shortestSide >= 600;

        if (isTablet) {
          final deviceId = box.read('ambulanceId');
          if (deviceId == null || deviceId.toString().isEmpty) {
            await auth.signOut();
            box.erase();
            _routeToLogin("Device Error", "This device is not registered.");
            return;
          }

          final deviceCheck =
              await firestore
                  .collection('devices')
                  .where('ambulanceId', isEqualTo: deviceId)
                  .get();

          if (deviceCheck.docs.isEmpty ||
              deviceCheck.docs.first['status'] != 'active') {
            await auth.signOut();
            box.erase();
            _routeToLogin(
              "Device Inactive",
              "This device is no longer active.",
            );
            return;
          }
        }
      } catch (e) {
        debugPrint("⚠️ Device binding check error: $e");
        // Don't fail restoration for device binding issues
      }

      /// ✅ ALL CHECKS PASSED
      Get.offAll(() => const MainContainer());
    } catch (e) {
      debugPrint("❌ Session verification error: $e");
      await auth.signOut();
      box.erase();
      _routeToLogin("Session Error", "Failed to verify session.");
    }
  }

  void _routeToLogin(String title, String message) {
    Get.offAll(() => LoginView());
    Future.delayed(const Duration(milliseconds: 500), () {
      Get.snackbar(
        title,
        message,
        backgroundColor: const Color(0xFFD32F2F),
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 5),
      );
    });
  }
}
