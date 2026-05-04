import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:lottie/lottie.dart';
import '../Controller/home_controller.dart';
import '../Model/emergency_model.dart';
import 'case_details_view.dart';
import 'live_active_case_view.dart';

class CasesView extends StatefulWidget {
  const CasesView({super.key});

  @override
  State<CasesView> createState() => _CasesViewState();
}

class _CasesViewState extends State<CasesView> {
  final HomeController controller = Get.find<HomeController>();
  final Color primaryBlue = const Color(0xFF2E6FF3);

  // 0 = Ongoing, 1 = History
  var activeTabIndex = 0.obs;

  // 🔥 Helper to force IST Timezone
  DateTime _getISTTime(DateTime time) {
    return time.toUtc().add(const Duration(hours: 5, minutes: 30));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FB),
      appBar: AppBar(
        backgroundColor: primaryBlue,
        elevation: 0,
        title: Column(
          children: [
            Text(
              'case_archive'.tr,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w900,
                letterSpacing: 2.0,
              ),
            ),
            Text(
              'mission_control'.tr,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.0,
              ),
            ),
          ],
        ),
        centerTitle: true,
      ),
      body: Obx(() {
        bool hasOngoing = controller.ongoingCases.isNotEmpty;

        if (!hasOngoing && activeTabIndex.value == 0) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            activeTabIndex.value = 1;
          });
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AnimatedSize(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOutCubic,
              child:
                  hasOngoing
                      ? Padding(
                        padding: const EdgeInsets.fromLTRB(25, 20, 25, 0),
                        child: _buildAnimatedToggle(),
                      )
                      : const SizedBox.shrink(),
            ),

            if (!hasOngoing)
              Padding(
                padding: const EdgeInsets.fromLTRB(25, 25, 25, 5),
                child: Row(
                  children: [
                    Icon(
                      Icons.history_rounded,
                      color: Colors.grey.shade500,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'history_logs'.tr,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        color: Colors.grey.shade500,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ],
                ),
              ),

            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 400),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                child:
                    (hasOngoing && activeTabIndex.value == 0)
                        ? _buildCaseList(
                          controller.ongoingCases,
                          isOngoing: true,
                          key: const ValueKey("ongoing"),
                        )
                        : _buildCaseList(
                          controller.historyCases,
                          isOngoing: false,
                          key: const ValueKey("history"),
                        ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildAnimatedToggle() {
    return Container(
      height: 50,
      decoration: BoxDecoration(
        color: Colors.blue.shade100.withOpacity(0.5),
        borderRadius: BorderRadius.circular(25),
      ),
      child: Obx(
        () => Stack(
          children: [
            AnimatedAlign(
              alignment:
                  activeTabIndex.value == 0
                      ? Alignment.centerLeft
                      : Alignment.centerRight,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutCubic,
              child: FractionallySizedBox(
                widthFactor: 0.5,
                child: Container(
                  margin: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: primaryBlue,
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: [
                      BoxShadow(
                        color: primaryBlue.withOpacity(0.4),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => activeTabIndex.value = 0,
                    child: Center(
                      child: Text(
                        'active_cases'.tr,
                        style: TextStyle(
                          color:
                              activeTabIndex.value == 0
                                  ? Colors.white
                                  : primaryBlue,
                          fontWeight: FontWeight.w900,
                          fontSize: 12,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => activeTabIndex.value = 1,
                    child: Center(
                      child: Text(
                        'history_logs'.tr,
                        style: TextStyle(
                          color:
                              activeTabIndex.value == 1
                                  ? Colors.white
                                  : primaryBlue,
                          fontWeight: FontWeight.w900,
                          fontSize: 12,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCaseList(
    RxList<EmergencyModel> casesList, {
    required bool isOngoing,
    required Key key,
  }) {
    if (casesList.isEmpty) {
      return Center(
        key: key,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Lottie.asset('assets/lotties/empty_no_data.json', height: 180),
            const SizedBox(height: 10),
            Text(
              isOngoing
                  ? 'no_active_right_now'.tr
                  : 'no_past_records'.tr,
              style: TextStyle(
                color: Colors.grey.shade500,
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      key: key,
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(20),
      itemCount: casesList.length,
      itemBuilder: (context, index) {
        final caseData = casesList[index];
        Color severityColor = Colors.green.shade700;
        if (caseData.triageLevel == "RED")
          severityColor = const Color(0xFFD32F2F);
        if (caseData.triageLevel == "YELLOW")
          severityColor = Colors.orange.shade800;

        DateTime istTime = _getISTTime(caseData.createdAt);

        return TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.0, end: 1.0),
          duration: Duration(milliseconds: 400 + (index * 100)),
          curve: Curves.easeOutCubic,
          builder:
              (context, val, child) => Transform.translate(
                offset: Offset(0, 20 * (1 - val)),
                child: Opacity(opacity: val, child: child),
              ),
          child: GestureDetector(
            onTap:
                () => Get.to(
                  () =>
                      CaseDetailsView(caseData: caseData, isOngoing: isOngoing),
                ),
            child: Container(
              margin: const EdgeInsets.only(bottom: 15),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
                border: Border(
                  left: BorderSide(color: severityColor, width: 5),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        isOngoing
                            ? 'ongoing_operation'.tr
                            : 'archived_at'.trParams({
                              'time': DateFormat(
                                'dd MMM, hh:mm a',
                              ).format(istTime),
                            }),
                        style: TextStyle(
                          color: Colors.grey.shade500,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: severityColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'code_value'.trParams({'code': caseData.triageLevel}),
                          style: TextStyle(
                            color: severityColor,
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'destination_short'.trParams({
                      'value': caseData.hospitalId,
                    }),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'ref_value'.trParams({'id': caseData.id}),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Colors.grey.shade600,
                    ),
                  ),

                  const SizedBox(height: 15),
                  Divider(color: Colors.grey.shade100, thickness: 1.5),
                  const SizedBox(height: 10),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Text(
                            isOngoing
                                ? 'view_live_data'.tr
                                : 'view_full_report'.tr,
                            style: TextStyle(
                              color: primaryBlue,
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.0,
                            ),
                          ),
                          const SizedBox(width: 5),
                          Icon(
                            Icons.arrow_forward_rounded,
                            color: primaryBlue,
                            size: 16,
                          ),
                        ],
                      ),
                      if (isOngoing)
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryBlue,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            minimumSize: const Size(60, 32),
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                          ),
                          onPressed:
                              () => Get.to(
                                () => LiveActiveCaseView(
                                  caseId: caseData.id,
                                  hospitalName: caseData.hospitalId,
                                  destLat: 0.0,
                                  destLng: 0.0,
                                ),
                              ),
                          icon: const Icon(
                            Icons.map_rounded,
                            color: Colors.white,
                            size: 14,
                          ),
                          label: Text(
                            'map'.tr,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
