import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../Controller/emergency_controller.dart';

class PatientDetailsView extends StatefulWidget {
  const PatientDetailsView({super.key});
  @override
  State<PatientDetailsView> createState() => _PatientDetailsViewState();
}

class _PatientDetailsViewState extends State<PatientDetailsView> {
  final controller = Get.put(EmergencyController());
  final Color primaryBlue = const Color(0xFF2E6FF3);
  final Color emergencyRed = const Color(0xFFD32F2F);
  final Color bgGray = const Color(0xFFF4F6FB);

  void _confirmExit() {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: emergencyRed, size: 28),
            const SizedBox(width: 10),
            Text(
              'discard_report'.tr,
              style: const TextStyle(fontWeight: FontWeight.w900),
            ),
          ],
        ),
        content: Text(
          'discard_report_message'.tr,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text(
              'stay_here'.tr,
              style: TextStyle(color: primaryBlue, fontWeight: FontWeight.w900),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: emergencyRed),
            onPressed: () {
              Get.back();
              Get.back();
            },
            child: Text(
              'discard'.tr,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (!didPop) _confirmExit();
      },
      child: Scaffold(
        backgroundColor: bgGray,
        appBar: AppBar(
          backgroundColor: primaryBlue,
          elevation: 4,
          leading: IconButton(
            icon: const Icon(
              Icons.arrow_back_ios_new,
              color: Colors.white,
              size: 20,
            ),
            onPressed: () => _confirmExit(),
          ),
          title: Column(
            children: [
              Text(
                'step_1_of_2'.tr,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.5,
                ),
              ),
              Text(
                'patient_intake'.tr,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          centerTitle: true,
          actions: const [
            Padding(
              padding: EdgeInsets.only(right: 15),
              child: Icon(
                Icons.health_and_safety,
                color: Colors.white,
                size: 26,
              ),
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _AnimatedSection(delay: 0, child: _buildVoiceAutoFillCard()),
              const SizedBox(height: 20),
              // --- 1. INCIDENT DETAILS ---
              _AnimatedSection(
                delay: 1,
                child: _buildSectionTitle(
                  'critical_incident_details'.tr,
                  isMandatory: true,
                ),
              ),
              _AnimatedSection(
                delay: 1,
                child: _buildDropdownWithOther(
                  label: 'mechanism_of_injury'.tr,
                  obsVar: controller.accidentType,
                  items: controller.accidentTypes,
                  otherController: controller.otherAccidentController,
                  otherHint: 'describe_incident'.tr,
                ),
              ),
              _AnimatedSection(
                delay: 2,
                child: _buildDropdownWithOther(
                  label: 'primary_injury_area'.tr,
                  obsVar: controller.injuryArea,
                  items: controller.injuryAreas,
                  otherController: controller.otherInjuryController,
                  otherHint: 'describe_injured_area'.tr,
                ),
              ),
              _AnimatedSection(
                delay: 3,
                child: _buildDropdownWithOther(
                  label: 'primary_observed_symptom'.tr,
                  obsVar: controller.symptoms,
                  items: controller.commonSymptoms,
                  otherController: controller.otherSymptomController,
                  otherHint: 'describe_main_symptom'.tr,
                ),
              ),
              const SizedBox(height: 25),

              // --- 2. NEUROLOGICAL & CONDITION ---
              _AnimatedSection(
                delay: 4,
                child: _buildSectionTitle(
                  'neurological_condition'.tr,
                  isMandatory: true,
                ),
              ),
              _AnimatedSection(
                delay: 5,
                child: _buildFieldLabel('patient_consciousness'.tr),
              ),
              _AnimatedSection(
                delay: 6,
                child: _buildToggleRow(
                  option1: "UNCONSCIOUS",
                  option2: "CONSCIOUS",
                  obsVar: controller.consciousness,
                  activeColor: emergencyRed,
                ),
              ),
              const SizedBox(height: 15),
              _AnimatedSection(
                delay: 7,
                child: _buildFieldLabel('pupil_response'.tr),
              ),
              _AnimatedSection(
                delay: 8,
                child: _buildToggleRow(
                  option1: "NORMAL",
                  option2: "DILATED / SLUGGISH",
                  obsVar: controller.pupilResponse,
                  activeColor: Colors.orange.shade700,
                ),
              ),
              const SizedBox(height: 15),
              _AnimatedSection(
                delay: 9,
                child: _buildFieldLabel('overall_scene_condition'.tr),
              ),
              _AnimatedSection(
                delay: 10,
                child: _buildToggleRow(
                  option1: "CRITICAL",
                  option2: "STABLE",
                  obsVar: controller.patientCondition,
                  activeColor: emergencyRed,
                ),
              ),
              const SizedBox(height: 15),
              // 🏥 NEW: PRE-ARRIVAL MEDICATION READINESS
              _AnimatedSection(
                delay: 11,
                child: _buildDropdown(
                  'Pre Arrival Medication Readiness'.tr,
                  controller.preArrivalMedicationReadinessValue,
                  controller.preArrivalMedicationReadinessOptions,
                ),
              ),
              const SizedBox(height: 30),
              _AnimatedSection(
                delay: 13,
                child: const Divider(thickness: 2, color: Colors.black12),
              ),
              const SizedBox(height: 15),

              // --- 3. VITALS ---
              _AnimatedSection(
                delay: 14,
                child: _buildSectionTitle('vitals if available'.tr),
              ),
              const SizedBox(height: 10),
              _AnimatedSection(
                delay: 15,
                child: Row(
                  children: [
                    Expanded(
                      child: _buildVitalsField(
                        controller.pulseController,
                        'heart rate pulse'.tr,
                        "bpm",
                      ),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: _buildVitalsField(
                        controller.bpController,
                        'blood pressure'.tr,
                        "mmHg",
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 15),
              _AnimatedSection(
                delay: 16,
                child: Row(
                  children: [
                    Expanded(
                      child: _buildVitalsField(
                        controller.spo2Controller,
                        'oxygen_spo2'.tr,
                        "%",
                      ),
                    ),
                    const Expanded(child: SizedBox()),
                  ],
                ),
              ),
              const SizedBox(height: 30),

              // --- 4. MEDIA (MOVED UP, NOW MANDATORY) ---
              _AnimatedSection(
                delay: 18,
                child: _buildSectionTitle(
                  'scene_patient_media'.tr,
                  isMandatory: true,
                ), // 🔥 Changed here
              ),
              _AnimatedSection(
                delay: 19,
                child: _buildFieldLabel('visual_trauma_documentation'.tr),
              ),
              _AnimatedSection(
                delay: 20,
                child: Obx(() {
                  if (controller.livePhotoPath.value.isEmpty) {
                    return GestureDetector(
                      onTap: () => controller.captureLivePhoto(),
                      child: Container(
                        height: 65,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: primaryBlue, width: 2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.camera_alt_rounded,
                              color: primaryBlue,
                              size: 28,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'capture_live_photo'.tr,
                              style: TextStyle(
                                color: primaryBlue,
                                fontSize: 15,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  } else {
                    return Container(
                      height: 220,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.green, width: 3),
                        image: DecorationImage(
                          image: FileImage(
                            File(controller.livePhotoPath.value),
                          ),
                          fit: BoxFit.cover,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 10,
                            offset: Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Align(
                        alignment: Alignment.bottomRight,
                        child: Padding(
                          padding: const EdgeInsets.all(10.0),
                          child: FloatingActionButton.small(
                            backgroundColor: Colors.red,
                            elevation: 5,
                            onPressed: () => controller.requestPhotoDeletion(),
                            child: const Icon(
                              Icons.delete_outline_rounded,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    );
                  }
                }),
              ),
              const SizedBox(height: 30),

              // --- 5. PATIENT HISTORY (ALLERGIES & MEDICATIONS) ---
              _AnimatedSection(
                delay: 21,
                child: _buildSectionTitle('Patient History'.tr),
              ),
              _AnimatedSection(
                delay: 22,
                child: _buildDropdown(
                  'known_allergies'.tr,
                  controller.allergiesValue,
                  controller.allergiesOptions,
                ),
              ),
              const SizedBox(height: 15),
              _AnimatedSection(
                delay: 23,
                child: _buildDropdown(
                  'current_medications'.tr,
                  controller.medicationsValue,
                  controller.medicationsOptions,
                ),
              ),
              const SizedBox(height: 30),

              // --- 6. DEMOGRAPHICS (with Name Field) ---
              _buildDemographicsSection(),
              const SizedBox(height: 40),

              // --- NEXT BUTTON ---
              _AnimatedSection(
                delay: 28,
                child: SizedBox(
                  width: double.infinity,
                  height: 60,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryBlue,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 6,
                    ),
                    onPressed: () => controller.validateAndProceedToStep2(),
                    child: Text(
                      'analyze_find_hospital'.tr,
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
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  // --- UI HELPER WIDGETS ---

  Widget _buildSectionTitle(String title, {bool isMandatory = false}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 15.0, top: 10.0),
        child: Row(
          children: [
            Container(
              width: 4,
              height: 18,
              color: primaryBlue,
              margin: const EdgeInsets.only(right: 8),
            ),
            Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w900,
                color: Colors.black87,
                letterSpacing: 1.2,
              ),
            ),
            if (isMandatory)
              const Text(
                " *",
                style: TextStyle(
                  color: Colors.red,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
          ],
        ),
      );

  Widget _buildFieldLabel(String label) => Padding(
    padding: const EdgeInsets.only(bottom: 8.0, left: 2.0),
    child: Text(
      label,
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w900,
        color: primaryBlue,
        letterSpacing: 0.5,
      ),
    ),
  );

  Widget _buildVoiceAutoFillCard() => Obx(
    () => Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: primaryBlue.withOpacity(0.2), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'voice_auto_fill_header'.tr,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: Colors.black87,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
              GestureDetector(
                onTap: controller.toggleVoiceIntake,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color:
                        controller.isListening.value
                            ? emergencyRed
                            : primaryBlue,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    controller.isListening.value
                        ? Icons.mic_off_rounded
                        : Icons.mic_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            controller.voiceStatus.value,
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey.shade700,
              height: 1.5,
            ),
          ),
          if (controller.voiceTranscript.value.isNotEmpty) ...[
            const SizedBox(height: 15),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: bgGray,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'voice_transcript_label'.tr,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      color: primaryBlue,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    controller.voiceTranscript.value,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.black87,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed:
                        controller.isProcessingVoice.value
                            ? null
                            : controller.fillFieldsFromVoice,
                    icon:
                        controller.isProcessingVoice.value
                            ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.0,
                                color: Colors.white,
                              ),
                            )
                            : const Icon(Icons.auto_fix_high_rounded),
                    label: Text('voice_fill_button'.tr),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryBlue,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                TextButton(
                  onPressed:
                      controller.isProcessingVoice.value
                          ? null
                          : () => controller.voiceTranscript.value = '',
                  child: Text('voice_clear_button'.tr),
                ),
              ],
            ),
          ],
          const SizedBox(height: 10),
          Text(
            'voice_auto_fill_hint'.tr,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
              height: 1.4,
            ),
          ),
        ],
      ),
    ),
  );

  Widget _buildTextField(
    TextEditingController textController,
    String label,
    String hint, {
    bool isNumber = false,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _buildFieldLabel(label),
      TextField(
        controller: textController,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        style: const TextStyle(
          fontWeight: FontWeight.w800,
          color: Colors.black,
          fontSize: 16,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(
            color: Colors.grey.shade400,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade300, width: 2),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: primaryBlue, width: 2.5),
          ),
        ),
      ),
    ],
  );

  Widget _buildVitalsField(
    TextEditingController textController,
    String label,
    String unit,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _buildFieldLabel(label),
      TextField(
        controller: textController,
        keyboardType: TextInputType.number,
        style: const TextStyle(
          fontWeight: FontWeight.w900,
          color: Colors.black,
          fontSize: 20,
        ),
        decoration: InputDecoration(
          hintText: "---",
          hintStyle: TextStyle(color: Colors.grey.shade300),
          filled: true,
          fillColor: Colors.white,
          suffixText: unit,
          suffixStyle: const TextStyle(
            color: Colors.black54,
            fontSize: 13,
            fontWeight: FontWeight.w800,
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.grey.shade300, width: 2),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: primaryBlue, width: 2.5),
          ),
        ),
      ),
    ],
  );

  Widget _buildToggleRow({
    required String option1,
    required String option2,
    required RxString obsVar,
    required Color activeColor,
  }) => Obx(
    () => Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: () => obsVar.value = option1,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: 55,
              decoration: BoxDecoration(
                color: obsVar.value == option1 ? activeColor : Colors.white,
                border: Border.all(
                  color:
                      obsVar.value == option1
                          ? activeColor
                          : Colors.grey.shade300,
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  option1,
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    color:
                        obsVar.value == option1
                            ? Colors.white
                            : Colors.grey.shade600,
                    fontSize: 12,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 15),
        Expanded(
          child: GestureDetector(
            onTap: () => obsVar.value = option2,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: 55,
              decoration: BoxDecoration(
                color: obsVar.value == option2 ? activeColor : Colors.white,
                border: Border.all(
                  color:
                      obsVar.value == option2
                          ? activeColor
                          : Colors.grey.shade300,
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  option2,
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    color:
                        obsVar.value == option2
                            ? Colors.white
                            : Colors.grey.shade600,
                    fontSize: 12,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _buildDemographicsSection() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _AnimatedSection(
        delay: 24,
        child: _buildSectionTitle('Demographics (optional)'.tr),
      ),
      _AnimatedSection(
        delay: 25,
        child: _buildTextField(
          controller.nameController,
          'full_name'.tr,
          'patient_name'.tr,
        ),
      ),
      const SizedBox(height: 15),
      _AnimatedSection(
        delay: 26,
        child: _buildDropdown(
          'biological_sex'.tr,
          controller.gender,
          controller.genderOptions,
        ),
      ),
      const SizedBox(height: 15),
      _AnimatedSection(
        delay: 27,
        child: _buildTextField(
          controller.ageController,
          'Estimated Age'.tr,
          'e.g., 45',
          isNumber: true,
        ),
      ),
    ],
  );

  Widget _buildDropdown(String label, RxString obsVar, List<String> items) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildFieldLabel(label),
          Obx(
            () => Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(
                  color:
                      obsVar.value.isNotEmpty
                          ? primaryBlue
                          : Colors.grey.shade300,
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  isExpanded: true,
                  hint: Text(
                    'select_from_list'.tr,
                    style: TextStyle(
                      color: Colors.grey.shade400,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  value: obsVar.value.isEmpty ? null : obsVar.value,
                  icon: Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: primaryBlue,
                    size: 28,
                  ),
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                  items:
                      items
                          .map(
                            (String value) => DropdownMenuItem<String>(
                              value: value,
                              child: Text(value),
                            ),
                          )
                          .toList(),
                  onChanged: (newValue) {
                    if (newValue != null) obsVar.value = newValue;
                  },
                ),
              ),
            ),
          ),
        ],
      );

  // 🔥 NEW HELPER: Displays Dropdown, and if "Other" is selected, reveals the manual text input
  Widget _buildDropdownWithOther({
    required String label,
    required RxString obsVar,
    required List<String> items,
    required TextEditingController otherController,
    required String otherHint,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildDropdown(label, obsVar, items),
          Obx(() {
            if (obsVar.value == "Other (Type below)") {
              return Padding(
                padding: const EdgeInsets.only(top: 10.0),
                child: TextField(
                  controller: otherController,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: Colors.black,
                    fontSize: 16,
                  ),
                  decoration: InputDecoration(
                    hintText: otherHint,
                    hintStyle: TextStyle(
                      color: Colors.grey.shade400,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: Colors.grey.shade300,
                        width: 2,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: primaryBlue, width: 2.5),
                    ),
                  ),
                ),
              );
            }
            return const SizedBox.shrink(); // Hide if "Other" is not selected
          }),
        ],
      ),
    );
  }
}

class _AnimatedSection extends StatelessWidget {
  final Widget child;
  final int delay;
  const _AnimatedSection({required this.child, required this.delay});
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0.0, end: 1.0),
    duration: Duration(milliseconds: 300 + (delay * 30)),
    curve: Curves.easeOut,
    builder:
        (context, value, childWidget) => Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - value)),
            child: childWidget,
          ),
        ),
    child: child,
  );
}
