import 'package:curopilot_healthcare/Model/emergency_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';

import '../../Controller/home_controller.dart';
import '../../Controller/live_case_controller.dart';
import 'live_active_case_view.dart';
import 'case_details_view.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});
  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> with TickerProviderStateMixin {
  final controller = Get.put(HomeController());

  final Color primaryBlue = const Color(0xFF2E6FF3);
  final Color darkBlue = const Color(0xFF143B86);
  final Color emergencyRed = const Color(0xFFD32F2F);
  final Color bgGray = const Color(0xFFF4F6FB);

  late AnimationController _anim;
  late Animation<double> _fade;
  late AnimationController _blinkController;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fade = Tween(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _anim, curve: Curves.easeInOut));
    _anim.forward();

    _blinkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _anim.dispose();
    _blinkController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: bgGray,
      body: FadeTransition(
        opacity: _fade,
        child: Column(
          children: [
            // ==========================================
            // 🌟 TOP HEADER SECTION
            // ==========================================
            Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.bottomCenter,
              children: [
                Container(
                  height: size.height * 0.28,
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 32),
                  padding: const EdgeInsets.only(top: 55, left: 20, right: 20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [primaryBlue, darkBlue],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: const BorderRadius.vertical(
                      bottom: Radius.circular(30),
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 15,
                        offset: Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () => controller.goToProfile(),
                              child: Obx(
                                () => Container(
                                  constraints: const BoxConstraints(
                                    minHeight: 38,
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: Colors.white38,
                                      width: 1,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      CircleAvatar(
                                        radius: 12,
                                        backgroundColor: Colors.white24,
                                        backgroundImage:
                                            controller
                                                    .userProfileImage
                                                    .value
                                                    .isNotEmpty
                                                ? NetworkImage(
                                                  controller
                                                      .userProfileImage
                                                      .value,
                                                )
                                                : null,
                                        child:
                                            controller
                                                    .userProfileImage
                                                    .value
                                                    .isEmpty
                                                ? const Icon(
                                                  Icons.person,
                                                  color: Colors.white,
                                                  size: 16,
                                                )
                                                : null,
                                      ),
                                      const SizedBox(width: 8),
                                      Flexible(
                                        child: Text(
                                          controller.ambulanceId.value.isEmpty
                                              ? 'no_rig_role'.trParams({
                                                'role':
                                                    controller.userRole.value
                                                        .toUpperCase(),
                                              })
                                              : 'id_role'.trParams({
                                                'id':
                                                    controller
                                                        .ambulanceId
                                                        .value,
                                                'role':
                                                    controller.userRole.value
                                                        .toUpperCase(),
                                              }),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 11,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Obx(
                            () => Row(
                              children: [
                                _statusIcon(
                                  Icons.wifi,
                                  controller.isNetworkReady.value,
                                ),
                                _statusIcon(
                                  Icons.mic,
                                  controller.isMicReady.value,
                                ),
                                _statusIcon(
                                  Icons.camera_alt,
                                  controller.isCameraReady.value,
                                ),
                                _statusIcon(
                                  Icons.gps_fixed,
                                  controller.isGpsReady.value,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Lottie.asset(
                            'assets/lotties/ambulance.json',
                            height: 48,
                            fit: BoxFit.contain,
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'app_name'.tr,
                                style: TextStyle(
                                  fontSize: 36,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                  height: 1.1,
                                ),
                              ),
                              Text(
                                'real_time_coordination'.tr,
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.white70,
                                  letterSpacing: 1.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const Spacer(flex: 2),
                    ],
                  ),
                ),

                // ==========================================
                // 🚨 START EMERGENCY BUTTON
                // ==========================================
                Positioned(
                  bottom: 0,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 1.0, end: 1.04),
                    duration: const Duration(seconds: 1),
                    curve: Curves.easeInOutSine,
                    builder:
                        (context, scale, child) =>
                            Transform.scale(scale: scale, child: child),
                    child: GestureDetector(
                      onTap: () => controller.validateAndStartEmergency(),
                      child: Container(
                        height: 64,
                        width: size.width * 0.85,
                        decoration: BoxDecoration(
                          color: emergencyRed,
                          borderRadius: BorderRadius.circular(32),
                          border: Border.all(color: Colors.white, width: 3),
                          boxShadow: [
                            BoxShadow(
                              color: emergencyRed.withOpacity(0.4),
                              blurRadius: 16,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.emergency_share_rounded,
                              color: Colors.white,
                              size: 26,
                            ),
                            const SizedBox(width: 12),
                            Flexible(
                              child: Text(
                                'start_emergency'.tr,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1.2,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 26),

            // ==========================================
            // 📋 MAIN CONTENT LIST
            // ==========================================
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 🔥 ACTIVE PIP / LIVE EMERGENCY BANNER
                    Obx(() {
                      if (controller.ongoingCases.isNotEmpty) {
                        final activeCase = controller.ongoingCases.first;
                        return GestureDetector(
                          onTap: () {
                            if (Get.isRegistered<LiveCaseController>()) {
                              Get.find<LiveCaseController>().maximizeFromPiP();
                            } else {
                              Get.to(
                                () => LiveActiveCaseView(
                                  caseId: activeCase.id,
                                  hospitalName: activeCase.hospitalId,
                                  destLat: 0.0,
                                  destLng: 0.0,
                                ),
                              );
                            }
                          },
                          child: AnimatedBuilder(
                            animation: _blinkController,
                            builder: (context, child) {
                              return Container(
                                margin: const EdgeInsets.only(bottom: 25),
                                padding: const EdgeInsets.all(18),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      emergencyRed,
                                      emergencyRed.withOpacity(
                                        0.8 + (_blinkController.value * 0.2),
                                      ),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: [
                                    BoxShadow(
                                      color: emergencyRed.withOpacity(
                                        0.3 + (_blinkController.value * 0.3),
                                      ),
                                      blurRadius:
                                          15 + (_blinkController.value * 10),
                                      offset: const Offset(0, 8),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.2),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.sensors_rounded,
                                        color: Colors.white,
                                        size: 28,
                                      ),
                                    ),
                                    const SizedBox(width: 15),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'live_emergency_ongoing'.tr,
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w900,
                                              fontSize: 13,
                                              letterSpacing: 1.2,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            'restore_live_tracking'.tr,
                                            style: TextStyle(
                                              color: Colors.white70,
                                              fontWeight: FontWeight.w600,
                                              fontSize: 11,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const Icon(
                                      Icons.arrow_forward_ios_rounded,
                                      color: Colors.white,
                                      size: 16,
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        );
                      }
                      return const SizedBox.shrink();
                    }),

                    // 🔥 RECENT HISTORY (TOP 3) & VIEW ALL BUTTON
                    Obx(() {
                      if (controller.ongoingCases.isEmpty &&
                          controller.historyCases.isEmpty) {
                        return _emptyState('no_active_emergencies'.tr);
                      }

                      // Takes exactly the top 3 latest cases from the history list
                      final recentHistory =
                          controller.historyCases.take(3).toList();

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (recentHistory.isNotEmpty) ...[
                            Text(
                              'recent_history'.tr,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: Colors.grey.shade700,
                                letterSpacing: 1.2,
                              ),
                            ),
                            const SizedBox(height: 12),
                            ListView.builder(
                              physics: const NeverScrollableScrollPhysics(),
                              shrinkWrap: true,
                              padding: EdgeInsets.zero,
                              itemCount: recentHistory.length,
                              itemBuilder:
                                  (context, index) => _caseCard(
                                    recentHistory[index],
                                    isOngoing: false,
                                  ),
                            ),
                          ],

                          // VIEW ALL BUTTON
                          if (controller.ongoingCases.isNotEmpty ||
                              controller.historyCases.isNotEmpty)
                            GestureDetector(
                              onTap: () => controller.goToCasesTab(),
                              child: Container(
                                width: double.infinity,
                                margin: const EdgeInsets.only(
                                  top: 10,
                                  bottom: 20,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: Colors.grey.shade300,
                                    width: 1.5,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.02),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Flexible(
                                      child: Text(
                                        'view_all_records'.tr,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: primaryBlue,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w900,
                                          letterSpacing: 1.5,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Icon(
                                      Icons.arrow_right_alt_rounded,
                                      color: primaryBlue,
                                      size: 18,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      );
                    }),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // 🧩 HELPER WIDGETS
  // ==========================================

  Widget _statusIcon(IconData icon, bool isReady) {
    return Padding(
      padding: const EdgeInsets.only(left: 6),
      child: Container(
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color:
              isReady
                  ? Colors.greenAccent.withOpacity(0.2)
                  : Colors.redAccent.withOpacity(0.3),
          shape: BoxShape.circle,
          border: Border.all(
            color:
                isReady
                    ? Colors.greenAccent.withOpacity(0.5)
                    : Colors.redAccent.withOpacity(0.5),
            width: 1,
          ),
        ),
        child: Icon(
          icon,
          size: 13,
          color: isReady ? Colors.white : Colors.red.shade200,
        ),
      ),
    );
  }

  Widget _emptyState(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(top: 40),
        child: Column(
          children: [
            Lottie.asset(
              'assets/lotties/empty_no_data.json',
              height: 160,
              repeat: true,
            ),
            const SizedBox(height: 16),
            Text(
              message,
              style: TextStyle(
                color: Colors.grey.shade500,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _caseCard(EmergencyModel data, {required bool isOngoing}) {
    String severity =
        data.patientCondition.toUpperCase() == 'CRITICAL'
            ? 'critical'.tr
            : 'stable'.tr;
    Color badgeColor =
        data.patientCondition.toUpperCase() == 'CRITICAL'
            ? emergencyRed
            : Colors.green.shade600;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color:
              isOngoing ? primaryBlue.withOpacity(0.3) : Colors.grey.shade200,
          width: isOngoing ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Container(width: 6, color: badgeColor),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color:
                                isOngoing
                                    ? primaryBlue.withOpacity(0.1)
                                    : Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            isOngoing ? 'active'.tr : 'closed'.tr,
                            style: TextStyle(
                              color:
                                  isOngoing
                                      ? primaryBlue
                                      : Colors.grey.shade600,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: badgeColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            severity,
                            style: TextStyle(
                              color: badgeColor,
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      data.accidentType.isNotEmpty
                          ? data.accidentType
                          : 'emergency_assigned'.tr,
                      style: TextStyle(
                        color: isOngoing ? Colors.black87 : Colors.black54,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'case_ref'.trParams({'id': _shortCaseId(data.id)}),
                      style: TextStyle(
                        color: Colors.grey.shade500,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 16),
                    GestureDetector(
                      onTap: () {
                        Get.to(
                          () =>
                              CaseDetailsView(caseData: data, isOngoing: false),
                          transition: Transition.rightToLeftWithFade,
                        );
                      },
                      child: Row(
                        children: [
                          Text(
                            'view_records'.tr,
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontWeight: FontWeight.w900,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Icon(
                            Icons.arrow_forward_rounded,
                            color: Colors.grey.shade600,
                            size: 16,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _shortCaseId(String id) {
    final cleanId = id.trim();
    if (cleanId.length <= 6) return cleanId.toUpperCase();
    return cleanId.substring(0, 6).toUpperCase();
  }
}
