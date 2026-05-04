import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:flutter_tts/flutter_tts.dart';
import '../Model/emergency_model.dart';
import 'live_active_case_view.dart';

class CaseDetailsView extends StatefulWidget {
  final EmergencyModel caseData;
  final bool isOngoing;

  const CaseDetailsView({
    super.key,
    required this.caseData,
    required this.isOngoing,
  });

  @override
  State<CaseDetailsView> createState() => _CaseDetailsViewState();
}

class _CaseDetailsViewState extends State<CaseDetailsView>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  final FlutterTts _flutterTts = FlutterTts();
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnim = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));
    _animController.forward();

    _initTTS();
  }

  Future<void> _initTTS() async {
    await _flutterTts.setLanguage(_ttsLanguageCode());
    await _flutterTts.setSpeechRate(0.5);
    await _flutterTts.setPitch(1.0);
    _flutterTts.setCompletionHandler(() {
      if (mounted) setState(() => _isPlaying = false);
    });
  }

  Future<void> _toggleVoiceOver() async {
    if (_isPlaying) {
      await _flutterTts.stop();
      setState(() => _isPlaying = false);
    } else {
      setState(() => _isPlaying = true);
      String reportText = """
        ${'clinical_report'.tr} ${'case_id'.tr} ${_shortCaseId(widget.caseData.id)}. 
        Incident Type is ${widget.caseData.accidentType}. 
        Observed Symptoms are ${widget.caseData.symptoms}. 
        Patient is ${widget.caseData.consciousness}.
        Vitals are: Pulse ${widget.caseData.pulse}, BP ${widget.caseData.bp}, Oxygen ${widget.caseData.spo2} percent.
        System Assessment priority is Code ${widget.caseData.triageLevel}.
      """;
      await _flutterTts.speak(reportText);
    }
  }

  @override
  void dispose() {
    _flutterTts.stop();
    _animController.dispose();
    super.dispose();
  }

  DateTime _getISTTime(DateTime time) =>
      time.toUtc().add(const Duration(hours: 5, minutes: 30));

  String _shortCaseId(String id) {
    final cleanId = id.trim();
    if (cleanId.length <= 6) return cleanId.toUpperCase();
    return cleanId.substring(0, 6).toUpperCase();
  }

  String _ttsLanguageCode() {
    final languageCode = Get.locale?.languageCode ?? 'en';
    const supported = {
      'en': 'en-IN',
      'hi': 'hi-IN',
      'mr': 'mr-IN',
      'ta': 'ta-IN',
      'te': 'te-IN',
      'kn': 'kn-IN',
      'ml': 'ml-IN',
      'bn': 'bn-IN',
      'gu': 'gu-IN',
      'pa': 'pa-IN',
    };
    return supported[languageCode] ?? 'en-IN';
  }

  @override
  Widget build(BuildContext context) {
    final Color primaryBlue = const Color(0xFF2E6FF3);
    Color severityColor = Colors.green.shade700;
    if (widget.caseData.triageLevel == "RED")
      severityColor = const Color(0xFFD32F2F);
    if (widget.caseData.triageLevel == "YELLOW")
      severityColor = Colors.orange.shade800;

    List<String> assessmentPoints =
        widget.caseData.triageReason
            .split(' | ')
            .where((s) => s.trim().isNotEmpty)
            .toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FB),
      appBar: AppBar(
        backgroundColor: primaryBlue,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.white,
            size: 20,
          ),
          onPressed: () => Get.back(),
        ),
        title: Column(
          children: [
            Text(
              'case_archive'.tr,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.5,
              ),
            ),
            Text(
              'clinical_report'.tr,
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

      floatingActionButton: FloatingActionButton.extended(
        backgroundColor:
            _isPlaying ? Colors.red.shade600 : Colors.indigo.shade900,
        onPressed: _toggleVoiceOver,
        icon: Icon(
          _isPlaying ? Icons.stop_rounded : Icons.volume_up_rounded,
          color: Colors.white,
        ),
        label: Text(
          _isPlaying ? 'stop'.tr : 'read_aloud'.tr,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),

      body: FadeTransition(
        opacity: _fadeAnim,
        child: SlideTransition(
          position: _slideAnim,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.only(
              left: 20,
              right: 20,
              top: 20,
              bottom: 100,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color:
                          widget.isOngoing
                              ? Colors.red.shade700
                              : Colors.grey.shade700,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: (widget.isOngoing ? Colors.red : Colors.grey)
                              .withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (widget.isOngoing) ...[
                          const Icon(
                            Icons.fiber_manual_record,
                            color: Colors.white,
                            size: 12,
                          ),
                          const SizedBox(width: 6),
                        ],
                        Text(
                          widget.isOngoing
                              ? 'active_emergency'.tr
                              : 'case_archived'.tr,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.5,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 25),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(25),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.grey.shade200),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 15,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Text(
                          'official_clinical_report'.tr,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                            color: Colors.grey.shade500,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 25),

                      _buildReportRow(
                        'case_id'.tr,
                        widget.caseData.id,
                        Icons.tag,
                      ),
                      _buildReportRow(
                        'ambulance_id'.tr,
                        widget.caseData.ambulanceId,
                        Icons.local_shipping_rounded,
                      ),
                      _buildReportRow(
                        'timestamp_ist'.tr,
                        DateFormat(
                          'dd MMM yyyy, hh:mm a',
                        ).format(_getISTTime(widget.caseData.createdAt)),
                        Icons.access_time_rounded,
                      ),

                      const SizedBox(height: 20),
                      Divider(color: Colors.grey.shade100, thickness: 2),
                      const SizedBox(height: 20),

                      _buildSectionTitle('patient_condition'.tr),
                      _buildReportRow(
                        'incident_type'.tr,
                        widget.caseData.accidentType,
                        Icons.warning_amber_rounded,
                      ),
                      _buildReportRow(
                        'injury_area'.tr,
                        widget.caseData.injuryArea,
                        Icons.personal_injury_rounded,
                      ),
                      _buildReportRow(
                        'symptoms'.tr,
                        widget.caseData.symptoms,
                        Icons.sick_rounded,
                      ),
                      _buildReportRow(
                        'consciousness'.tr,
                        widget.caseData.consciousness,
                        Icons.visibility_rounded,
                      ),

                      const SizedBox(height: 20),
                      Divider(color: Colors.grey.shade100, thickness: 2),
                      const SizedBox(height: 20),

                      _buildSectionTitle('initial_vitals'.tr),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildVitalBox(
                            'pulse'.tr,
                            "${widget.caseData.pulse} bpm",
                            Icons.favorite_rounded,
                            Colors.red.shade400,
                          ),
                          _buildVitalBox(
                            "BP",
                            widget.caseData.bp,
                            Icons.compress_rounded,
                            Colors.blue.shade400,
                          ),
                          _buildVitalBox(
                            "SpO2",
                            "${widget.caseData.spo2}%",
                            Icons.air_rounded,
                            Colors.teal.shade400,
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),
                      Divider(color: Colors.grey.shade100, thickness: 2),
                      const SizedBox(height: 20),

                      _buildSectionTitle('system_assessment'.tr),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: severityColor.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: severityColor.withOpacity(0.3),
                            width: 1.5,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.shield_rounded,
                                  color: severityColor,
                                  size: 24,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'code_value'.trParams({
                                    'code': widget.caseData.triageLevel,
                                  }),
                                  style: TextStyle(
                                    color: severityColor,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 1.5,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'clinical_observations'.tr,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 8),
                            ...assessmentPoints.map(
                              (point) => Padding(
                                padding: const EdgeInsets.only(bottom: 6),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.only(
                                        top: 5,
                                        right: 8,
                                      ),
                                      child: Icon(
                                        Icons.circle,
                                        size: 6,
                                        color: Colors.grey.shade700,
                                      ),
                                    ),
                                    Expanded(
                                      child: Text(
                                        point.trim(),
                                        style: TextStyle(
                                          color: Colors.grey.shade800,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          height: 1.4,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 25),
                      _buildSectionTitle('destination_data'.tr),
                      _buildReportRow(
                        'hospital_id'.tr,
                        widget.caseData.hospitalId,
                        Icons.local_hospital_rounded,
                      ),
                      if (!widget.isOngoing && widget.caseData.closedAt != null)
                        _buildReportRow(
                          'handover_ist'.tr,
                          DateFormat(
                            'hh:mm a',
                          ).format(_getISTTime(widget.caseData.closedAt!)),
                          Icons.done_all_rounded,
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: 25),

                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryBlue,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 4,
                    ),
                    onPressed:
                        () => _generateAndDownloadPdfDirectly(widget.caseData),
                    icon: const Icon(
                      Icons.file_download_rounded,
                      size: 22,
                      color: Colors.white,
                    ),
                    label: Text(
                      'save_report_device'.tr,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.0,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                if (widget.isOngoing)
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red.shade700,
                        side: BorderSide(color: Colors.red.shade700, width: 2),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed:
                          () => Get.to(
                            () => LiveActiveCaseView(
                              caseId: widget.caseData.id,
                              hospitalName: widget.caseData.hospitalId,
                              destLat: 0.0,
                              destLng: 0.0,
                            ),
                          ),
                      icon: const Icon(Icons.sensors_rounded),
                      label: Text(
                        'resume_live_operation'.tr,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _generateAndDownloadPdfDirectly(EmergencyModel data) async {
    try {
      final pdf = pw.Document();
      final PdfColor primaryPdfColor = PdfColor.fromHex('#2E6FF3');
      final PdfColor severityPdfColor =
          data.triageLevel == 'RED'
              ? PdfColors.red800
              : (data.triageLevel == 'YELLOW'
                  ? PdfColors.orange800
                  : PdfColors.green800);

      List<String> points =
          data.triageReason
              .split(' | ')
              .where((s) => s.trim().isNotEmpty)
              .toList();

      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(40),
          build: (pw.Context context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      "CUROPILOT",
                      style: pw.TextStyle(
                        fontSize: 28,
                        fontWeight: pw.FontWeight.bold,
                        color: primaryPdfColor,
                      ),
                    ),
                    pw.Text(
                      "CLINICAL REPORT",
                      style: pw.TextStyle(
                        fontSize: 14,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.grey700,
                      ),
                    ),
                  ],
                ),
                pw.SizedBox(height: 10),
                pw.Divider(thickness: 2, color: primaryPdfColor),
                pw.SizedBox(height: 20),

                pw.Container(
                  padding: const pw.EdgeInsets.all(15),
                  decoration: pw.BoxDecoration(
                    color: PdfColors.grey100,
                    borderRadius: const pw.BorderRadius.all(
                      pw.Radius.circular(8),
                    ),
                  ),
                  child: pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(
                            "Case ID: ${data.id}",
                            style: pw.TextStyle(
                              fontSize: 14,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                          pw.SizedBox(height: 5),
                          pw.Text(
                            "Ambulance ID: ${data.ambulanceId}",
                            style: const pw.TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.end,
                        children: [
                          pw.Text(
                            "Date (IST): ${DateFormat('dd MMM yyyy - hh:mm a').format(_getISTTime(data.createdAt))}",
                            style: pw.TextStyle(
                              fontSize: 12,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                          pw.SizedBox(height: 5),
                          pw.Text(
                            "Destination: ${data.hospitalId}",
                            style: const pw.TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                pw.SizedBox(height: 30),

                pw.Text(
                  "PATIENT CONDITION & ASSESSMENT",
                  style: pw.TextStyle(
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                    color: primaryPdfColor,
                  ),
                ),
                pw.SizedBox(height: 10),
                pw.Table(
                  border: pw.TableBorder.all(color: PdfColors.grey300),
                  children: [
                    _buildPdfTableRow("Incident Type", data.accidentType),
                    _buildPdfTableRow("Primary Injury Area", data.injuryArea),
                    _buildPdfTableRow("Observed Symptoms", data.symptoms),
                    _buildPdfTableRow(
                      "Consciousness Level",
                      data.consciousness,
                    ),
                    _buildPdfTableRow(
                      "General Condition",
                      data.patientCondition,
                    ),
                  ],
                ),
                pw.SizedBox(height: 30),

                pw.Text(
                  "INITIAL VITALS",
                  style: pw.TextStyle(
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                    color: primaryPdfColor,
                  ),
                ),
                pw.SizedBox(height: 10),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    _buildPdfVitalBox("Pulse", "${data.pulse} bpm"),
                    _buildPdfVitalBox("Blood Pressure", data.bp),
                    _buildPdfVitalBox("Oxygen (SpO2)", "${data.spo2}%"),
                  ],
                ),
                pw.SizedBox(height: 30),

                pw.Text(
                  "SYSTEM ASSESSMENT PROTOCOL",
                  style: pw.TextStyle(
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                    color: primaryPdfColor,
                  ),
                ),
                pw.SizedBox(height: 10),
                pw.Container(
                  width: double.infinity,
                  padding: const pw.EdgeInsets.all(15),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: severityPdfColor, width: 2),
                    borderRadius: const pw.BorderRadius.all(
                      pw.Radius.circular(8),
                    ),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        "PRIORITY: CODE ${data.triageLevel}",
                        style: pw.TextStyle(
                          fontSize: 16,
                          fontWeight: pw.FontWeight.bold,
                          color: severityPdfColor,
                        ),
                      ),
                      pw.SizedBox(height: 10),
                      pw.Text(
                        "Clinical Observations:",
                        style: pw.TextStyle(
                          fontWeight: pw.FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      pw.SizedBox(height: 5),
                      ...points.map(
                        (p) => pw.Bullet(
                          text: p.trim(),
                          style: const pw.TextStyle(
                            fontSize: 12,
                            lineSpacing: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      );

      final bytes = await pdf.save();

      // ✅ SIMPLIFIED: Direct system Downloads folder (NO nested subfolders)
      final fileName = 'CuroPilot_Report_${_shortCaseId(data.id)}.pdf';
      final downloadPath = '/storage/emulated/0/Download/$fileName';
      final file = File(downloadPath);

      // Ensure Downloads directory exists
      final downloadDir = Directory('/storage/emulated/0/Download');
      if (!await downloadDir.exists()) {
        await downloadDir.create(recursive: true);
      }

      await file.writeAsBytes(bytes);

      // ✅ Show in-app snackbar notification at TOP of screen
      Get.snackbar(
        'download_complete'.tr,
        '$fileName downloaded successfully to Downloads folder',
        backgroundColor: Colors.green.shade800,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 4),
        margin: const EdgeInsets.all(10),
        borderRadius: 12,
      );
    } catch (e) {
      debugPrint('PDF Download Error: $e');
      Get.snackbar(
        'download_failed'.tr,
        'check_storage_permissions'.tr,
        backgroundColor: Colors.red.shade800,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
    }
  }

  pw.TableRow _buildPdfTableRow(String label, String value) {
    return pw.TableRow(
      children: [
        pw.Padding(
          padding: const pw.EdgeInsets.all(8),
          child: pw.Text(
            label,
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12),
          ),
        ),
        pw.Padding(
          padding: const pw.EdgeInsets.all(8),
          child: pw.Text(
            value.isEmpty ? 'not_available'.tr : value,
            style: const pw.TextStyle(fontSize: 12),
          ),
        ),
      ],
    );
  }

  pw.Widget _buildPdfVitalBox(String label, String value) {
    return pw.Container(
      width: 130,
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: [
          pw.Text(
            label,
            style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
          ),
          pw.SizedBox(height: 5),
          pw.Text(
            value.isEmpty ? "--" : value,
            style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w900,
          color: Color(0xFF2E6FF3),
          letterSpacing: 1.5,
        ),
      ),
    );
  }

  Widget _buildReportRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: Colors.grey.shade400),
          const SizedBox(width: 10),
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: TextStyle(
                color: Colors.grey.shade500,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? 'not_available'.tr : value,
              style: const TextStyle(
                color: Colors.black87,
                fontSize: 14,
                fontWeight: FontWeight.w700,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVitalBox(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      width: 95,
      padding: const EdgeInsets.symmetric(vertical: 15),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F6FB),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(height: 8),
          Text(
            value.isEmpty ? "--" : value,
            style: const TextStyle(
              color: Colors.black87,
              fontSize: 16,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: Colors.grey.shade500,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.0,
            ),
          ),
        ],
      ),
    );
  }
}
