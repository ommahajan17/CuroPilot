import 'package:curopilot_healthcare/utils/smooth_ambulance_marker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import '../Controller/live_case_controller.dart';

class LiveActiveCaseView extends StatefulWidget {
  final String caseId;
  final String hospitalName;
  final double destLat;
  final double destLng;

  const LiveActiveCaseView({
    super.key,
    required this.caseId,
    required this.hospitalName,
    required this.destLat,
    required this.destLng,
  });

  @override
  State<LiveActiveCaseView> createState() => _LiveActiveCaseViewState();
}

class _LiveActiveCaseViewState extends State<LiveActiveCaseView> with TickerProviderStateMixin {
  late LiveCaseController controller;
  late final AnimationController _animController;

  @override
  void initState() {
    super.initState();
    controller = Get.put(LiveCaseController(
      caseId: widget.caseId,
      hospitalName: widget.hospitalName,
      destinationLat: widget.destLat,
      destinationLng: widget.destLng,
    ), permanent: true);

    _animController = AnimationController(vsync: this, duration: const Duration(seconds: 2));

    ever(controller.currentPos, (LatLng pos) {
      if (pos.latitude != 0.0 && !_animController.isAnimating && !_animController.isCompleted) {
        _triggerCinematicPan(pos);
      }
    });
  }

  void _triggerCinematicPan(LatLng currentLoc) {
    final latTween = Tween<double>(begin: widget.destLat, end: currentLoc.latitude);
    final lngTween = Tween<double>(begin: widget.destLng, end: currentLoc.longitude);
    final zoomTween = Tween<double>(begin: 14.0, end: 17.5);

    var animation = CurvedAnimation(parent: _animController, curve: Curves.easeInOutCubic);
    _animController.addListener(() {
      controller.mapController.move(
        LatLng(latTween.evaluate(animation), lngTween.evaluate(animation)),
        zoomTween.evaluate(animation),
      );
    });
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  // 🔥 TWO-WAY VIDEO RENDERER
  Widget _buildVideoFeed(bool isMapFull) {
    if (!controller.isCameraInitialized.value) {
      return const Center(child: CircularProgressIndicator(color: Colors.white));
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        // 1. MAIN BACKGROUND VIDEO
        if (controller.remoteUid.value != 0)
          // Remote hospital is connected, show them full screen
          AgoraVideoView(
            controller: VideoViewController.remote(
              rtcEngine: controller.agoraEngine,
              canvas: VideoCanvas(uid: controller.remoteUid.value),
              connection: RtcConnection(channelId: controller.caseId),
            ),
          )
        else if (!controller.isVideoMuted.value)
          // No remote user yet, show local camera
          AgoraVideoView(
            controller: VideoViewController(
              rtcEngine: controller.agoraEngine,
              canvas: const VideoCanvas(uid: 0),
            ),
          )
        else
          const Center(child: Icon(Icons.videocam_off, color: Colors.white54, size: 40)),

        // 2. LOCAL PICTURE-IN-PICTURE (Only if hospital is connected AND video is fullscreen)
        if (controller.remoteUid.value != 0 && !controller.isVideoMuted.value && !isMapFull)
          Positioned(
            bottom: 15,
            right: 15,
            width: 90, // Sleek vertical rectangle
            height: 130,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.white, width: 1.5),
                  boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 10)],
                ),
                child: AgoraVideoView(
                  controller: VideoViewController(
                    rtcEngine: controller.agoraEngine,
                    canvas: const VideoCanvas(uid: 0),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    final contentHeight = screenHeight * 0.75; 

    // Perfect portrait rectangle dimensions
    const double pipWidth = 115.0; 
    const double pipHeight = 175.0; 

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (!didPop) controller.minimizeToPiP();
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Obx(() {
          if (!controller.isScreenReady.value) {
            return const Center(child: CircularProgressIndicator(color: Colors.blueAccent));
          }

          bool isMapFull = controller.isMapFullscreen.value;

          final mapLayer = AnimatedPositioned(
            key: const ValueKey('map_layer'),
            duration: const Duration(milliseconds: 650),
            curve: Curves.easeInOutCubic,
            top: isMapFull ? 0 : 50,
            right: isMapFull ? 0 : 15,
            width: isMapFull ? screenWidth : pipWidth,
            height: isMapFull ? contentHeight : pipHeight,
            child: GestureDetector(
              onTap: !isMapFull ? controller.toggleViews : null,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 650),
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(isMapFull ? 0 : 16),
                  border: !isMapFull ? Border.all(color: Colors.white, width: 2.5) : null,
                  boxShadow: !isMapFull ? [const BoxShadow(color: Colors.black54, blurRadius: 15, offset: Offset(0, 5))] : [],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(isMapFull ? 0 : 14),
                  child: IgnorePointer(
                    ignoring: !isMapFull, 
                    child: FlutterMap(
                      mapController: controller.mapController,
                      options: MapOptions(
                        initialCenter: LatLng(widget.destLat, widget.destLng),
                        initialZoom: 15.0,
                      ),
                      children: [
                        TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png', userAgentPackageName: 'com.curopilot.app'),
                        if (controller.routePoints.length > 1)
                          PolylineLayer(polylines: [Polyline(points: controller.routePoints.toList(), color: Colors.blueAccent, strokeWidth: 5.0)]),
                        MarkerLayer(
                          markers: [
                            Marker(point: LatLng(widget.destLat, widget.destLng), width: 50, height: 50, child: const Icon(Icons.location_on, color: Colors.red, size: 50)),
                            if (controller.currentPos.value.latitude != 0.0)
                              Marker(point: controller.currentPos.value, width: 45, height: 45, child: SmoothAmbulanceMarker(position: controller.currentPos.value, bearing: controller.currentBearing.value)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );

          final videoLayer = AnimatedPositioned(
            key: const ValueKey('video_layer'),
            duration: const Duration(milliseconds: 650),
            curve: Curves.easeInOutCubic,
            top: !isMapFull ? 0 : 50,
            right: !isMapFull ? 0 : 15,
            width: !isMapFull ? screenWidth : pipWidth,
            height: !isMapFull ? contentHeight : pipHeight,
            child: GestureDetector(
              onTap: isMapFull ? controller.toggleViews : null,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 650),
                decoration: BoxDecoration(
                  color: Colors.grey[900],
                  borderRadius: BorderRadius.circular(!isMapFull ? 0 : 16),
                  border: isMapFull ? Border.all(color: Colors.white, width: 2.5) : null,
                  boxShadow: isMapFull ? [const BoxShadow(color: Colors.black54, blurRadius: 15, offset: Offset(0, 5))] : [],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(!isMapFull ? 0 : 14),
                  child: _buildVideoFeed(isMapFull),
                ),
              ),
            ),
          );

          return Stack(
            children: [
              ...isMapFull ? [mapLayer, videoLayer] : [videoLayer, mapLayer],

              Positioned(
                top: 45,
                left: 15,
                child: Container(
                  decoration: const BoxDecoration(color: Colors.black45, shape: BoxShape.circle),
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
                    onPressed: () => controller.minimizeToPiP(), 
                  ),
                ),
              ),

              Align(
                alignment: Alignment.bottomCenter,
                child: Container(
                  height: screenHeight * 0.28,
                  width: screenWidth,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(topLeft: Radius.circular(30), topRight: Radius.circular(30)),
                    boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 20, offset: Offset(0, -5))],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _buildPremiumCircleBtn(icon: controller.isMicMuted.value ? Icons.mic_off : Icons.mic, color: controller.isMicMuted.value ? Colors.red : Colors.grey.shade200, iconColor: controller.isMicMuted.value ? Colors.white : Colors.black87, onTap: controller.toggleMic),
                            _buildPremiumCircleBtn(icon: controller.isVideoMuted.value ? Icons.videocam_off : Icons.videocam, color: controller.isVideoMuted.value ? Colors.red : Colors.grey.shade200, iconColor: controller.isVideoMuted.value ? Colors.white : Colors.black87, onTap: controller.toggleVideoFeed),
                            _buildPremiumCircleBtn(icon: Icons.flip_camera_ios, color: Colors.grey.shade200, iconColor: Colors.black87, onTap: controller.toggleCameraLens),
                            _buildPremiumCircleBtn(icon: controller.isTorchOn.value ? Icons.flash_on : Icons.flash_off, color: controller.isTorchOn.value ? Colors.amber : Colors.grey.shade200, iconColor: controller.isTorchOn.value ? Colors.white : Colors.black87, onTap: controller.toggleTorch),
                          ],
                        ),
                        const SizedBox(height: 15),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(widget.hospitalName, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                Text('status_label'.trParams({'status': controller.videoState.value}), maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                              ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(10)),
                              child: Column(
                                children: [
                                  Text(controller.etaText.value, style: const TextStyle(fontWeight: FontWeight.w900, color: Colors.blue, fontSize: 16)),
                                  Text(controller.distanceText.value, style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.blueGrey, fontSize: 12)),
                                ],
                              ),
                            )
                          ],
                        ),
                        const SizedBox(height: 15),
                        SizedBox(
                          width: double.infinity,
                          height: 55,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(backgroundColor: controller.isNavigating.value ? Colors.green : Colors.blueAccent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)), elevation: 0),
                            onPressed: controller.isNavigating.value ? controller.completeHandover : controller.startNavigation,
                            child: Text(controller.isNavigating.value ? 'confirm_handover'.tr : 'start_navigation'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                          ),
                        )
                      ],
                    ),
                  ),
                ),
              ),
              
              if (isMapFull && controller.isNavigating.value)
                 Positioned(
                   bottom: screenHeight * 0.30, right: 20,
                   child: FloatingActionButton(mini: true, backgroundColor: Colors.white, onPressed: () => controller.mapController.move(controller.currentPos.value, 17.5), child: const Icon(Icons.my_location, color: Colors.blue)),
                 )
            ],
          );
        }),
      ),
    );
  }

  Widget _buildPremiumCircleBtn({required IconData icon, required Color color, required Color iconColor, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(duration: const Duration(milliseconds: 200), width: 50, height: 50, decoration: BoxDecoration(color: color, shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))]), child: Icon(icon, color: iconColor, size: 24)),
    );
  }
}
