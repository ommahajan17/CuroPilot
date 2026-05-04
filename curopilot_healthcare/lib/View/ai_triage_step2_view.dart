import 'package:flutter/material.dart';
import 'package:get/get.dart';
// 🔥 Hiding 'Marker' from Lottie so it doesn't conflict with flutter_map
import 'package:lottie/lottie.dart' hide Marker;
import 'package:flutter_map/flutter_map.dart'; // NEW: Free Map Engine
import 'package:latlong2/latlong.dart'; // NEW: Coordinates

import '../../Controller/ai_step2_triage_controller.dart';

class AiTriageStep2View extends StatefulWidget {
  const AiTriageStep2View({super.key});

  @override
  State<AiTriageStep2View> createState() => _AiTriageStep2ViewState();
}

class _AiTriageStep2ViewState extends State<AiTriageStep2View> {
  final controller = Get.put(AiTriageController());
  final Color primaryBlue = const Color(0xFF2E6FF3);
  final Color bgGray = const Color(0xFFF4F6FB);

  Future<bool> _onWillPop() async {
    if (controller.isAnalyzing.value || controller.isDispatching.value)
      return false;
    bool? shouldPop = await Get.dialog<bool>(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'go_back_question'.tr,
          style: const TextStyle(fontWeight: FontWeight.w900),
        ),
        content: Text(
          'triage_back_warning'.tr,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text(
              'cancel'.tr,
              style: const TextStyle(color: Colors.grey),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: primaryBlue),
            onPressed: () => Get.back(result: true),
            child: Text(
              'go_back'.tr,
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
    return shouldPop ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (didPop) return;
        if (await _onWillPop()) Get.back();
      },
      child: Scaffold(
        backgroundColor: bgGray,
        appBar: AppBar(
          backgroundColor: primaryBlue,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(
              Icons.arrow_back_ios_new,
              color: Colors.white,
              size: 20,
            ),
            onPressed: () async {
              if (await _onWillPop()) Get.back();
            },
          ),
          title: Column(
            children: [
              Text(
                'step_2_of_2'.tr,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.5,
                ),
              ),
              Text(
                'ai_triage_routing'.tr,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          centerTitle: true,
        ),
        body: Obx(() {
          return AnimatedSwitcher(
            duration: const Duration(milliseconds: 500),
            child:
                controller.isAnalyzing.value
                    ? _buildScanningRadar()
                    : _buildPremiumDashboard(),
          );
        }),
      ),
    );
  }

  Widget _buildScanningRadar() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Lottie.asset('assets/lotties/ai.json', height: 200),
          const SizedBox(height: 30),
          Text(
            'synthesizing_report'.tr,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: primaryBlue,
            ),
          ),
          const SizedBox(height: 15),
          _buildCheckStep(
            'analyzing_medical_vitals'.tr,
            controller.analyzingSteps[0],
          ),
          const SizedBox(height: 15),
          _buildCheckStep(
            'generating_priority_status'.tr,
            controller.analyzingSteps[1],
          ),
          const SizedBox(height: 15),
          _buildCheckStep(
            'locating_nearest_facilities'.tr,
            controller.analyzingSteps[2],
          ),
        ],
      ),
    );
  }

  Widget _buildCheckStep(String text, bool isComplete) {
    return Container(
      width: 300,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isComplete ? Colors.green.shade50 : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isComplete ? Colors.green.shade300 : Colors.grey.shade200,
        ),
      ),
      child: Row(
        children: [
          Icon(
            isComplete ? Icons.check_circle_rounded : Icons.sync_rounded,
            color: isComplete ? Colors.green.shade600 : Colors.blue.shade400,
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color:
                    isComplete ? Colors.green.shade800 : Colors.grey.shade500,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPremiumDashboard() {
    final aiData = controller.triageData;
    String code = aiData['severityCode'] ?? "YELLOW";
    Color severityColor =
        code == "RED"
            ? const Color(0xFFD32F2F)
            : (code == "YELLOW"
                ? Colors.orange.shade800
                : Colors.green.shade700);

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(25),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: severityColor.withOpacity(0.4),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: severityColor.withOpacity(0.05),
                        blurRadius: 15,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'clinical_assessment'.tr,
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: Colors.grey.shade600,
                              fontSize: 13,
                            ),
                          ),
                          GestureDetector(
                            onTap: _showManualOverrideSheet,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade100,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                'edit_data'.tr,
                                style: TextStyle(
                                  color: Colors.grey.shade800,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 15),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: severityColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.warning_rounded,
                              color: severityColor,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              aiData['severityLabel'] ?? 'serious_condition'.tr,
                              style: TextStyle(
                                color: severityColor,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          if (aiData['icuRequired'] == true)
                            _buildMedicalBadge('icu_required'.tr),
                          if (aiData['ventilatorRequired'] == true)
                            _buildMedicalBadge('ventilator'.tr),
                          _buildMedicalBadge(
                            aiData['recommendedDepartment']?.toUpperCase() ??
                                'general_er'.tr,
                          ),
                        ],
                      ),
                      const SizedBox(height: 25),
                      Text(
                        'clinical_reasoning'.tr,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: Colors.grey.shade500,
                        ),
                      ),
                      const SizedBox(height: 10),
                      if (controller.isUpdatingReasoning.value)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: Row(
                            children: [
                              SizedBox(
                                height: 15,
                                width: 15,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: primaryBlue,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                'ai_adjusting_reasoning'.tr,
                                style: const TextStyle(
                                  fontStyle: FontStyle.italic,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        )
                      else if (aiData['reasoning'] != null)
                        ...List.generate((aiData['reasoning'] as List).length, (
                          index,
                        ) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "${index + 1}. ",
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    aiData['reasoning'][index],
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      height: 1.4,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                    ],
                  ),
                ),

                const SizedBox(height: 30),
                Center(
                  child: Text(
                    'available_destinations'.tr,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      color: Colors.grey.shade600,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
                const SizedBox(height: 15),

                Obx(
                  () => ListView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    shrinkWrap: true,
                    itemCount:
                        controller.visibleHospitalsCount.value >
                                controller.allRankedHospitals.length
                            ? controller.allRankedHospitals.length
                            : controller.visibleHospitalsCount.value,
                    itemBuilder: (context, index) {
                      var hospital = controller.allRankedHospitals[index];
                      double lat = hospital['lat'] ?? 0.0;
                      double lng = hospital['lng'] ?? 0.0;
                      bool isBase = hospital['isBase'] == true;
                      bool isExternal = hospital['isExternal'] == true;

                      return GestureDetector(
                        onTap: () => controller.selectHospital(hospital['id']),
                        behavior: HitTestBehavior.translucent,
                        child: Obx(() {
                          bool isSelected =
                              controller.selectedHospitalId.value ==
                              hospital['id'];

                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: const EdgeInsets.only(bottom: 20),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color:
                                    isSelected
                                        ? primaryBlue
                                        : Colors.transparent,
                                width: isSelected ? 3.0 : 0,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.06),
                                  blurRadius: 12,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (lat != 0.0 && lng != 0.0)
                                  ClipRRect(
                                    borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(15),
                                    ),
                                    child: Stack(
                                      children: [
                                        SizedBox(
                                          height: 120,
                                          width: double.infinity,
                                          // 🔥 REPLACED GOOGLE MAPS WITH FLUTTER MAP
                                          child: FlutterMap(
                                            options: MapOptions(
                                              initialCenter: LatLng(lat, lng),
                                              initialZoom: 14,
                                              // Disables all gestures to mimic "liteModeEnabled: true"
                                              interactionOptions:
                                                  const InteractionOptions(
                                                    flags: InteractiveFlag.none,
                                                  ),
                                            ),
                                            children: [
                                              TileLayer(
                                                urlTemplate:
                                                    'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                                                userAgentPackageName:
                                                    'com.curopilot.app',
                                              ),
                                              MarkerLayer(
                                                markers: [
                                                  Marker(
                                                    point: LatLng(lat, lng),
                                                    width: 40,
                                                    height: 40,
                                                    child: const Icon(
                                                      Icons.local_hospital,
                                                      color: Colors.green,
                                                      size: 30,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                        if (isBase)
                                          Positioned(
                                            top: 10,
                                            left: 10,
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 10,
                                                    vertical: 5,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: Colors.green.shade700,
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                              ),
                                              child: Text(
                                                'base_hospital'.tr,
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w900,
                                                  letterSpacing: 1.0,
                                                ),
                                              ),
                                            ),
                                          )
                                        else if (isExternal)
                                          Positioned(
                                            top: 10,
                                            left: 10,
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 10,
                                                    vertical: 5,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: Colors.blueGrey.shade700,
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                              ),
                                              child: Text(
                                                'external_facility'.tr,
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w900,
                                                  letterSpacing: 1.0,
                                                ),
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),

                                Padding(
                                  padding: const EdgeInsets.all(20),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              hospital['name'] ?? 'hospital'.tr,
                                              style: TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.w900,
                                                color:
                                                    isSelected
                                                        ? primaryBlue
                                                        : Colors.black87,
                                              ),
                                            ),
                                          ),
                                          if (isSelected)
                                            Icon(
                                              Icons.check_circle_rounded,
                                              color: primaryBlue,
                                              size: 24,
                                            ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Icon(
                                            Icons.location_on_rounded,
                                            size: 14,
                                            color: Colors.grey.shade500,
                                          ),
                                          const SizedBox(width: 6),
                                          Expanded(
                                            child: Text(
                                              hospital['address'] ??
                                                  'address_unavailable'.tr,
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                color: Colors.grey.shade600,
                                                fontSize: 13,
                                                fontWeight: FontWeight.w600,
                                                height: 1.3,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 15),
                                      Divider(
                                        color: Colors.grey.shade100,
                                        thickness: 1.5,
                                      ),
                                      const SizedBox(height: 10),
                                      Wrap(
                                        spacing: 15,
                                        runSpacing: 10,
                                        children: [
                                          _buildMetric(
                                            Icons.route_rounded,
                                            'km_away'.trParams({
                                              'distance': hospital['distance']
                                                  .toStringAsFixed(1),
                                            }),
                                          ),
                                          _buildMetric(
                                            Icons.timer_rounded,
                                            'mins_eta'.trParams({
                                              'minutes':
                                                  hospital['eta'].toString(),
                                            }),
                                          ),
                                          if (hospital['icuBeds'] != null)
                                            _buildMetric(
                                              Icons.bed_rounded,
                                              'icu_beds'.trParams({
                                                'count':
                                                    hospital['icuBeds']
                                                        .toString(),
                                              }),
                                            ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      );
                    },
                  ),
                ),

                Obx(() {
                  if (controller.visibleHospitalsCount.value <
                      controller.allRankedHospitals.length) {
                    return Center(
                      child: TextButton.icon(
                        onPressed: controller.loadMoreHospitals,
                        icon: Icon(Icons.refresh_rounded, color: primaryBlue),
                        label: Text(
                          'load_more_hospitals'.tr,
                          style: TextStyle(
                            color: primaryBlue,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                }),
                const SizedBox(height: 80),
              ],
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, -5),
              ),
            ],
          ),
          child: Obx(
            () => SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryBlue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed:
                    controller.isDispatching.value
                        ? null
                        : controller.confirmAndDispatch,
                child:
                    controller.isDispatching.value
                        ? const CircularProgressIndicator(color: Colors.white)
                        : Text(
                          'confirm_and_alert'.tr,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            letterSpacing: 1.5,
                          ),
                        ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMetric(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Colors.grey.shade400, size: 16),
        const SizedBox(width: 4),
        Text(
          text,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w900,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  Widget _buildMedicalBadge(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.orange.shade200),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: Colors.orange.shade900,
          fontSize: 10,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  void _showManualOverrideSheet() {
    String currentCode = controller.triageData['severityCode'] ?? "YELLOW";
    bool currentIcu = controller.triageData['icuRequired'] ?? false;
    String currentDept =
        controller.triageData['recommendedDepartment'] ?? "General ER";

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(25),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'edit_medical_triage'.tr,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'severity_level'.tr,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: currentCode,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                ),
                items: [
                  DropdownMenuItem(
                    value: "RED",
                    child: Text(
                      'critical_red'.tr,
                      style: TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  DropdownMenuItem(
                    value: "YELLOW",
                    child: Text(
                      'serious_yellow'.tr,
                      style: TextStyle(
                        color: Colors.orange,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  DropdownMenuItem(
                    value: "GREEN",
                    child: Text(
                      'stable_green'.tr,
                      style: TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
                onChanged: (val) => currentCode = val!,
              ),
              const SizedBox(height: 15),
              Text(
                'icu_required_question'.tr,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<bool>(
                value: currentIcu,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                ),
                items: [
                  DropdownMenuItem(
                    value: true,
                    child: Text('yes_icu_needed'.tr),
                  ),
                  DropdownMenuItem(
                    value: false,
                    child: Text('no_icu_needed'.tr),
                  ),
                ],
                onChanged: (val) => currentIcu = val!,
              ),
              const SizedBox(height: 15),
              Text(
                'target_department'.tr,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                initialValue: currentDept,
                onChanged: (val) => currentDept = val,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                ),
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryBlue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    Get.back();
                    controller.applyManualOverride(
                      currentCode,
                      currentIcu,
                      currentDept,
                    );
                  },
                  child: Text(
                    'update_data'.tr,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
