import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import '../Controller/live_case_controller.dart';

class GlobalPiPWidget extends StatefulWidget {
  final LiveCaseController controller;
  const GlobalPiPWidget({super.key, required this.controller});

  @override
  State<GlobalPiPWidget> createState() => _GlobalPiPWidgetState();
}

class _GlobalPiPWidgetState extends State<GlobalPiPWidget> {
  Offset position = const Offset(20, 60);

  // Uses the same dual-rendering logic so it doesn't go black
  Widget _buildPiPVideo() {
    if (!widget.controller.isCameraInitialized.value) {
      return const Center(child: CircularProgressIndicator(color: Colors.white));
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        if (widget.controller.remoteUid.value != 0)
          AgoraVideoView(
            controller: VideoViewController.remote(
              rtcEngine: widget.controller.agoraEngine,
              canvas: VideoCanvas(uid: widget.controller.remoteUid.value),
              connection: RtcConnection(channelId: widget.controller.caseId),
            ),
          )
        else if (!widget.controller.isVideoMuted.value)
          AgoraVideoView(
            controller: VideoViewController(
              rtcEngine: widget.controller.agoraEngine,
              canvas: const VideoCanvas(uid: 0),
            ),
          )
        else
          const Center(child: Icon(Icons.videocam_off, color: Colors.white54, size: 30)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: position.dx,
      top: position.dy,
      child: GestureDetector(
        onPanUpdate: (details) {
          setState(() {
            position += details.delta;
          });
        },
        onTap: () {
          widget.controller.maximizeFromPiP();
        },
        child: Material(
          color: Colors.transparent,
          elevation: 12,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            width: 115, // 🔥 Perfect Rectangle Width
            height: 175, // 🔥 Perfect Rectangle Height
            decoration: BoxDecoration(
              color: Colors.black87,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.blueAccent, width: 2.5),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 15, offset: const Offset(0, 8)),
              ],
            ),
            child: Stack(
              children: [
                // 1. Two-Way Video Feed
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(13),
                    child: Obx(() => _buildPiPVideo()),
                  ),
                ),
                
                // 2. Live Indicator Badge
                Positioned(
                  top: 8, right: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                    child: const Icon(Icons.circle, color: Colors.white, size: 8),
                  ),
                ),

                // 3. Mini ETA Bar
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.7),
                      borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(13), bottomRight: Radius.circular(13)),
                    ),
                    child: Obx(() => Text(
                      "ETA: ${widget.controller.etaText.value}",
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                    )),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}