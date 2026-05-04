import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:curopilot_healthcare/Model/emergency_model.dart';
import 'package:curopilot_healthcare/View/login_page_view.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:permission_handler/permission_handler.dart';

import '../Services/database_service.dart';
import 'main_controller.dart';
import '../View/patient_details_view.dart';

class HomeController extends GetxController with WidgetsBindingObserver {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final DatabaseService _dbService = Get.find<DatabaseService>();
  final box = GetStorage();

  var ongoingCases = <EmergencyModel>[].obs;
  var historyCases = <EmergencyModel>[].obs;

  var isGpsReady = true.obs;
  var isNetworkReady = true.obs;
  var isCameraReady = true.obs;
  var isMicReady = true.obs;

  var ambulanceId = "".obs;
  var hospitalId = "".obs;
  var userRole = "".obs;
  var userProfileImage = "".obs;

  Timer? _networkTimer;
  Timer? _refreshSyncTimer;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;
  StreamSubscription<QuerySnapshot>? _emergenciesSub;
  StreamSubscription<DocumentSnapshot>? _userProfileSub;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);

    _loadCasesFromCache();

    checkSystemHealth();
    _setupConnectivityListener();
    _networkTimer = Timer.periodic(
      const Duration(seconds: 10),
      (_) => _checkNetwork(),
    );

    /// 🔄 START PERIODIC SYNC TIMER - Detect hospital-side case closure in real-time
    _refreshSyncTimer = Timer.periodic(
      const Duration(seconds: 3),
      (_) => _performPeriodicSync(),
    );

    _verifyUserAndStartSync();
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    _networkTimer?.cancel();
    _refreshSyncTimer?.cancel();
    _connectivitySub?.cancel();
    _emergenciesSub?.cancel();
    _userProfileSub?.cancel();
    super.onClose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) checkSystemHealth();
  }

  void _saveCasesToCache(
    List<EmergencyModel> ongoing,
    List<EmergencyModel> history,
  ) {
    try {
      List<Map<String, dynamic>> ongoingMaps =
          ongoing.map((e) => e.toCacheMap()).toList();
      List<Map<String, dynamic>> historyMaps =
          history.map((e) => e.toCacheMap()).toList();

      box.write(
        'cache_ongoing_cases_${_auth.currentUser?.uid ?? "guest"}',
        jsonEncode(ongoingMaps),
      );
      box.write(
        'cache_history_cases_${_auth.currentUser?.uid ?? "guest"}',
        jsonEncode(historyMaps),
      );
    } catch (e) {
      debugPrint("Local Cache Write Error: $e");
    }
  }

  void _loadCasesFromCache() {
    try {
      String? ongoingData = box.read(
        'cache_ongoing_cases_${_auth.currentUser?.uid ?? "guest"}',
      );
      String? historyData = box.read(
        'cache_history_cases_${_auth.currentUser?.uid ?? "guest"}',
      );

      if (ongoingData != null) {
        List<dynamic> decodedOngoing = jsonDecode(ongoingData);
        ongoingCases.value =
            decodedOngoing
                .map((m) => EmergencyModel.fromMap(m, m['id']))
                .toList();
      }
      if (historyData != null) {
        List<dynamic> decodedHistory = jsonDecode(historyData);
        historyCases.value =
            decodedHistory
                .map((m) => EmergencyModel.fromMap(m, m['id']))
                .toList();
      }
    } catch (e) {
      debugPrint("Local Cache Read Error: $e");
    }
  }

  Future<void> checkSystemHealth() async {
    isCameraReady.value = await Permission.camera.isGranted;
    isMicReady.value = await Permission.microphone.isGranted;
    isGpsReady.value = await Permission.location.isGranted;
    await _checkNetwork();
  }

  Future<void> _checkNetwork() async {
    try {
      final connectivityResult = await Connectivity().checkConnectivity();
      if (connectivityResult.contains(ConnectivityResult.none)) {
        isNetworkReady.value = false;
        return;
      }
      final result = await InternetAddress.lookup(
        'google.com',
      ).timeout(const Duration(seconds: 5));
      bool currentlyOnline =
          result.isNotEmpty && result[0].rawAddress.isNotEmpty;

      if (currentlyOnline && !isNetworkReady.value) {
        _dbService.runAutoSync();
      }
      isNetworkReady.value = currentlyOnline;
    } catch (_) {
      isNetworkReady.value = false;
    }
  }

  void _setupConnectivityListener() {
    _connectivitySub = Connectivity().onConnectivityChanged.listen((results) {
      if (!results.contains(ConnectivityResult.none)) {
        _checkNetwork();
      } else {
        isNetworkReady.value = false;
      }
    });
  }

  void goToProfile() {
    if (Get.isRegistered<MainController>()) {
      Get.find<MainController>().changeTab(3);
    }
  }

  void goToCasesTab() {
    if (Get.isRegistered<MainController>()) {
      Get.find<MainController>().changeTab(1);
    }
  }

  void validateAndStartEmergency() {
    String currentRole = userRole.value.toLowerCase();

    if (!isNetworkReady.value) {
      Get.snackbar(
        'network_unavailable'.tr,
        'network_unavailable_message'.tr,
        backgroundColor: Colors.red.shade900,
        colorText: Colors.white,
        icon: const Icon(Icons.cloud_off_rounded, color: Colors.white),
        snackPosition: SnackPosition.TOP,
      );
      return;
    }

    if (ambulanceId.value.isEmpty || ambulanceId.value == "NO RIG ASSIGNED") {
      Get.snackbar(
        'rig_unassigned'.tr,
        'rig_unassigned_message'.tr,
        backgroundColor: Colors.orange.shade800,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
      return;
    }

    if (currentRole.contains('hospital')) {
      Get.snackbar(
        'restricted'.tr,
        'restricted_message'.tr,
        backgroundColor: Colors.orange.shade800,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
      return;
    }

    if (ongoingCases.isNotEmpty) {
      Get.snackbar(
        'active_mission'.tr,
        'active_mission_message'.tr,
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
      return;
    }

    if (!isCameraReady.value || !isMicReady.value || !isGpsReady.value) {
      Get.snackbar(
        'permissions_required'.tr,
        'permissions_required_message'.tr,
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
      return;
    }

    Get.to(
      () => const PatientDetailsView(),
      transition: Transition.rightToLeftWithFade,
    );
  }

  Future<void> _verifyUserAndStartSync() async {
    User? currentUser = _auth.currentUser;
    if (currentUser == null) return;

    _userProfileSub = _firestore
        .collection('users')
        .doc(currentUser.uid)
        .snapshots()
        .listen((userDoc) {
          if (!userDoc.exists) {
            _handleUnauthorizedAccess("User record not found");
            return;
          }

          final data = userDoc.data() as Map<String, dynamic>;
          final status = data['status'] ?? 'unknown';

          /// 🔥 SECURITY CHECK: Verify user status is still active
          if (status != 'active') {
            _handleUnauthorizedAccess(
              "Your access was revoked. Status: $status",
            );
            return;
          }

          userRole.value = data['role'] ?? 'paramedic';
          userProfileImage.value = data['profileImageUrl'] ?? '';
          hospitalId.value = data['hospitalId'] ?? data['hospitalID'] ?? '';

          /// 🔐 PRODUCTION FIX: Only use ASSIGNED ambulance IDs
          /// NO DEFAULTS! Empty string = Unassigned state
          String serverAmbId =
              data['ambulanceId'] ??
              data['ambulanceID'] ??
              data['deviceId'] ??
              '';
          String localAmbId =
              box.read('ambulanceId') ?? box.read('deviceId') ?? '';

          if (serverAmbId.isNotEmpty) {
            ambulanceId.value = serverAmbId;
            debugPrint(
              "✅ User assigned to ambulance: $serverAmbId (from server)",
            );
          } else if (localAmbId.isNotEmpty) {
            ambulanceId.value = localAmbId;
            debugPrint(
              "✅ User assigned to ambulance: $localAmbId (from cache)",
            );
          } else {
            /// ⚠️ NO ASSIGNMENT - Set to empty, NOT default
            ambulanceId.value = "";
            debugPrint(
              "⚠️ User NOT assigned to any ambulance. Awaiting assignment.",
            );
          }

          /// 🔥 ONLY START LISTENING IF PROPERLY ASSIGNED
          if (ambulanceId.value.isNotEmpty && hospitalId.value.isNotEmpty) {
            _listenToEmergencies();
          } else if (ambulanceId.value.isEmpty) {
            debugPrint(
              "⏸️  Emergency sync paused: Waiting for ambulance assignment",
            );
          }
        });
  }

  /// 🔒 HANDLE UNAUTHORIZED ACCESS
  void _handleUnauthorizedAccess(String reason) {
    debugPrint("🚨 Unauthorized Access: $reason");
    _emergenciesSub?.cancel();
    _userProfileSub?.cancel();

    Future.delayed(const Duration(milliseconds: 500), () {
      Get.snackbar(
        "Access Revoked",
        reason,
        backgroundColor: const Color(0xFFD32F2F),
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );

      Future.delayed(const Duration(seconds: 2), () async {
        try {
          await _auth.signOut();
          box.erase();
        } catch (e) {
          debugPrint("⚠️ Signout error: $e");
        }
        // ✅ Use direct widget navigation instead of named routes
        Get.offAll(() => const LoginView(), transition: Transition.fadeIn);
      });
    });
  }

  void _listenToEmergencies() {
    _emergenciesSub?.cancel();

    /// 🔥 PRODUCTION CHECK: Verify assignment before querying
    if (ambulanceId.value.isEmpty || hospitalId.value.isEmpty) {
      debugPrint("❌ Cannot listen to emergencies: Unassigned user detected");
      return;
    }

    /// ✅ FIXED: Include 'CLOSED' and 'COMPLETED' status to populate case history
    /// Hospital can set either CLOSED or COMPLETED
    Query<Map<String, dynamic>> caseQuery = _firestore
        .collection('emergencies')
        .where(
          'status',
          whereIn: [
            'REQUESTED',
            'ONGOING',
            'TRANSFERRED',
            'CLOSED',
            'COMPLETED',
          ],
        )
        .orderBy('status', descending: false)
        .orderBy('createdAt', descending: true);
    String currentRole = userRole.value.toLowerCase();
    final userId = box.read('uid') as String? ?? '';

    if ((currentRole == 'hospital_admin' || currentRole == 'hospital_user') &&
        hospitalId.value.isNotEmpty) {
      /// 🏥 HOSPITAL ADMIN: See all emergencies for their hospital
      caseQuery = caseQuery.where('hospitalId', isEqualTo: hospitalId.value);
    } else if (currentRole == 'paramedic' || currentRole == 'driver') {
      /// 👤 DRIVER/PARAMEDIC: Only see emergencies assigned to THIS user
      if (userId.isEmpty) {
        debugPrint("⚠️ No userId found for emergency query");
        return;
      }
      caseQuery = caseQuery.where('assignedTo', isEqualTo: userId);
    } else {
      debugPrint("⚠️ Unknown role for emergency query: $currentRole");
      return;
    }

    _emergenciesSub = caseQuery.snapshots().listen(
      (snapshot) {
        List<EmergencyModel> tempOngoing = [];
        List<EmergencyModel> tempHistory = [];

        for (var doc in snapshot.docs) {
          try {
            final rawData = doc.data();
            EmergencyModel emergency = EmergencyModel.fromMap(rawData, doc.id);

            /// 🔥 CRITICAL: Handle both CLOSED and COMPLETED status
            if (emergency.status == 'CLOSED' ||
                emergency.status == 'COMPLETED') {
              tempHistory.add(emergency);
              debugPrint(
                "📍 Case moved to history: ${emergency.id} (Status: ${emergency.status})",
              );
            } else {
              /// ✅ REQUESTED, ONGOING, TRANSFERRED stay in ongoing
              tempOngoing.add(emergency);
            }
          } catch (e) {
            debugPrint("Data Parsing Error: $e");
          }
        }

        ongoingCases.value = tempOngoing;
        historyCases.value = tempHistory;

        debugPrint(
          "✅ Sync Complete: ${tempOngoing.length} ongoing, ${tempHistory.length} history",
        );

        _saveCasesToCache(tempOngoing, tempHistory);
      },
      onError: (error) {
        debugPrint("Database Stream Error: $error");
      },
    );
  }

  /// 🔄 PERIODIC SYNC: Force refresh every 3 seconds to detect real-time updates
  /// This ensures hospital-side case closures are reflected immediately
  Future<void> _performPeriodicSync() async {
    try {
      if (ambulanceId.value.isEmpty || hospitalId.value.isEmpty) return;

      String currentRole = userRole.value.toLowerCase();
      final userId = box.read('uid') as String? ?? '';

      Query<Map<String, dynamic>> query = _firestore
          .collection('emergencies')
          .where(
            'status',
            whereIn: [
              'REQUESTED',
              'ONGOING',
              'TRANSFERRED',
              'CLOSED',
              'COMPLETED',
            ],
          );

      if ((currentRole == 'hospital_admin' || currentRole == 'hospital_user') &&
          hospitalId.value.isNotEmpty) {
        query = query.where('hospitalId', isEqualTo: hospitalId.value);
      } else if (currentRole == 'paramedic' || currentRole == 'driver') {
        if (userId.isEmpty) return;
        query = query.where('assignedTo', isEqualTo: userId);
      }

      /// 🔥 GET LATEST DATA FROM FIRESTORE
      final snapshot = await query.get();

      List<EmergencyModel> tempOngoing = [];
      List<EmergencyModel> tempHistory = [];

      for (var doc in snapshot.docs) {
        try {
          final rawData = doc.data();
          EmergencyModel emergency = EmergencyModel.fromMap(rawData, doc.id);

          /// ⚡ IMMEDIATE STATUS CHECK - Handle both CLOSED and COMPLETED
          if (emergency.status == 'CLOSED' || emergency.status == 'COMPLETED') {
            tempHistory.add(emergency);
          } else {
            tempOngoing.add(emergency);
          }
        } catch (e) {
          debugPrint("Sync Parse Error: $e");
        }
      }

      /// 📊 UPDATE ONLY IF CHANGES DETECTED
      bool hasChanges =
          ongoingCases.length != tempOngoing.length ||
          historyCases.length != tempHistory.length;

      if (hasChanges) {
        ongoingCases.value = tempOngoing;
        historyCases.value = tempHistory;
        _saveCasesToCache(tempOngoing, tempHistory);
        debugPrint(
          "✅ Periodic Sync: ${tempOngoing.length} ongoing, ${tempHistory.length} history",
        );
      }
    } catch (e) {
      debugPrint("Periodic sync error: $e");
    }
  }
}
