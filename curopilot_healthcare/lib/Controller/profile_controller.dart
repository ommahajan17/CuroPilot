import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:curopilot_healthcare/Controller/auth_controller.dart';
import 'package:curopilot_healthcare/Model/user_model.dart';
import 'package:curopilot_healthcare/View/login_page_view.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:image_picker/image_picker.dart';

class ProfileController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final box = GetStorage();

  var isLoading = true.obs;
  var isUpdating = false.obs;

  var currentUser = Rxn<UserModel>();
  var hospitalName = "Loading...".obs;
  var assignedAmbulance = "Pending".obs;

  // 🔥 LOCAL STORAGE FOR PROFILE IMAGE (No Firebase Storage needed)
  var localProfileImagePath = "".obs;

  // Edit Controllers
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  var selectedGender = "".obs;

  // Security Controllers (For Email/Password changes)
  final currentPasswordController = TextEditingController();
  final newEmailController = TextEditingController();
  final newPasswordController = TextEditingController();

  // 🔥 Firebase Listener - Must be stored for cleanup
  StreamSubscription? _userDataSub;

  final ImagePicker _picker = ImagePicker();

  @override
  void onInit() {
    super.onInit();
    // Load the locally saved image path if it exists
    localProfileImagePath.value = box.read('local_profile_image') ?? '';
    assignedAmbulance.value = box.read('ambulanceId') ?? 'Pending Assignment';
    _listenToUserData();
  }

  @override
  void onClose() {
    // ✅ Cancel Firebase listener
    _userDataSub?.cancel();

    // ✅ Clear sensitive data before disposal
    currentPasswordController.clear();
    newPasswordController.clear();
    newEmailController.clear();

    // ✅ Dispose all controllers
    nameController.dispose();
    phoneController.dispose();
    currentPasswordController.dispose();
    newEmailController.dispose();
    newPasswordController.dispose();
    super.onClose();
  }

  // ==========================================
  // 📡 REAL-TIME FIRESTORE LISTENER
  // ==========================================
  void _listenToUserData() {
    String? uid = _auth.currentUser?.uid ?? box.read('uid');
    if (uid == null) return;

    // ✅ Cancel previous subscription if exists
    _userDataSub?.cancel();

    _userDataSub = _firestore
        .collection('users')
        .doc(uid)
        .snapshots()
        .listen(
          (doc) async {
            if (doc.exists && doc.data() != null) {
              try {
                currentUser.value = UserModel.fromMap(doc.data()!, doc.id);

                nameController.text = currentUser.value!.name;
                phoneController.text = currentUser.value!.phone.replaceFirst(
                  '+91',
                  '',
                );
                selectedGender.value = currentUser.value!.gender;

                await _fetchHospitalName(currentUser.value!.hospitalId);
                isLoading.value = false;
              } catch (e) {
                debugPrint('Error parsing user data: $e');
                isLoading.value = false;
              }
            }
          },
          onError: (error) {
            debugPrint('User data listener error: $error');
            isLoading.value = false;
          },
        );
  }

  Future<void> _fetchHospitalName(String hospitalId) async {
    try {
      final doc =
          await _firestore.collection('hospitals').doc(hospitalId).get();
      if (doc.exists)
        hospitalName.value = doc.data()?['name'] ?? 'Unknown Hospital';
    } catch (e) {
      hospitalName.value = 'Unknown Hospital';
    }
  }

  // ==========================================
  // 📸 LOCAL PROFILE IMAGE UPLOAD
  // ==========================================
  Future<void> uploadProfilePicture() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );
      if (image == null) return;

      // Save locally and persist the path in GetStorage
      localProfileImagePath.value = image.path;
      box.write('local_profile_image', image.path);

      Get.snackbar(
        "Photo Updated",
        "Profile picture saved locally to your device.",
        backgroundColor: Colors.green.shade700,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
    } catch (e) {
      Get.snackbar(
        "Error",
        "Could not access gallery.",
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
      );
    }
  }

  // ==========================================
  // ✏️ UPDATE PERSONAL DETAILS
  // ==========================================
  Future<void> updatePersonalDetails() async {
    // ✅ Comprehensive validation before Firebase write
    if (!_validatePersonalDetails()) {
      return;
    }

    try {
      isUpdating.value = true;
      String uid = currentUser.value!.uid;

      // ✅ Validate uid is not empty
      if (uid.isEmpty) {
        _showError("User ID missing. Please log in again.");
        return;
      }

      // ✅ Prepare validated data
      final updateData = {
        'name': nameController.text.trim(),
        'phone': "+91${phoneController.text.trim()}",
        'gender': selectedGender.value,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      // ✅ Add 10-second timeout for Firebase write
      await _firestore
          .collection('users')
          .doc(uid)
          .update(updateData)
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () {
              throw TimeoutException(
                'Update timeout',
                const Duration(seconds: 10),
              );
            },
          );

      isUpdating.value = false;
      Get.back(); // Close Sheet
      _showSuccess("Personal information updated.");
    } on TimeoutException catch (_) {
      isUpdating.value = false;
      _showError(
        "Update timed out. Please check your connection and try again.",
      );
    } catch (e) {
      isUpdating.value = false;
      _showError("Update failed: ${e.toString()}");
    }
  }

  // ✅ Validation helper method
  bool _validatePersonalDetails() {
    final name = nameController.text.trim();
    final phone = phoneController.text.trim();

    if (name.isEmpty) {
      _showError("Name cannot be empty.");
      return false;
    }

    if (name.length < 3) {
      _showError("Name must be at least 3 characters.");
      return false;
    }

    if (phone.isEmpty) {
      _showError("Phone number cannot be empty.");
      return false;
    }

    if (phone.length != 10 || !RegExp(r'^[6-9]').hasMatch(phone)) {
      _showError("Enter a valid 10-digit Indian phone number.");
      return false;
    }

    if (selectedGender.value.isEmpty) {
      _showError("Please select a gender.");
      return false;
    }

    return true;
  }

  // ✅ Helper methods for consistent error/success messages
  void _showError(String message) {
    Get.snackbar(
      "Error",
      message,
      backgroundColor: Colors.red.shade700,
      colorText: Colors.white,
      snackPosition: SnackPosition.TOP,
    );
  }

  void _showSuccess(String message) {
    Get.snackbar(
      "Success",
      message,
      backgroundColor: Colors.green.shade700,
      colorText: Colors.white,
      snackPosition: SnackPosition.TOP,
    );
  }

  // ==========================================
  // 🔐 SECURE AUTHENTICATION UPDATES
  // ==========================================
  Future<bool> _reauthenticateUser(String password) async {
    try {
      User? user = _auth.currentUser;
      if (user == null || user.email == null) return false;

      AuthCredential credential = EmailAuthProvider.credential(
        email: user.email!,
        password: password,
      );
      await user.reauthenticateWithCredential(credential);
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<void> updateAuthCredentials({required bool isEmailUpdate}) async {
    String currentPass = currentPasswordController.text.trim();
    String newEmail = newEmailController.text.trim();
    String newPass = newPasswordController.text.trim();

    if (currentPass.isEmpty) {
      Get.snackbar(
        "Security Error",
        "Current password is required.",
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
      );
      return;
    }

    isUpdating.value = true;
    bool isAuthenticated = await _reauthenticateUser(currentPass);

    if (!isAuthenticated) {
      isUpdating.value = false;
      Get.snackbar(
        "Authentication Failed",
        "Incorrect current password.",
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
      );
      return;
    }

    try {
      User? user = _auth.currentUser;

      if (isEmailUpdate) {
        if (newEmail.isEmpty || !newEmail.contains('@'))
          throw Exception("Invalid Email");
        // Firebase v6+ syntax
        await user!.verifyBeforeUpdateEmail(newEmail);
        await _firestore.collection('users').doc(user.uid).update({
          'email': newEmail,
        });
        Get.snackbar(
          "Verification Sent",
          "Please check your new email to verify the change.",
          backgroundColor: Colors.green.shade700,
          colorText: Colors.white,
          duration: const Duration(seconds: 5),
        );
      } else {
        if (newPass.length < 8) throw Exception("Password too short");
        await user!.updatePassword(newPass);
        Get.snackbar(
          "Success",
          "Login Password successfully updated.",
          backgroundColor: Colors.green.shade700,
          colorText: Colors.white,
        );
      }

      isUpdating.value = false;
      currentPasswordController.clear();
      newEmailController.clear();
      newPasswordController.clear();
      Get.back(); // Close Security Sheet
    } catch (e) {
      isUpdating.value = false;
      Get.snackbar(
        "Update Failed",
        "Could not update credentials. Email might already be in use.",
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
      );
    }
  }

  // 🔒 SECURE LOGOUT WITH ROBUST ERROR HANDLING
  void handleLogout() {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          "Secure Logout?",
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        content: const Text(
          "Are you sure you want to securely log out of CuroPilot?",
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text(
              "CANCEL",
              style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFD32F2F),
            ),
            onPressed: () {
              Get.back(); // Close dialog
              _performLogout();
            },
            child: const Text(
              "LOGOUT",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// ✅ Secure logout implementation with robust error handling
  Future<void> _performLogout() async {
    try {
      debugPrint("🚪 Initiating logout...");

      // Get AuthController and call logout
      final authController = Get.find<AuthController>();
      await authController.logout();

      debugPrint("✅ Logout complete");

      // Show success message
      Get.snackbar(
        "Logged Out",
        "You have been securely logged out.",
        backgroundColor: Colors.green.shade700,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );

      // ✅ Use direct widget navigation (no named routes needed)
      await Future.delayed(const Duration(milliseconds: 500));
      Get.offAll(() => const LoginView(), transition: Transition.fadeIn);
    } catch (e) {
      debugPrint("❌ Logout error: $e");

      // Force logout anyway - clear all data
      try {
        await FirebaseAuth.instance.signOut();
        await GetStorage().erase();
        debugPrint("✅ Force logout complete");
      } catch (forceErr) {
        debugPrint("⚠️ Force logout error: $forceErr");
      }

      // ✅ Still navigate to login even on error
      await Future.delayed(const Duration(milliseconds: 500));
      Get.offAll(() => const LoginView(), transition: Transition.fadeIn);
    }
  }
}
