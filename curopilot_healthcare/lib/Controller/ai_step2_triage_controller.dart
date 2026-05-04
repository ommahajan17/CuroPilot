import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

import '../Model/emergency_model.dart';
import '../Services/ai_service.dart';
import '../Services/database_service.dart';
import '../View/live_active_case_view.dart';
import 'emergency_controller.dart';
import 'notification_controller.dart';
import 'home_controller.dart';

class AiTriageController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final box = GetStorage(); // 🔐 For accessing cached user data

  late final EmergencyController intakeData;
  late final DatabaseService dbService;
  late final HomeController homeCtrl;

  @override
  void onInit() {
    super.onInit();
    // ✅ Safely get dependencies with null checks
    if (!Get.isRegistered<EmergencyController>()) {
      debugPrint("⚠️ Warning: EmergencyController not registered");
    } else {
      intakeData = Get.find<EmergencyController>();
    }

    if (!Get.isRegistered<DatabaseService>()) {
      debugPrint("⚠️ Warning: DatabaseService not registered");
    } else {
      dbService = Get.find<DatabaseService>();
    }

    if (!Get.isRegistered<HomeController>()) {
      debugPrint("⚠️ Warning: HomeController not registered");
    } else {
      homeCtrl = Get.find<HomeController>();
    }

    _requestLocationAndRun();
  }

  var isAnalyzing = true.obs;
  var isDispatching = false.obs;
  var triageData = {}.obs;

  var allRankedHospitals = <Map<String, dynamic>>[].obs;
  var visibleHospitalsCount = 4.obs;
  var selectedHospitalId = "".obs;
  var analyzingSteps = <bool>[false, false, false].obs;
  var isUpdatingReasoning = false.obs;

  Future<void> _requestLocationAndRun() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    runDynamicAiTriage();
  }

  Future<void> runDynamicAiTriage() async {
    isAnalyzing.value = true;
    analyzingSteps.value = [false, false, false];

    await Future.delayed(const Duration(milliseconds: 400));
    analyzingSteps[0] = true;

    await Future.wait([_fetchAiRecommendation(), _rankHospitalsDynamically()]);

    analyzingSteps[1] = true;
    analyzingSteps[2] = true;
    await Future.delayed(const Duration(milliseconds: 600));
    isAnalyzing.value = false;
  }

  Future<void> _fetchAiRecommendation() async {
    try {
      Map<String, dynamic> aiPayload = {
        'accidentType': intakeData.accidentType.value,
        'injuryArea': intakeData.injuryArea.value,
        'symptoms': intakeData.symptoms.value,
        'consciousness': intakeData.consciousness.value,
        'pulse':
            intakeData.pulseController.text.isEmpty
                ? "N/A"
                : intakeData.pulseController.text,
        'bp':
            intakeData.bpController.text.isEmpty
                ? "N/A"
                : intakeData.bpController.text,
        'spo2':
            intakeData.spo2Controller.text.isEmpty
                ? "N/A"
                : intakeData.spo2Controller.text,
      };
      triageData.value = await AiService.analyzePatientData(aiPayload);
    } catch (e) {
      debugPrint("AI Triage Error: $e");
      triageData.value = {
        'severityCode': 'YELLOW',
        'reasoning': ['Manual assessment required.'],
        'icuRequired': false,
      };
    }
  }

  Future<void> applyManualOverride(
    String newCode,
    bool newIcu,
    String newDept,
  ) async {
    isUpdatingReasoning.value = true;

    triageData.update('severityCode', (_) => newCode, ifAbsent: () => newCode);
    triageData.update(
      'severityLabel',
      (_) =>
          newCode == "RED"
              ? "CRITICAL CONDITION"
              : (newCode == "YELLOW"
                  ? "SERIOUS CONDITION"
                  : "STABLE CONDITION"),
      ifAbsent: () => "MANUAL OVERRIDE",
    );
    triageData.update('icuRequired', (_) => newIcu, ifAbsent: () => newIcu);
    triageData.update(
      'recommendedDepartment',
      (_) => newDept,
      ifAbsent: () => newDept,
    );
    triageData.refresh();

    try {
      Map<String, dynamic> originalData = {
        'accidentType': intakeData.accidentType.value,
        'injuryArea': intakeData.injuryArea.value,
        'symptoms': intakeData.symptoms.value,
      };

      List<String> newReasoning = await AiService.justifyManualOverride(
        originalData: originalData,
        newLevel: newCode,
        newIcu: newIcu,
        newDept: newDept,
      );

      triageData.update(
        'reasoning',
        (_) => newReasoning,
        ifAbsent: () => newReasoning,
      );
    } catch (e) {
      debugPrint("AI Override Justification Error: $e");
    } finally {
      isUpdatingReasoning.value = false;
      triageData.refresh();
    }
  }

  Future<void> _rankHospitalsDynamically() async {
    String baseHospitalId = homeCtrl.hospitalId.value;

    List<Map<String, dynamic>> ecosystemHospitals = [];
    List<Map<String, dynamic>> externalHospitals = [];
    List<Map<String, dynamic>> finalRanking = [];

    try {
      Position currentPos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      final snapshot =
          await _firestore
              .collection('hospitals')
              .where('status', isEqualTo: 'active')
              .get();

      for (var doc in snapshot.docs) {
        var data = doc.data();
        data['id'] = doc.id;

        double lat = (data['lat'] ?? currentPos.latitude).toDouble();
        double lng = (data['lng'] ?? currentPos.longitude).toDouble();
        double distKm =
            Geolocator.distanceBetween(
              currentPos.latitude,
              currentPos.longitude,
              lat,
              lng,
            ) /
            1000;

        data['distance'] = distKm;
        data['eta'] = (distKm * 1.8).round();
        data['lat'] = lat;
        data['lng'] = lng;
        data['isBase'] = data['id'] == baseHospitalId;

        ecosystemHospitals.add(data);
      }

      var baseHospital = ecosystemHospitals.firstWhereOrNull(
        (h) => h['isBase'] == true,
      );
      if (baseHospital != null) {
        ecosystemHospitals.removeWhere((h) => h['id'] == baseHospital['id']);
      }

      ecosystemHospitals.sort((a, b) => a['distance'].compareTo(b['distance']));

      final String mapsKey = dotenv.env['MAPS_API_KEY'] ?? '';
      if (mapsKey.isNotEmpty) {
        final placesUrl =
            'https://maps.googleapis.com/maps/api/place/nearbysearch/json?location=${currentPos.latitude},${currentPos.longitude}&radius=15000&type=hospital&key=$mapsKey';
        final placesRes = await http.get(Uri.parse(placesUrl));

        if (placesRes.statusCode == 200) {
          final placesData = jsonDecode(placesRes.body);
          var results = placesData['results'] as List;

          for (var place in results) {
            double hLat = place['geometry']['location']['lat'];
            double hLng = place['geometry']['location']['lng'];
            double distKm =
                Geolocator.distanceBetween(
                  currentPos.latitude,
                  currentPos.longitude,
                  hLat,
                  hLng,
                ) /
                1000;

            externalHospitals.add({
              'id': place['place_id'],
              'name': place['name'],
              'address': place['vicinity'],
              'distance': distKm,
              'eta': (distKm * 1.8).round(),
              'isBase': false,
              'isExternal': true,
              'lat': hLat,
              'lng': hLng,
            });
          }
          externalHospitals.sort(
            (a, b) => a['distance'].compareTo(b['distance']),
          );
        }
      }

      if (baseHospital != null) finalRanking.add(baseHospital);
      finalRanking.addAll(ecosystemHospitals);
      finalRanking.addAll(externalHospitals);

      allRankedHospitals.value = finalRanking;

      if (finalRanking.isNotEmpty) {
        selectedHospitalId.value = finalRanking.first['id'];
      }
    } catch (e) {
      debugPrint("Routing Engine Error: $e");
    }
  }

  void loadMoreHospitals() {
    if (visibleHospitalsCount.value < allRankedHospitals.length) {
      visibleHospitalsCount.value += 2;
    }
  }

  void selectHospital(String id) {
    selectedHospitalId.value = id;
  }

  Future<void> confirmAndDispatch() async {
    /// 🔐 PRODUCTION VALIDATION: Must be assigned to ambulance
    if (homeCtrl.ambulanceId.value.isEmpty) {
      Get.snackbar(
        'rig_unassigned'.tr,
        'rig_unassigned_message'.tr,
        backgroundColor: Colors.red.shade900,
        colorText: Colors.white,
        icon: const Icon(Icons.error_outline, color: Colors.white),
        snackPosition: SnackPosition.TOP,
      );
      return;
    }

    if (selectedHospitalId.value.isEmpty || allRankedHospitals.isEmpty) {
      Get.snackbar(
        "Selection Required",
        "Please wait for hospital list to load or select a destination.",
        backgroundColor: Colors.orange.shade800,
        colorText: Colors.white,
      );
      return;
    }

    isDispatching.value = true;

    try {
      // ✅ STEP 1: Validate hospital selection
      var selectedHospital = allRankedHospitals.firstWhere(
        (h) => h['id'] == selectedHospitalId.value,
      );
      String hospName = selectedHospital['name'] ?? "Hospital";
      String hospInit = hospName.isNotEmpty ? hospName[0].toUpperCase() : "H";

      if (hospName.isEmpty) {
        throw Exception("Hospital name is empty");
      }

      // ✅ STEP 2: Validate ambulance ID
      String ambId = homeCtrl.ambulanceId.value;
      if (ambId.isEmpty) {
        throw Exception("Ambulance ID not assigned");
      }

      // ✅ STEP 3: Validate user is logged in
      final currentUserId = box.read('uid') as String?;
      if (currentUserId == null || currentUserId.isEmpty) {
        debugPrint("❌ User ID not found in local storage");
        throw Exception("User session expired. Please login again.");
      }
      debugPrint("✅ User ID verified: $currentUserId");

      // ✅ STEP 4: Validate intake data
      if (intakeData.accidentType.value.isEmpty) {
        throw Exception("Accident type not selected");
      }
      if (intakeData.injuryArea.value.isEmpty) {
        throw Exception("Injury area not selected");
      }
      if (intakeData.symptoms.value.isEmpty) {
        throw Exception("Symptoms not entered");
      }
      debugPrint("✅ Intake data validated");

      // ✅ STEP 5: Generate unique case ID
      String timeHash = DateTime.now().millisecondsSinceEpoch.toString();
      timeHash = timeHash.substring(timeHash.length - 6);
      String generatedCaseId = "$hospInit-$ambId-$timeHash";
      debugPrint("✅ Case ID generated: $generatedCaseId");

      // ✅ STEP 6: Prepare photo path
      String finalPhotoPath =
          intakeData.livePhotoPath.value.isEmpty
              ? "NO_PHOTO_PROVIDED"
              : intakeData.livePhotoPath.value;

      // ✅ STEP 7: Build emergency model
      EmergencyModel newEmergency = EmergencyModel(
        id: generatedCaseId,
        ambulanceId: ambId,
        hospitalId: selectedHospital['id'],
        assignedTo: currentUserId, // 🔐 ASSIGN TO CURRENT USER
        accidentType: intakeData.accidentType.value,
        injuryArea: intakeData.injuryArea.value,
        symptoms: intakeData.symptoms.value,
        consciousness: intakeData.consciousness.value,
        patientCondition: intakeData.patientCondition.value,
        pupilResponse: intakeData.pupilResponse.value,
        pulse: intakeData.pulseController.text.trim(),
        bp: intakeData.bpController.text.trim(),
        spo2: intakeData.spo2Controller.text.trim(),
        allergies: intakeData.allergiesValue.value,
        medications: intakeData.medicationsValue.value,
        medicalHistory: '',
        livePhotoUrl: finalPhotoPath,
        triageLevel: triageData['severityCode'] ?? 'YELLOW',
        triageReason:
            (triageData['reasoning'] != null)
                ? (triageData['reasoning'] as List).join(' | ')
                : "AI Processing Delayed",
        status: "REQUESTED",
        createdAt: DateTime.now(),
      );
      debugPrint("✅ Emergency model created successfully");

      // ✅ STEP 8: Save to local database + sync to Firebase
      await dbService.secureDispatch(newEmergency);
      debugPrint("✅ Case saved locally and syncing to Firebase");

      isDispatching.value = false;

      // ✅ STEP 9: Add notification
      if (Get.isRegistered<NotificationController>()) {
        Get.find<NotificationController>().addNotification(
          "Emergency Dispatched",
          "Case $generatedCaseId sent to $hospName.",
        );
      }

      // ✅ STEP 10: Clean up and navigate
      Get.delete<EmergencyController>();
      Get.until((route) => route.isFirst);

      Get.to(
        () => LiveActiveCaseView(
          caseId: generatedCaseId,
          hospitalName: hospName,
          destLat: selectedHospital['lat'] ?? 0.0,
          destLng: selectedHospital['lng'] ?? 0.0,
        ),
      );
    } on FormatException catch (e) {
      isDispatching.value = false;
      debugPrint("❌ Format Error: $e");
      Get.snackbar(
        "Invalid Data Format",
        "Please check your input data and try again.",
        backgroundColor: Colors.orange.shade800,
        colorText: Colors.white,
      );
    } on FirebaseException catch (e) {
      isDispatching.value = false;
      debugPrint("❌ Firebase Error: ${e.code} - ${e.message}");

      // Only show offline for actual network/connection errors
      if (e.code == 'network-error' || e.code == 'unavailable') {
        Get.snackbar(
          "Network Sync Error",
          "Unable to connect to hospital. Case saved locally and will sync when connected.",
          backgroundColor: Colors.red.shade800,
          colorText: Colors.white,
          duration: const Duration(seconds: 5),
        );
      } else {
        Get.snackbar(
          "Firebase Error",
          "Error: ${e.message}",
          backgroundColor: Colors.red.shade800,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      isDispatching.value = false;
      debugPrint("❌ Dispatch Error: $e");
      Get.snackbar(
        "Dispatch Failed",
        e.toString(),
        backgroundColor: Colors.red.shade800,
        colorText: Colors.white,
        duration: const Duration(seconds: 5),
      );
    }
  }
}
