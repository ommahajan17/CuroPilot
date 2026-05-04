import 'package:cloud_firestore/cloud_firestore.dart';

class EmergencyModel {
  final String id;
  final String ambulanceId;
  final String hospitalId;
  final String assignedTo; // 🔐 USER ID - for user-scoped queries
  final String accidentType;
  final String injuryArea;
  final String symptoms;
  final String consciousness;
  final String patientCondition;
  final String pupilResponse;
  final String pulse;
  final String bp;
  final String spo2;
  final String allergies;
  final String medications;
  // 3 Optional Medical History Fields
  final String medicalHistoryCardiac;
  final String medicalHistoryRespiratory;
  final String medicalHistoryMetabolic;
  // Pre-arrival Medication Readiness
  final String preArrivalMedicationReadiness;
  final String medicalHistory; // Legacy field
  final String livePhotoUrl;
  final String triageLevel;
  final String triageReason;
  // AI Extraction Metadata
  final String aiExtractionConfidence;
  final String detectedLanguage;
  final String status;
  final DateTime createdAt;
  final DateTime? closedAt;

  EmergencyModel({
    required this.id,
    required this.ambulanceId,
    this.hospitalId = '',
    this.assignedTo = '', // 🔐 USER ID
    required this.accidentType,
    required this.injuryArea,
    required this.symptoms,
    required this.consciousness,
    required this.patientCondition,
    required this.pupilResponse,
    required this.pulse,
    required this.bp,
    required this.spo2,
    required this.allergies,
    required this.medications,
    this.medicalHistoryCardiac = '',
    this.medicalHistoryRespiratory = '',
    this.medicalHistoryMetabolic = '',
    this.preArrivalMedicationReadiness = '',
    required this.medicalHistory,
    required this.livePhotoUrl,
    this.triageLevel = '',
    this.triageReason = '',
    this.aiExtractionConfidence = 'MEDIUM',
    this.detectedLanguage = 'en',
    required this.status,
    required this.createdAt,
    this.closedAt,
  });

  factory EmergencyModel.fromMap(Map<String, dynamic> map, String docId) {
    return EmergencyModel(
      id: docId,
      ambulanceId: map['ambulanceId'] ?? '',
      hospitalId: map['hospitalId'] ?? '',
      assignedTo: map['assignedTo'] ?? '', // 🔐 USER ID
      accidentType: map['accidentType'] ?? '',
      injuryArea: map['injuryArea'] ?? '',
      symptoms: map['symptoms'] ?? '',
      consciousness: map['consciousness'] ?? '',
      patientCondition: map['patientCondition'] ?? '',
      pupilResponse: map['pupilResponse'] ?? '',
      pulse: map['pulse'] ?? '',
      bp: map['bp'] ?? '',
      spo2: map['spo2'] ?? '',
      allergies: map['allergies'] ?? '',
      medications: map['medications'] ?? '',
      medicalHistoryCardiac: map['medicalHistoryCardiac'] ?? '',
      medicalHistoryRespiratory: map['medicalHistoryRespiratory'] ?? '',
      medicalHistoryMetabolic: map['medicalHistoryMetabolic'] ?? '',
      preArrivalMedicationReadiness: map['preArrivalMedicationReadiness'] ?? '',
      medicalHistory: map['medicalHistory'] ?? '',
      livePhotoUrl: map['livePhotoUrl'] ?? '',
      triageLevel: map['triageLevel'] ?? '',
      triageReason: map['triageReason'] ?? '',
      aiExtractionConfidence: map['aiExtractionConfidence'] ?? 'MEDIUM',
      detectedLanguage: map['detectedLanguage'] ?? 'en',
      status: map['status'] ?? 'ONGOING',

      // 🔥 CRITICAL FIX: Handles both SQLite (String) and Firebase (Timestamp) perfectly
      createdAt:
          map['createdAt'] is String
              ? DateTime.parse(map['createdAt'])
              : (map['createdAt'] as Timestamp).toDate(),

      closedAt:
          map['closedAt'] != null
              ? (map['closedAt'] is String
                  ? DateTime.parse(map['closedAt'])
                  : (map['closedAt'] as Timestamp).toDate())
              : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'ambulanceId': ambulanceId,
      'hospitalId': hospitalId,
      'assignedTo': assignedTo, // 🔐 USER ID
      'accidentType': accidentType,
      'injuryArea': injuryArea,
      'symptoms': symptoms,
      'consciousness': consciousness,
      'patientCondition': patientCondition,
      'pupilResponse': pupilResponse,
      'pulse': pulse,
      'bp': bp,
      'spo2': spo2,
      'allergies': allergies,
      'medications': medications,
      'medicalHistoryCardiac': medicalHistoryCardiac,
      'medicalHistoryRespiratory': medicalHistoryRespiratory,
      'medicalHistoryMetabolic': medicalHistoryMetabolic,
      'preArrivalMedicationReadiness': preArrivalMedicationReadiness,
      'medicalHistory': medicalHistory,
      'livePhotoUrl': livePhotoUrl,
      'triageLevel': triageLevel,
      'triageReason': triageReason,
      'aiExtractionConfidence': aiExtractionConfidence,
      'detectedLanguage': detectedLanguage,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
      'closedAt': closedAt != null ? Timestamp.fromDate(closedAt!) : null,
    };
  }

  Map<String, dynamic> toCacheMap() {
    return {
      'id': id,
      'ambulanceId': ambulanceId,
      'hospitalId': hospitalId,
      'accidentType': accidentType,
      'injuryArea': injuryArea,
      'symptoms': symptoms,
      'consciousness': consciousness,
      'patientCondition': patientCondition,
      'pupilResponse': pupilResponse,
      'pulse': pulse,
      'bp': bp,
      'spo2': spo2,
      'allergies': allergies,
      'medications': medications,
      'medicalHistory': medicalHistory,
      'livePhotoUrl': livePhotoUrl,
      'triageLevel': triageLevel,
      'triageReason': triageReason,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
      'closedAt': closedAt?.toIso8601String(),
    };
  }
}
