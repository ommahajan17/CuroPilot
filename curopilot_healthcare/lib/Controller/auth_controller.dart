import 'dart:io';
import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:curopilot_healthcare/Model/user_model.dart';
import 'package:curopilot_healthcare/View/main_bottom_container.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

import '../View/pending_approval_view.dart';

class AuthController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final box = GetStorage();

  var isLoading = false.obs;
  var selectedRole = "paramedic".obs;
  var isRegisteringFlow = false.obs;

  var hospitals = <Map<String, dynamic>>[].obs;
  var selectedHospitalId = "".obs;

  @override
  void onInit() {
    super.onInit();
    _fetchHospitals();
  }

  Future<void> _fetchHospitals() async {
    try {
      final snapshot =
          await _firestore
              .collection('hospitals')
              .where('status', isEqualTo: 'active')
              .get();
      hospitals.value =
          snapshot.docs
              .map((doc) => {'id': doc.id, 'name': doc['name']})
              .toList();
    } catch (e) {
      debugPrint("System Assessment: Error loading hospitals: $e");
    }
  }

  /// ✅ LOGOUT: Clear all cached data and session
  Future<void> logout() async {
    try {
      debugPrint("🚪 Logging out...");
      await _auth.signOut().timeout(const Duration(seconds: 10));
      await box.erase().timeout(const Duration(seconds: 5));
      isLoading.value = false;
      selectedRole.value = "paramedic";
      selectedHospitalId.value = "";
      debugPrint("✅ Logout complete");
    } on TimeoutException catch (_) {
      debugPrint("⚠️ Logout timeout");
      isLoading.value = false;
      selectedRole.value = "paramedic";
      selectedHospitalId.value = "";
    } catch (e) {
      debugPrint("❌ Logout error: $e");
    }
  }

  /// 🔥 CLINICAL REGISTRATION PROTOCOL
  Future<void> startRegistration({
    required String name,
    required String phone,
    required String license,
    required String email,
    required String password,
    required String gender,
  }) async {
    if (selectedHospitalId.value.isEmpty) {
      _showError(
        "Missing Clinical Data",
        "Please select your assigned hospital command center.",
      );
      return;
    }

    if (isLoading.value) return;

    try {
      isLoading.value = true;
      isRegisteringFlow.value = true;

      // 1. Create secure identity
      final userCred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      final uid = userCred.user!.uid;

      // 2. Format strict medical model
      UserModel newUser = UserModel(
        uid: uid,
        name: name.trim(),
        email: email.trim(),
        phone: "+91${phone.trim()}",
        license: license.trim(),
        gender: gender,
        hospitalId: selectedHospitalId.value,
        role: selectedRole.value,
        status: 'pending', // Requires explicit hospital admin approval
      );

      // 3. Dispatch to Firestore
      await _firestore.collection('users').doc(uid).set(newUser.toMap());

      isLoading.value = false;
      isRegisteringFlow.value = false;

      // 4. Route to waiting bay without signing out (required for real-time listener)
      Get.offAll(() => const PendingApprovalView());
    } on FirebaseAuthException catch (e) {
      isLoading.value = false;
      if (e.code == 'email-already-in-use') {
        _showError(
          "Identity Conflict",
          "This email is already registered in the system.",
        );
      } else {
        _showError(
          "Registration Error",
          e.message ?? "System failure. Try again.",
        );
      }
    } catch (e) {
      isLoading.value = false;
      _showError(
        "Critical Error",
        "Unable to establish connection to command center.",
      );
    }
  }

  /// 🔐 SECURE LOGIN PROTOCOL - EMAIL
  Future<void> loginWithEmail(String email, String password) async {
    if (isLoading.value) return;

    try {
      isLoading.value = true;

      // ✅ Check connectivity FIRST
      final connectivityResult = await Connectivity().checkConnectivity();
      if (connectivityResult.contains(ConnectivityResult.none)) {
        isLoading.value = false;
        _showError(
          "No Connection",
          "Please check your internet and try again.",
        );
        return;
      }

      // ✅ Attempt Firebase sign in with timeout
      final userCred = await _auth
          .signInWithEmailAndPassword(
            email: email.trim(),
            password: password.trim(),
          )
          .timeout(
            const Duration(seconds: 30),
            onTimeout: () {
              throw TimeoutException("Firebase authentication timeout");
            },
          );

      final uid = userCred.user!.uid;
      await _validateClinicalAccess(uid);
    } on FirebaseAuthException catch (e) {
      isLoading.value = false;
      String message = _getAuthErrorMessage(e);
      _showError("Login Failed", message);
    } on TimeoutException catch (_) {
      isLoading.value = false;
      _showError(
        "Connection Timeout",
        "Request took too long. Please try again.",
      );
    } catch (e) {
      isLoading.value = false;
      debugPrint("❌ Login error: $e");
      _showError("Error", "Login failed. Please try again.");
    }
  }

  /// ✅ Get user-friendly Firebase auth error messages
  String _getAuthErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
        return 'Incorrect password.';
      case 'email-already-in-use':
        return 'Email already registered.';
      case 'weak-password':
        return 'Password is too weak.';
      case 'invalid-email':
        return 'Invalid email format.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'too-many-requests':
        return 'Too many login attempts. Try again later.';
      default:
        return 'Authentication failed. Please try again.';
    }
  }

  /// 📱 SECURE LOGIN PROTOCOL - PHONE NUMBER (REMOVED)
  // Phone login removed - using email-only authentication

  /// 🏥 HOSPITAL ADMIN ACCESS VALIDATOR
  Future<void> _validateClinicalAccess(String uid) async {
    try {
      // ✅ Fetch user document with timeout
      final doc = await _firestore
          .collection('users')
          .doc(uid)
          .get()
          .timeout(
            const Duration(seconds: 15),
            onTimeout: () {
              throw TimeoutException("Firestore query timeout");
            },
          );

      if (!doc.exists || doc.data() == null) {
        await _auth.signOut();
        isLoading.value = false;
        return _showError(
          "Record Missing",
          "User record not found. Please register.",
        );
      }

      final userData = UserModel.fromMap(doc.data()!, doc.id);

      // 🟥 BLOCKED PROTOCOL
      if (userData.status == 'rejected') {
        await _auth.signOut();
        isLoading.value = false;
        return _showError(
          "Access Denied",
          "Your access request has been rejected.",
        );
      }

      if (userData.status == 'suspended') {
        await _auth.signOut();
        isLoading.value = false;
        return _showError(
          "Access Suspended",
          "Your access has been suspended. Contact your admin.",
        );
      }

      // 🟡 PENDING PROTOCOL
      if (userData.status != 'active') {
        isLoading.value = false;
        Get.offAll(() => const PendingApprovalView());
        Get.snackbar(
          "Pending Approval",
          "Your clinical access is under review.",
          backgroundColor: Colors.orange.shade800,
          colorText: Colors.white,
          duration: const Duration(seconds: 5),
        );
        return;
      }

      // 🛡️ ROLE VALIDATION
      if (userData.role.toLowerCase() != selectedRole.value.toLowerCase()) {
        await _auth.signOut();
        isLoading.value = false;
        return _showError(
          "Role Mismatch",
          "Your registered role doesn't match.",
        );
      }

      // 📱 DEVICE BINDING (TABLETS ONLY) - ✅ Improved with null safety
      try {
        // ✅ Use safer size calculation without Get.context
        final screenSize = MediaQueryData.fromView(
          WidgetsBinding.instance.window,
        );
        final isTablet = screenSize.size.shortestSide >= 600;

        if (isTablet) {
          final deviceId = await _getDeviceId();
          if (deviceId != null) {
            final deviceDoc = await _firestore
                .collection('devices')
                .where('deviceId', isEqualTo: deviceId)
                .get()
                .timeout(const Duration(seconds: 10));

            if (deviceDoc.docs.isEmpty ||
                deviceDoc.docs.first['status'] != 'active') {
              await _auth.signOut();
              isLoading.value = false;
              return _showError(
                "Device Error",
                "This device is not registered with an ambulance.",
              );
            }
            box.write('ambulanceId', deviceDoc.docs.first['ambulanceId']);
          }
        }
      } catch (e) {
        debugPrint("⚠️ Device binding check error: $e");
        // Don't fail login for device binding check
      }

      // 🟢 GRANT ACCESS & CACHE
      try {
        await _firestore
            .collection('users')
            .doc(uid)
            .update({'lastLogin': FieldValue.serverTimestamp()})
            .timeout(const Duration(seconds: 5));
      } catch (e) {
        debugPrint("⚠️ Could not update last login: $e");
        // Non-critical - don't fail login
      }

      box.write('logged_in', true);
      box.write('uid', uid);
      box.write('role', userData.role);
      box.write('hospitalId', userData.hospitalId);

      isLoading.value = false;
      // ✅ Use direct widget navigation instead of named routes
      Get.offAll(() => const MainContainer(), transition: Transition.fadeIn);
    } on TimeoutException catch (_) {
      isLoading.value = false;
      _showError("Timeout", "Request took too long. Please try again.");
    } on FirebaseException catch (e) {
      isLoading.value = false;
      debugPrint("❌ Firestore error: $e");
      _showError("Server Error", "Failed to verify access. Please try again.");
    } catch (e) {
      isLoading.value = false;
      debugPrint("❌ Validation error: $e");
      _showError("Error", "Something went wrong. Please try again.");
    }
  }

  Future<String?> _getDeviceId() async {
    var deviceInfo = DeviceInfoPlugin();
    if (Platform.isAndroid) return (await deviceInfo.androidInfo).id;
    if (Platform.isIOS) return (await deviceInfo.iosInfo).identifierForVendor;
    return null;
  }

  void _showError(String title, String message) => Get.snackbar(
    title,
    message,
    backgroundColor: const Color(0xFFD32F2F),
    colorText: Colors.white,
    margin: const EdgeInsets.all(16),
    snackPosition: SnackPosition.TOP,
    borderRadius: 8,
  );

  @override
  void onClose() {
    // ✅ Ensure all resources are cleaned up
    // Currently no persistent listeners or timers
    // Add cleanup here if needed in future updates
    super.onClose();
  }
}
