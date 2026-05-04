import 'package:curopilot_healthcare/View/ai_triage_step2_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import '../Services/ai_intake_service.dart';

class EmergencyController extends GetxController {
  // ==========================================
  // 📋 PATIENT INTAKE DATA (STEP 1)
  // ==========================================

  var accidentType = "".obs;
  final TextEditingController otherAccidentController = TextEditingController();

  var injuryArea = "".obs;
  final TextEditingController otherInjuryController = TextEditingController();

  var symptoms = "".obs;
  final TextEditingController otherSymptomController = TextEditingController();

  var consciousness = "".obs;
  var patientCondition = "".obs;
  var pupilResponse = "".obs;

  final TextEditingController pulseController = TextEditingController();
  final TextEditingController bpController = TextEditingController();
  final TextEditingController spo2Controller = TextEditingController();
  final TextEditingController allergiesController = TextEditingController();
  final TextEditingController medicationsController = TextEditingController();
  final TextEditingController medicalHistoryController =
      TextEditingController();

  var livePhotoPath = "".obs;
  final ImagePicker _picker = ImagePicker();
  final stt.SpeechToText _speechToText = stt.SpeechToText();

  var isListening = false.obs;
  var voiceTranscript = ''.obs;
  var isProcessingVoice = false.obs;
  var voiceStatus =
      'Tap to describe the emergency and let AI auto-fill the form.'.obs;

  var gender = "".obs;
  final TextEditingController ageController = TextEditingController();
  final TextEditingController nameController = TextEditingController();

  // ==========================================
  // 🏥 DROPDOWN LISTS
  // ==========================================
  final List<String> accidentTypes = [
    'Motor Vehicle Collision (MVC)',
    'Motorcycle Crash',
    'Pedestrian Struck by Vehicle',
    'Fall (Greater than 10 ft)',
    'Fall (Ground Level)',
    'Penetrating Trauma (Stab Wound)',
    'Penetrating Trauma (Gunshot)',
    'Blunt Force Trauma',
    'Thermal Burn',
    'Chemical Burn',
    'Electrical Burn',
    'Cardiac Arrest',
    'Myocardial Infarction (Heart Attack)',
    'Stroke / CVA',
    'Respiratory Distress / Asthma',
    'Overdose / Poisoning',
    'Seizure / Epilepsy',
    'Obstetric / Labor Emergency',
    'Drowning / Near Drowning',
    'Hypothermia (Extreme Cold)',
    'Hyperthermia (Heat Stroke)',
    'Choking / Asphyxiation',
    'Allergic Reaction / Anaphylaxis',
    'Animal / Insect Bite',
    'Other (Type below)',
  ];
  final List<String> injuryAreas = [
    'Head / Traumatic Brain Injury',
    'Face / Jaw',
    'Neck / Cervical Spine',
    'Chest / Thorax',
    'Upper Back / Thoracic Spine',
    'Lower Back / Lumbar Spine',
    'Abdomen',
    'Pelvis / Groin',
    'Left Shoulder / Clavicle',
    'Right Shoulder / Clavicle',
    'Left Arm / Elbow',
    'Right Arm / Elbow',
    'Left Hand / Wrist / Fingers',
    'Right Hand / Wrist / Fingers',
    'Left Leg / Knee',
    'Right Leg / Knee',
    'Left Foot / Ankle / Toes',
    'Right Foot / Ankle / Toes',
    'Internal Organs (Suspected)',
    'Multi-System Trauma',
    'Full Body / General',
    'No Visible Trauma',
    'Other (Type below)',
  ];
  final List<String> commonSymptoms = [
    'Severe Bleeding / Hemorrhage',
    'Altered Mental Status (Confusion)',
    'Unresponsive / Unconscious',
    'Chest Pain / Pressure',
    'Shortness of Breath (Dyspnea)',
    'Apnea (Not Breathing)',
    'Seizures / Convulsions',
    'Paralysis / Weakness',
    'Numbness / Tingling',
    'Nausea / Vomiting',
    'Dizziness / Fainting (Syncope)',
    'Amputation / Avulsion',
    'Severe Burns',
    'Deformity / Suspected Fracture',
    'High Fever',
    'Chills / Rigors',
    'Blurred Vision / Blindness',
    'Slurred Speech',
    'Inability to Swallow',
    'Severe Abdominal Pain',
    'Cyanosis (Blue Skin/Lips)',
    'Sweating (Diaphoresis)',
    'Other (Type below)',
  ];
  final List<String> genderOptions = [
    'Male',
    'Female',
    'Non-Binary / Other',
    'Prefer not to say',
  ];

  // 🏥 ALLERGIES DROPDOWN OPTIONS
  final List<String> allergiesOptions = [
    'None Known',
    'Penicillin',
    'Sulfonamides (Sulfa)',
    'Cephalosporins',
    'Fluoroquinolones',
    'NSAIDs',
    'Aspirin',
    'ACE Inhibitors',
    'Anesthetics',
    'Latex',
    'Peanuts',
    'Tree Nuts',
    'Shellfish',
    'Eggs',
    'Milk',
    'Other (Please specify)',
  ];

  // 🏥 CURRENT MEDICATIONS DROPDOWN OPTIONS
  final List<String> medicationsOptions = [
    'None',
    'Antihypertensives (Blood Pressure)',
    'Anticoagulants (Blood Thinners)',
    'Antiplatelets (Aspirin, Clopidogrel)',
    'Statins (Cholesterol)',
    'Diabetes Medications (Insulin, Metformin)',
    'Beta-Blockers',
    'ACE Inhibitors',
    'Antiarrhythmics',
    'Diuretics',
    'Pain Medications (Opioids)',
    'NSAIDs',
    'Antibiotics',
    'Steroids',
    'Thyroid Medications',
    'Psychiatric Medications',
    'Other (Please specify)',
  ];

  // 🏥 PRE-ARRIVAL MEDICATION READINESS (NEW CRITICAL FIELD)
  final List<String> preArrivalMedicationReadinessOptions = [
    'Medications Available - Patient Aware',
    'Medications Available - Patient Unaware',
    'No Medications Available',
    'NPO (Nil Per Os - Nothing by Mouth)',
    'IV Access Needed',
    'Unknown / Not Assessed',
  ];

  var allergiesValue = "None Known".obs;
  var medicationsValue = "None".obs;
  var preArrivalMedicationReadinessValue = "Unknown / Not Assessed".obs;

  @override
  void onClose() {
    _speechToText.stop();
    ageController.dispose();
    nameController.dispose();
    pulseController.dispose();
    bpController.dispose();
    spo2Controller.dispose();
    allergiesController.dispose();
    medicationsController.dispose();
    medicalHistoryController.dispose();
    otherAccidentController.dispose();
    otherInjuryController.dispose();
    otherSymptomController.dispose();
    super.onClose();
  }

  // ==========================================
  // 📸 MEDIA CAPTURE LOGIC
  // ==========================================
  Future<void> captureLivePhoto() async {
    try {
      final XFile? photo = await _picker.pickImage(
        source: ImageSource.camera,
        preferredCameraDevice: CameraDevice.rear,
        imageQuality: 80,
      );
      if (photo != null) livePhotoPath.value = photo.path;
    } catch (e) {
      debugPrint("Camera Access Error: $e"); // Developer Log
      // User Log
      Get.snackbar(
        'hardware_alert'.tr,
        'camera_init_failed'.tr,
        backgroundColor: Colors.orange.shade800,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  void requestPhotoDeletion() {
    livePhotoPath.value = "";
  }

  Future<void> toggleVoiceIntake() async {
    if (isListening.value) {
      await _speechToText.stop();
      isListening.value = false;
      voiceStatus.value = 'Voice recording stopped. Ready to parse.';
      return;
    }

    try {
      bool available = await _speechToText.initialize(
        onStatus: (status) {
          if (status == 'done' || status == 'notListening') {
            isListening.value = false;
            if (voiceTranscript.value.isNotEmpty) {
              voiceStatus.value =
                  'Voice input captured. Tap "Auto-Fill" to parse.';
            } else {
              voiceStatus.value =
                  'No speech detected. Try again with a clearer voice.';
            }
          }
        },
        onError: (error) {
          debugPrint('STT Error: $error');
          isListening.value = false;
          if (error.toString().contains('timeout')) {
            voiceStatus.value =
                'Recording timeout. If you spoke, tap "Auto-Fill" to parse. Otherwise, try again.';
          } else {
            voiceStatus.value = 'Voice recognition error. Please try again.';
          }
        },
      );

      if (!available) {
        Get.snackbar(
          'hardware_alert'.tr,
          'speech_recognition_denied'.tr,
          backgroundColor: Colors.orange.shade800,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }

      voiceTranscript.value = '';
      isListening.value = true;
      voiceStatus.value =
          'Listening... Speak the emergency details now (up to 60 seconds).';

      _speechToText.listen(
        onResult: (result) {
          voiceTranscript.value = result.recognizedWords;
        },
        listenFor: const Duration(seconds: 60),
        pauseFor: const Duration(seconds: 5),
        partialResults: true,
        localeId: null,
      );
    } catch (e) {
      debugPrint('Speech Initialization Error: $e');
      Get.snackbar(
        'hardware_alert'.tr,
        'speech_initialization_failed'.tr,
        backgroundColor: Colors.orange.shade800,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> fillFieldsFromVoice() async {
    if (voiceTranscript.value.trim().isEmpty) {
      Get.snackbar(
        'missing_data'.tr,
        'voice_transcript_required'.tr,
        backgroundColor: const Color(0xFFD32F2F),
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
      return;
    }

    isProcessingVoice.value = true;
    voiceStatus.value = 'Auto-filling fields from voice. Please wait...';

    try {
      final extracted = await AiIntakeService.extractPatientIntakeFields(
        voiceTranscript.value,
      );
      _applyVoiceExtraction(extracted);
      voiceStatus.value =
          'AI auto-fill complete. Review fields and edit as needed.';
      Get.snackbar(
        'ai_fill_complete'.tr,
        'review_and_adjust'.tr,
        backgroundColor: Colors.green.shade700,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
    } catch (e) {
      debugPrint('AI Auto-fill Error: $e');
      Get.snackbar(
        'hardware_alert'.tr,
        'ai_fill_failed'.tr,
        backgroundColor: Colors.orange.shade800,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      voiceStatus.value = 'AI parsing failed. Please try again.';
    } finally {
      isProcessingVoice.value = false;
    }
  }

  void _applyVoiceExtraction(Map<String, dynamic> data) {
    String accident = data['accidentType']?.toString() ?? '';
    String injury = data['injuryArea']?.toString() ?? '';
    String symptom = data['symptoms']?.toString() ?? '';

    accidentType.value = _matchDropdownOption(accident, accidentTypes);
    if (accidentType.value == 'Other (Type below)') {
      otherAccidentController.text =
          data['otherAccident']?.toString() ?? accident;
    } else {
      otherAccidentController.clear();
    }

    injuryArea.value = _matchDropdownOption(injury, injuryAreas);
    if (injuryArea.value == 'Other (Type below)') {
      otherInjuryController.text = data['otherInjury']?.toString() ?? injury;
    } else {
      otherInjuryController.clear();
    }

    symptoms.value = _matchDropdownOption(symptom, commonSymptoms);
    if (symptoms.value == 'Other (Type below)') {
      otherSymptomController.text = data['otherSymptom']?.toString() ?? symptom;
    } else {
      otherSymptomController.clear();
    }

    final String consciousnessValue =
        data['consciousness']?.toString().toLowerCase() ?? '';
    consciousness.value =
        consciousnessValue.contains('unconscious')
            ? 'UNCONSCIOUS'
            : 'CONSCIOUS';

    final String conditionValue =
        data['patientCondition']?.toString().toLowerCase() ?? '';
    patientCondition.value =
        conditionValue.contains('critical') ? 'CRITICAL' : 'STABLE';

    final String pupilValue =
        data['pupilResponse']?.toString().toLowerCase() ?? '';
    pupilResponse.value =
        pupilValue.contains('dilated') || pupilValue.contains('sluggish')
            ? 'DILATED / SLUGGISH'
            : 'NORMAL';

    pulseController.text = _extractNumeric(data['pulse']?.toString() ?? '');
    bpController.text = data['bp']?.toString() ?? '';
    spo2Controller.text = _extractNumeric(data['spo2']?.toString() ?? '');

    // 🏥 ALLERGIES & MEDICATIONS - Dropdown Matching
    String allergiesData = data['allergies']?.toString() ?? '';
    allergiesValue.value = _matchDropdownOption(
      allergiesData,
      allergiesOptions,
    );
    allergiesController.text = allergiesValue.value;

    String medicationsData = data['medications']?.toString() ?? '';
    medicationsValue.value = _matchDropdownOption(
      medicationsData,
      medicationsOptions,
    );
    medicationsController.text = medicationsValue.value;

    // 🏥 Extract pre-arrival medication readiness
    String medicationReadinessData =
        data['preArrivalMedicationReadiness']?.toString() ?? '';
    preArrivalMedicationReadinessValue.value = _matchDropdownOption(
      medicationReadinessData,
      preArrivalMedicationReadinessOptions,
    );

    final String genderValue = data['gender']?.toString().toLowerCase() ?? '';
    gender.value =
        genderValue.contains('female')
            ? 'Female'
            : genderValue.contains('male')
            ? 'Male'
            : genderValue.contains('non-binary') ||
                genderValue.contains('other')
            ? 'Non-Binary / Other'
            : '';

    ageController.text = _extractNumeric(data['age']?.toString() ?? '');
    nameController.text = data['name']?.toString() ?? '';
  }

  String _matchDropdownOption(String raw, List<String> options) {
    String normalized = raw.toLowerCase().trim();
    if (normalized.isEmpty)
      return options.first; // Return first option (usually "None")

    // 🏥 MEDICAL SYNONYM DICTIONARY FOR INTELLIGENT MATCHING
    final Map<String, String> medicalSynonyms = {
      // Cardiac Synonyms
      'heart': 'cardiac',
      'cardiac': 'cardiac',
      'chest pain': 'cardiac',
      'chest pressure': 'cardiac',
      'heart attack': 'cardiac',
      'mi': 'cardiac',
      'myocardial': 'cardiac',
      'angina': 'cardiac',
      'palpitations': 'cardiac',
      'arrhythmia': 'cardiac',
      'hypertension': 'cardiac',
      'high blood': 'cardiac',
      'hbp': 'cardiac',
      'pacemaker': 'cardiac',
      'defibrillator': 'cardiac',
      'valve': 'cardiac',
      'valvular': 'cardiac',

      // Respiratory Synonyms
      'lung': 'respiratory',
      'respiratory': 'respiratory',
      'asthma': 'respiratory',
      'breathing': 'respiratory',
      'shortness of breath': 'respiratory',
      'sob': 'respiratory',
      'dyspnea': 'respiratory',
      'copd': 'respiratory',
      'bronchitis': 'respiratory',
      'emphysema': 'respiratory',
      'apnea': 'respiratory',
      'pneumonia': 'respiratory',
      'tb': 'respiratory',
      'tuberculosis': 'respiratory',
      'wheeze': 'respiratory',
      'pulmonary': 'respiratory',
      'cough': 'respiratory',

      // Metabolic Synonyms
      'sugar': 'metabolic',
      'diabetes': 'metabolic',
      'thyroid': 'metabolic',
      'kidney': 'metabolic',
      'renal': 'metabolic',
      'liver': 'metabolic',
      'hepatic': 'metabolic',
      'cholesterol': 'metabolic',
      'lipid': 'metabolic',
      'obesity': 'metabolic',
      'overweight': 'metabolic',
      'metabolic': 'metabolic',
      'endocrine': 'metabolic',

      // Pre-Arrival Medication Readiness
      'medication': 'medications',
      'meds': 'medications',
      'npo': 'NPO',
      'nil per os': 'NPO',
      'iv': 'IV',
      'intravenous': 'IV',
      'access': 'access',
      'available': 'available',
      'aware': 'aware',
      'unknown': 'unknown',
      'not sure': 'unknown',
    };

    // Check for exact matches first
    for (final option in options) {
      final candidate = option.toLowerCase();
      if (candidate == normalized) {
        return option;
      }
    }

    // Check for synonym matches
    for (final option in options) {
      final candidate = option.toLowerCase();

      // Check if normalized input contains option or vice versa
      if (normalized.contains(candidate) || candidate.contains(normalized)) {
        return option;
      }

      // Check if synonyms match
      for (final entry in medicalSynonyms.entries) {
        if (normalized.contains(entry.key)) {
          final synonym = entry.value;
          if (candidate.contains(synonym) || synonym == candidate) {
            return option;
          }
        }
      }
    }

    // Return first option as default (usually "None" or better match)
    return options.first;
  }

  String _extractNumeric(String raw) {
    final match = RegExp(r'\d+(?:\/\d+)?').firstMatch(raw);
    return match?.group(0) ?? '';
  }

  // ==========================================
  // 🛡️ VALIDATE & BRIDGE TO STEP 2
  // ==========================================
  void validateAndProceedToStep2() {
    if (accidentType.value.isEmpty ||
        consciousness.value.isEmpty ||
        patientCondition.value.isEmpty) {
      Get.snackbar(
        'missing_data'.tr,
        'patient_required_fields'.tr,
        backgroundColor: const Color(0xFFD32F2F),
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
      return;
    }
    if (livePhotoPath.value.isEmpty) {
      Get.snackbar(
        'photo_required'.tr,
        'photo_required_message'.tr,
        backgroundColor: const Color(0xFFD32F2F),
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
      return;
    }

    if (accidentType.value == "Other (Type below)" &&
        otherAccidentController.text.trim().isEmpty) {
      Get.snackbar(
        'input_required'.tr,
        'custom_accident_required'.tr,
        backgroundColor: const Color(0xFFD32F2F),
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
      return;
    }
    if (injuryArea.value == "Other (Type below)" &&
        otherInjuryController.text.trim().isEmpty) {
      Get.snackbar(
        'input_required'.tr,
        'custom_injury_required'.tr,
        backgroundColor: const Color(0xFFD32F2F),
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
      return;
    }
    if (symptoms.value == "Other (Type below)" &&
        otherSymptomController.text.trim().isEmpty) {
      Get.snackbar(
        'input_required'.tr,
        'custom_symptom_required'.tr,
        backgroundColor: const Color(0xFFD32F2F),
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
      return;
    }

    Get.to(
      () => const AiTriageStep2View(),
      transition: Transition.rightToLeftWithFade,
      duration: const Duration(milliseconds: 400),
    );
  }
}
