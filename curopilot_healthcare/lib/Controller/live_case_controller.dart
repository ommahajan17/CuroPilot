import 'dart:async';
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:http/http.dart' as http;
import 'package:permission_handler/permission_handler.dart';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';

import '../Services/database_service.dart';
import '../View/live_active_case_view.dart';
import '../widgets/global_pip_widget.dart';

class LiveCaseController extends GetxController {
  final String caseId;
  final String hospitalName;
  final double destinationLat;
  final double destinationLng;

  LiveCaseController({
    required this.caseId,
    required this.hospitalName,
    required this.destinationLat,
    required this.destinationLng,
  });

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final DatabaseService dbService = Get.find<DatabaseService>();
  var isScreenReady = false.obs;

  final MapController mapController = MapController();
  var currentPos = const LatLng(0.0, 0.0).obs;
  var currentBearing = 0.0.obs;
  var routePoints = <LatLng>[].obs;

  StreamSubscription<Position>? _gpsStream;
  StreamSubscription? _hospitalStatusSub;
  Timer? _etaUpdateTimer;
  Timer? _reconnectTimer;
  int _reconnectAttempts = 0;
  var etaText = "Calculating...".obs;
  var distanceText = "-- km".obs;
  var isNavigating = false.obs;
  DateTime _lastFirebaseSync = DateTime.now().subtract(
    const Duration(seconds: 15),
  );

  late RtcEngine agoraEngine;
  var isVideoActive = false.obs;
  var isCameraInitialized = false.obs;
  var isMicMuted = false.obs;
  var isVideoMuted = false.obs;
  var isTorchOn = false.obs;
  var isFrontCamera = true.obs;

  var remoteUid = 0.obs;

  var hospitalAccepted = false.obs;
  var videoState = "CONNECTING...".obs;
  var isClosingCase = false.obs;

  var isMapFullscreen = true.obs;
  var isGlobalPiPMode = false.obs;
  OverlayEntry? _pipOverlay;

  void toggleViews() {
    isMapFullscreen.value = !isMapFullscreen.value;
  }

  void minimizeToPiP() {
    if (isGlobalPiPMode.value || _pipOverlay != null) return;

    isGlobalPiPMode.value = true;
    _pipOverlay = OverlayEntry(
      builder: (context) => GlobalPiPWidget(controller: this),
    );
    Overlay.of(Get.overlayContext!).insert(_pipOverlay!);
    Get.back();
  }

  void maximizeFromPiP() {
    if (!isGlobalPiPMode.value) return;

    _pipOverlay?.remove();
    _pipOverlay = null;
    isGlobalPiPMode.value = false;

    Get.to(
      () => LiveActiveCaseView(
        caseId: caseId,
        hospitalName: hospitalName,
        destLat: destinationLat,
        destLng: destinationLng,
      ),
      transition: Transition.fadeIn,
    );
  }

  @override
  void onInit() {
    super.onInit();
    _staggeredInitialization();
  }

  Future<void> _staggeredInitialization() async {
    await Future.delayed(const Duration(milliseconds: 100));
    isScreenReady.value = true;
    _listenToHospitalStatus();

    try {
      Position initialPos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      currentPos.value = LatLng(initialPos.latitude, initialPos.longitude);
      await _fetchRouteFromORS();
    } catch (e) {
      debugPrint("Location Error: $e");
    }

    await Future.delayed(const Duration(milliseconds: 400));
    await setupAgoraVideoCall();
  }

  void _listenToHospitalStatus() {
    // ✅ Cancel previous subscription if exists
    _hospitalStatusSub?.cancel();

    /// 🔥 CRITICAL: Real-time listener for instant status updates
    /// This detects when hospital closes case from web side
    _hospitalStatusSub = _firestore
        .collection('emergencies')
        .doc(caseId)
        .snapshots()
        .listen(
          (doc) {
            try {
              if (!doc.exists) return;
              final status = doc.data()?['status'] as String? ?? '';
              final closedAt = doc.data()?['closedAt'];

              debugPrint(
                "🔔 Hospital Status Update: $status (Timestamp: $closedAt)",
              );

              if (status == "ACCEPTED") {
                hospitalAccepted.value = true;
                videoState.value = "HOSPITAL CONNECTED";
                debugPrint("✅ Hospital accepted case");
              } else if (status == "CLOSED" || status == "COMPLETED") {
                /// 🔥 CRITICAL: Immediate action when hospital closes or completes case
                if (!isClosingCase.value) {
                  debugPrint(
                    "⚠️ Hospital closed case remotely (Status: $status) - initiating cleanup",
                  );
                  _handleHospitalClosedRemotely();
                }
              } else if (status == "TRANSFERRED") {
                debugPrint("🏥 Case transferred to hospital");
                hospitalAccepted.value = true;
                videoState.value = "CASE TRANSFERRED";
              } else {
                hospitalAccepted.value = false;
                if (!isClosingCase.value) {
                  videoState.value = "WAITING FOR HOSPITAL";
                }
              }
            } catch (e) {
              debugPrint('Error processing hospital status: $e');
            }
          },
          onError: (error) {
            debugPrint('Hospital status stream error: $error');
          },
        );
  }

  void _handleHospitalClosedRemotely() {
    /// 🔥 CRITICAL: Prevent duplicate closures
    if (isClosingCase.value) return;

    isClosingCase.value = true;
    videoState.value = "CASE CLOSED";

    debugPrint("🚨 Case closure initiated from hospital side");

    _reconnectTimer?.cancel();
    _gpsStream?.cancel();
    _etaUpdateTimer?.cancel();

    _showCaseClosedSnack();
    _closeLiveSession();
  }

  void _showCaseClosedSnack() {
    Get.snackbar(
      'case_closed'.tr,
      'hospital_closed_case_message'.tr,
      backgroundColor: Colors.green.shade800,
      colorText: Colors.white,
      snackPosition: SnackPosition.TOP,
      duration: const Duration(seconds: 4),
    );
  }

  Future<void> _closeLiveSession() async {
    _pipOverlay?.remove();
    _pipOverlay = null;
    isGlobalPiPMode.value = false;

    await _disposeAgoraEngine();
    Get.until((route) => route.isFirst);
    Get.delete<LiveCaseController>(force: true);
  }

  Future<void> _disposeAgoraEngine() async {
    try {
      await agoraEngine.leaveChannel();
      await agoraEngine.release();
    } catch (e) {
      debugPrint('Agora dispose failed: $e');
    }
  }

  Future<void> _fetchRouteFromORS() async {
    /// ✅ VALIDATE COORDINATES BEFORE MAKING REQUEST
    if (currentPos.value.latitude == 0.0) {
      return;
    }
    if (destinationLat == 0.0 || destinationLng == 0.0) {
      debugPrint(
        "⚠️ Destination coordinates not set: $destinationLat, $destinationLng",
      );
      distanceText.value = "-- km";
      etaText.value = "No location";
      return;
    }
    if (isClosingCase.value) return;

    String orsKey = dotenv.env['ORS_API_KEY'] ?? '';
    if (orsKey.isEmpty) {
      distanceText.value = "-- km";
      etaText.value = "Config error";
      return;
    }

    final url =
        'https://api.openrouteservice.org/v2/directions/driving-car?api_key=$orsKey&start=${currentPos.value.longitude},${currentPos.value.latitude}&end=$destinationLng,$destinationLat';

    try {
      /// 🔥 CRITICAL: Add timeout to prevent hanging indefinitely
      final response = await http
          .get(Uri.parse(url))
          .timeout(
            const Duration(seconds: 15),
            onTimeout: () {
              throw TimeoutException(
                'Route fetch timeout',
                const Duration(seconds: 15),
              );
            },
          );

      if (response.statusCode == 200) {
        try {
          final data = jsonDecode(response.body);
          if (data['features'] == null || data['features'].isEmpty) {
            throw Exception('No route found');
          }

          final summary = data['features'][0]['properties']['summary'];

          double distKm = summary['distance'] / 1000;
          int durationMins = (summary['duration'] / 60).round();

          distanceText.value = "${distKm.toStringAsFixed(1)} km";
          etaText.value = "$durationMins min";

          final coords = data['features'][0]['geometry']['coordinates'];
          List<LatLng> points = [];
          for (var c in coords) {
            points.add(LatLng(c[1], c[0]));
          }
          routePoints.value = points;
        } catch (parseError) {
          debugPrint('❌ ORS response parse error: $parseError');
          distanceText.value = "-- km";
          etaText.value = "Parse error";
        }
      } else if (response.statusCode == 400) {
        /// 🔥 HANDLE 400 ERROR: Likely invalid coordinates
        debugPrint(
          "❌ ORS API 400 error: Invalid route parameters. Check coordinates.",
        );
        distanceText.value = "-- km";
        etaText.value = "Route error";
      } else {
        debugPrint('❌ ORS API error: ${response.statusCode}');
        distanceText.value = "-- km";
        etaText.value = "API error";
      }
    } on TimeoutException catch (_) {
      debugPrint('⏱️ Route fetch timeout - will retry on next update');
      distanceText.value = "-- km";
      etaText.value = "Timeout";
    } catch (e) {
      debugPrint('❌ Route fetch error: $e');
      distanceText.value = "-- km";
      etaText.value = "Network error";
    }
  }

  void startNavigation() {
    isNavigating.value = true;
    mapController.move(currentPos.value, 17.5);

    _gpsStream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.bestForNavigation,
        distanceFilter: 2,
      ),
    ).listen((Position pos) {
      currentBearing.value = Geolocator.bearingBetween(
        currentPos.value.latitude,
        currentPos.value.longitude,
        pos.latitude,
        pos.longitude,
      );

      currentPos.value = LatLng(pos.latitude, pos.longitude);
      mapController.move(currentPos.value, 17.5);

      if (DateTime.now().difference(_lastFirebaseSync).inSeconds > 5) {
        _lastFirebaseSync = DateTime.now();
        _firestore
            .collection('emergencies')
            .doc(caseId)
            .update({'liveLat': pos.latitude, 'liveLng': pos.longitude})
            .catchError((_) {});
      }
    });

    _etaUpdateTimer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => _fetchRouteFromORS(),
    );
  }

  Future<void> setupAgoraVideoCall() async {
    try {
      String appId = dotenv.env['AGORA_APP_ID'] ?? '';
      await [Permission.camera, Permission.microphone].request();
      agoraEngine = createAgoraRtcEngine();
      await agoraEngine.initialize(RtcEngineContext(appId: appId));

      agoraEngine.registerEventHandler(
        RtcEngineEventHandler(
          onJoinChannelSuccess: (c, e) {
            isCameraInitialized.value = true;
            isVideoActive.value = true;
            videoState.value = "READY";
          },
          onUserJoined: (connection, remoteUidParam, elapsed) {
            remoteUid.value = remoteUidParam;
            _reconnectAttempts = 0;
            _reconnectTimer?.cancel();
            videoState.value = "HOSPITAL CONNECTED";
          },
          onUserOffline: (connection, remoteUidParam, reason) {
            remoteUid.value = 0;
            videoState.value = "HOSPITAL DISCONNECTED";
            _scheduleReconnect();
          },
        ),
      );

      await agoraEngine.setClientRole(
        role: ClientRoleType.clientRoleBroadcaster,
      );
      await agoraEngine.enableVideo();
      await agoraEngine.startPreview();
      await _joinAgoraChannel();
    } catch (e) {
      videoState.value = "CONNECTION FAILED";
      debugPrint('Agora initialization failed: $e');
    }
  }

  Future<void> _joinAgoraChannel() async {
    await agoraEngine.joinChannel(
      token: '',
      channelId: caseId,
      uid: 0,
      options: const ChannelMediaOptions(
        channelProfile: ChannelProfileType.channelProfileCommunication,
        clientRoleType: ClientRoleType.clientRoleBroadcaster,
      ),
    );
  }

  void _scheduleReconnect() {
    _reconnectTimer?.cancel();
    if (isClosingCase.value || !hospitalAccepted.value) return;

    _reconnectAttempts += 1;
    if (_reconnectAttempts > 2) {
      videoState.value = "VIDEO UNAVAILABLE";
      return;
    }

    _reconnectTimer = Timer(const Duration(seconds: 5), () async {
      if (isClosingCase.value ||
          !hospitalAccepted.value ||
          remoteUid.value != 0)
        return;
      videoState.value = "RECONNECTING...";
      try {
        await agoraEngine.leaveChannel();
        await _joinAgoraChannel();
      } catch (e) {
        debugPrint('Agora reconnect failed: $e');
        videoState.value = "RECONNECT FAILED";
      }
    });
  }

  Future<void> toggleCameraLens() async {
    await agoraEngine.switchCamera();
    isFrontCamera.value = !isFrontCamera.value;
  }

  Future<void> toggleMic() async {
    isMicMuted.value = !isMicMuted.value;
    await agoraEngine.muteLocalAudioStream(isMicMuted.value);
  }

  Future<void> toggleVideoFeed() async {
    isVideoMuted.value = !isVideoMuted.value;
    await agoraEngine.muteLocalVideoStream(isVideoMuted.value);
  }

  Future<void> toggleTorch() async {
    isTorchOn.value = !isTorchOn.value;
    await agoraEngine.setCameraTorchOn(isTorchOn.value);
  }

  Future<void> completeHandover() async {
    /// 🔥 CRITICAL: Prevent duplicate closures
    if (isClosingCase.value) return;

    isClosingCase.value = true;
    try {
      /// ✅ Update both Firestore AND local database atomically
      /// Set to COMPLETED when paramedic confirms handover
      await Future.wait([
        _firestore.collection('emergencies').doc(caseId).update({
          'status': 'COMPLETED',
          'closedAt': FieldValue.serverTimestamp(),
        }),
        dbService.updateEmergencyStatus(caseId, 'CLOSED'),
      ]);

      debugPrint("✅ Case closed successfully: $caseId");

      _pipOverlay?.remove();
      _pipOverlay = null;
      isGlobalPiPMode.value = false;

      Get.until((route) => route.isFirst);

      // 🔥 CHANGED TO TOP
      Get.snackbar(
        'case_closed'.tr,
        'patient_handover_success'.tr,
        backgroundColor: Colors.green.shade800,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );

      Get.delete<LiveCaseController>(force: true);
    } catch (e) {
      isClosingCase.value = false;
      debugPrint("Handover Error: $e");
      Get.snackbar(
        'error'.tr,
        'failed_to_close_case'.tr,
        backgroundColor: Colors.red.shade800,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
    }
  }

  @override
  void onClose() {
    _pipOverlay?.remove();
    _pipOverlay = null;

    // ✅ Cancel all timers and streams
    _etaUpdateTimer?.cancel();
    _gpsStream?.cancel();
    _reconnectTimer?.cancel();
    _hospitalStatusSub?.cancel();

    // ✅ Cleanup Agora engine
    try {
      agoraEngine.leaveChannel();
      agoraEngine.release();
    } catch (e) {
      debugPrint('Agora cleanup error: $e');
    }
    super.onClose();
  }
}
