import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

/// 🏥 AI INTAKE SERVICE with Waterfall Model
/// Extracts patient intake fields from multi-language voice transcripts
/// Waterfall: Primary → Gemini → GROQ
class AiIntakeService {
  static const String _timeoutSeconds = '30';

  /// 🎤 EXTRACT PATIENT INTAKE FIELDS FROM VOICE TRANSCRIPT
  /// Supports multi-language input and returns structured healthcare data
  static Future<Map<String, dynamic>> extractPatientIntakeFields(
    String transcript,
  ) async {
    if (transcript.trim().isEmpty) {
      return _getEmptyResponse();
    }

    try {
      // 1️⃣ TRY PRIMARY: Custom AI API
      final primaryResult = await _tryPrimaryAI(transcript);
      if (_isValidExtraction(primaryResult)) {
        return primaryResult;
      }

      // 2️⃣ TRY SECONDARY: Google Gemini
      final geminiResult = await _tryGemini(transcript);
      if (_isValidExtraction(geminiResult)) {
        return geminiResult;
      }

      // 3️⃣ TRY TERTIARY: GROQ (Fastest)
      final groqResult = await _tryGroq(transcript);
      if (_isValidExtraction(groqResult)) {
        return groqResult;
      }

      // Fallback: Return empty with transcript
      return {
        ..._getEmptyResponse(),
        'transcript': transcript,
        'error': 'AI unavailable. Please review and fill manually.',
      };
    } catch (e) {
      print('❌ AiIntakeService Error: $e');
      return _getEmptyResponse();
    }
  }

  /// 🔴 PRIMARY: User's Custom API
  static Future<Map<String, dynamic>> _tryPrimaryAI(String transcript) async {
    try {
      final apiKey = dotenv.env['AI_API_KEY'];
      if (apiKey == null || apiKey.isEmpty) return {};

      final response = await http
          .post(
            Uri.parse('https://api.openai.com/v1/chat/completions'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $apiKey',
            },
            body: jsonEncode({
              'model': 'gpt-3.5-turbo',
              'messages': [
                {
                  'role': 'system',
                  'content': _getSystemInstructions(), // Healthcare-specific
                },
                {'role': 'user', 'content': _buildIntakePrompt(transcript)},
              ],
              'temperature': 0.2, // Low temp for consistency
              'max_tokens': 600,
              'response_format': {'type': 'json_object'},
            }),
          )
          .timeout(Duration(seconds: int.parse(_timeoutSeconds)));

      if (response.statusCode == 200) {
        return _parseOpenAiResponse(response.body);
      }
      return {};
    } catch (e) {
      print('⚠️ Primary AI failed: $e');
      return {};
    }
  }

  /// 🔵 SECONDARY: Google Gemini
  static Future<Map<String, dynamic>> _tryGemini(String transcript) async {
    try {
      final apiKey = dotenv.env['GEMINI_API_KEY'];
      if (apiKey == null || apiKey.isEmpty) return {};

      final prompt =
          '${_getSystemInstructions()}\n\n${_buildIntakePrompt(transcript)}';

      final response = await http
          .post(
            Uri.parse(
              'https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent?key=$apiKey',
            ),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'contents': [
                {
                  'parts': [
                    {'text': prompt},
                  ],
                },
              ],
              'generationConfig': {'temperature': 0.2, 'maxOutputTokens': 600},
            }),
          )
          .timeout(Duration(seconds: int.parse(_timeoutSeconds)));

      if (response.statusCode == 200) {
        return _parseGeminiResponse(response.body);
      }
      return {};
    } catch (e) {
      print('⚠️ Gemini failed: $e');
      return {};
    }
  }

  /// 🚀 TERTIARY: GROQ (Ultra-Fast)
  static Future<Map<String, dynamic>> _tryGroq(String transcript) async {
    try {
      final apiKey = dotenv.env['GROQ_API_KEY'];
      if (apiKey == null || apiKey.isEmpty) return {};

      final response = await http
          .post(
            Uri.parse('https://api.groq.com/openai/v1/chat/completions'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $apiKey',
            },
            body: jsonEncode({
              'model': 'mixtral-8x7b-32768',
              'messages': [
                {'role': 'system', 'content': _getSystemInstructions()},
                {'role': 'user', 'content': _buildIntakePrompt(transcript)},
              ],
              'temperature': 0.2,
              'max_tokens': 600,
            }),
          )
          .timeout(Duration(seconds: int.parse(_timeoutSeconds)));

      if (response.statusCode == 200) {
        return _parseOpenAiResponse(response.body);
      }
      return {};
    } catch (e) {
      print('⚠️ GROQ failed: $e');
      return {};
    }
  }

  /// 📋 HEALTHCARE-SPECIFIC SYSTEM INSTRUCTIONS - Multi-language Support
  static String _getSystemInstructions() {
    return '''You are an expert emergency medical triage AI specialized in clinical patient intake.
Your role: Extract structured health data from patient descriptions in ANY LANGUAGE with intelligent inference.

CRITICAL RULES:
1. Return ONLY valid JSON - no markdown, no code blocks, no extra text
2. Use empty string "" for unknown values (NEVER null)
3. Parse medical terminology accurately across languages
4. MULTI-LANGUAGE: Detect language and process intelligently (English, Spanish, French, German, Hindi, Arabic, etc.)
5. Extract numeric values where possible (age, vitals)
6. INTELLIGENT INFERENCE: If pain/trauma mentioned → likely CONSCIOUS; if bleeding → likely CRITICAL; if breathing issues → respiratory history
7. Be conservative with severity assessments
8. Focus on observable/reported symptoms only
9. Match free-text medical terminology to medical history categories (not just exact matches)
10. Return confidence level in extraction quality

MEDICAL HISTORY SMART MATCHING:
- Cardiac: "heart", "chest pain", "cardiac", "hypertension", "pressure", "palpitations", "arrhythmia", "heart attack", "MI", "angina"
- Respiratory: "lung", "asthma", "breathing", "respiratory", "COPD", "shortness of breath", "dyspnea", "pneumonia", "TB", "wheeze"
- Metabolic: "sugar", "diabetes", "thyroid", "kidney", "liver", "cholesterol", "obesity", "metabolic"

OUTPUT FORMAT (ALWAYS use this exact structure):
{
  "accidentType": "specific incident type or empty",
  "injuryArea": "affected body region or empty",
  "symptoms": "primary presenting symptoms or empty",
  "consciousness": "CONSCIOUS, UNCONSCIOUS, or empty",
  "patientCondition": "CRITICAL, STABLE, or empty",
  "pupilResponse": "NORMAL, DILATED, SLUGGISH, or empty",
  "pulse": "numeric heart rate or empty",
  "bp": "systolic/diastolic format or empty",
  "spo2": "oxygen saturation percentage or empty",
  "allergies": "known allergies or empty",
  "medications": "current medications or empty",
  "medicalHistoryCardiac": "cardiac conditions detected or empty",
  "medicalHistoryRespiratory": "respiratory conditions detected or empty",
  "medicalHistoryMetabolic": "metabolic/endocrine conditions detected or empty",
  "preArrivalMedicationReadiness": "medication prep status (e.g., NPO status, IV access needed, medications available) or empty",
  "gender": "Male, Female, Other, or empty",
  "age": "numeric age or empty",
  "name": "patient name or empty",
  "confidence": "HIGH, MEDIUM, or LOW - based on data completeness",
  "detectedLanguage": "detected language code (en, es, fr, de, hi, ar, etc.)"
}''';
  }

  /// 🎤 BUILD INTAKE EXTRACTION PROMPT
  static String _buildIntakePrompt(String transcript) {
    return '''Extract ONLY the medical data from this patient transcript. Be precise but conservative.
If information is unclear or not mentioned, leave field empty.

TRANSCRIPT:
"$transcript"

Return the JSON structure with extracted values.''';
  }

  /// 📊 PARSE OPENAI RESPONSE
  static Map<String, dynamic> _parseOpenAiResponse(String responseBody) {
    try {
      final data = jsonDecode(responseBody);
      final content = data['choices']?[0]?['message']?['content'] ?? '';
      return _extractAndValidateJson(content);
    } catch (e) {
      print('OpenAI parse error: $e');
      return {};
    }
  }

  /// 📊 PARSE GEMINI RESPONSE
  static Map<String, dynamic> _parseGeminiResponse(String responseBody) {
    try {
      final data = jsonDecode(responseBody);
      final content =
          data['candidates']?[0]?['content']?['parts']?[0]?['text'] ?? '';
      return _extractAndValidateJson(content);
    } catch (e) {
      print('Gemini parse error: $e');
      return {};
    }
  }

  /// 🔍 EXTRACT AND VALIDATE JSON
  static Map<String, dynamic> _extractAndValidateJson(String content) {
    try {
      // Remove markdown code blocks if present
      String cleaned =
          content
              .replaceAll(RegExp(r'```json\s*'), '')
              .replaceAll(RegExp(r'```\s*'), '')
              .trim();

      // Extract JSON object
      final jsonMatch = RegExp(r'\{[\s\S]*\}').firstMatch(cleaned);
      if (jsonMatch == null) return {};

      final jsonStr = jsonMatch.group(0) ?? '{}';
      return jsonDecode(jsonStr);
    } catch (e) {
      print('JSON extraction error: $e');
      return {};
    }
  }

  /// ✅ VALIDATE EXTRACTION QUALITY
  static bool _isValidExtraction(Map<String, dynamic> data) {
    if (data.isEmpty) return false;

    // At least some clinical data should be extracted
    final hasData = data.values.any((v) => v.toString().isNotEmpty);
    return hasData;
  }

  /// 📭 EMPTY RESPONSE TEMPLATE
  static Map<String, dynamic> _getEmptyResponse() {
    return {
      'accidentType': '',
      'injuryArea': '',
      'symptoms': '',
      'consciousness': '',
      'patientCondition': '',
      'pupilResponse': '',
      'pulse': '',
      'bp': '',
      'spo2': '',
      'allergies': '',
      'medications': '',
      'medicalHistoryCardiac': '',
      'medicalHistoryRespiratory': '',
      'medicalHistoryMetabolic': '',
      'preArrivalMedicationReadiness': '',
      'gender': '',
      'age': '',
      'name': '',
      'confidence': 'MEDIUM',
      'detectedLanguage': 'en',
    };
  }
}
