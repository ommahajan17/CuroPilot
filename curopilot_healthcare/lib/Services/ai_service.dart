import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:http/http.dart' as http;

// 🔥 Must be top-level for Isolate compute to prevent main-thread freezing
Map<String, dynamic> _parseJsonInBackground(String responseBody) {
  return jsonDecode(responseBody);
}

class AiService {
  // ======================================================================
  // 1. AI CLINICAL TRIAGE
  // ======================================================================
  static Future<Map<String, dynamic>> analyzePatientData(
    Map<String, dynamic> patientData,
  ) async {
    final String geminiKey = dotenv.env['GEMINI_API_KEY'] ?? '';
    final String groqKey = dotenv.env['GROQ_API_KEY'] ?? '';

    debugPrint("\n=========================================");
    debugPrint("🤖 AI SERVICE INITIATED: WATERFALL PROTOCOL");

    final systemPrompt = '''
    You are the CuroPilot Clinical Triage AI. Analyze the patient data and return ONLY a valid JSON object.
    
    Required JSON Structure:
    {
      "severityCode": "RED" | "YELLOW" | "GREEN",
      "severityLabel": "CRITICAL CONDITION" | "SERIOUS CONDITION" | "STABLE CONDITION",
      "icuRequired": true | false,
      "ventilatorRequired": true | false,
      "recommendedDepartment": "String (e.g., Trauma Surgery, Neurology)",
      "reasoning": ["Bullet 1", "Bullet 2", "Bullet 3"]
    }
    Data: ${jsonEncode(patientData)}
    ''';

    // 🚀 TIER 1: GEMINI 1.5 FLASH (Primary Engine)
    try {
      debugPrint("⏳ TIER 1: ATTEMPTING GEMINI 1.5 FLASH...");
      if (geminiKey.isEmpty) throw Exception("GEMINI_API_KEY is missing.");

      final model = GenerativeModel(
        model:
            'gemini-3-flash-preview', // The standard, stable production string
        apiKey: geminiKey,
      );

      final response = await model
          .generateContent([Content.text(systemPrompt)])
          .timeout(const Duration(seconds: 15)); // Relaxed 15s timeout

      String cleanText =
          response.text!.replaceAll(RegExp(r'```json|```'), '').trim();
      return await compute(_parseJsonInBackground, cleanText);
    } catch (e1) {
      debugPrint("⚠️ TIER 1 (GEMINI) FAILED: $e1");

      // 🛡️ TIER 2: GROQ LLAMA 3.3 (Fallback Engine)
      try {
        debugPrint("⏳ TIER 2: ATTEMPTING GROQ LLAMA 3.3...");
        if (groqKey.isEmpty) throw Exception("GROQ_API_KEY is missing.");

        final groqResponse = await http
            .post(
              Uri.parse('https://api.groq.com/openai/v1/chat/completions'),
              headers: {
                'Authorization': 'Bearer $groqKey',
                'Content-Type': 'application/json',
              },
              body: jsonEncode({
                "model": "llama-3.3-70b-versatile",
                "messages": [
                  {"role": "system", "content": systemPrompt},
                ],
                "temperature": 0.1,
                "response_format": {"type": "json_object"},
              }),
            )
            .timeout(const Duration(seconds: 10));

        if (groqResponse.statusCode == 200) {
          final data = jsonDecode(groqResponse.body);
          String groqOutput = data['choices'][0]['message']['content'];
          return await compute(_parseJsonInBackground, groqOutput);
        } else {
          throw Exception("Groq HTTP Error: ${groqResponse.statusCode}");
        }
      } catch (e2) {
        debugPrint("⚠️ TIER 2 (GROQ) FAILED: $e2");

        // ❌ FAILSAFE: INSTANT LOCAL DATA
        debugPrint("❌ TOTAL AI FAILURE. EXECUTING LOCAL FAILSAFE...");
        return {
          "severityCode": "YELLOW",
          "severityLabel": "SERIOUS CONDITION",
          "icuRequired": true,
          "ventilatorRequired": false,
          "recommendedDepartment": "Emergency ER",
          "reasoning": [
            "Cloud AI Services unreachable due to network loss.",
            "Executing local failsafe protocols.",
            "Proceed with standard trauma protocols and physical assessment.",
          ],
        };
      }
    }
  }

  // ======================================================================
  // 2. MANUAL OVERRIDE JUSTIFICATION
  // ======================================================================
  static Future<List<String>> justifyManualOverride({
    required Map<String, dynamic> originalData,
    required String newLevel,
    required bool newIcu,
    required String newDept,
  }) async {
    final String geminiKey = dotenv.env['GEMINI_API_KEY'] ?? '';
    final String groqKey = dotenv.env['GROQ_API_KEY'] ?? '';

    final prompt = '''
    The paramedic manually overrode the AI triage.
    Incident: ${originalData['accidentType']}, Injury: ${originalData['injuryArea']}, Symptoms: ${originalData['symptoms']}.
    New manual triage: Severity: $newLevel, ICU Needed: $newIcu, Target Dept: $newDept.
    Write exactly 3 short medical bullet points justifying this physical on-scene decision.
    Return ONLY JSON: {"reasoning": ["point 1", "point 2", "point 3"]}
    ''';

    // 🚀 TIER 1: GEMINI
    try {
      if (geminiKey.isEmpty) throw Exception("Key missing");
      final model = GenerativeModel(
        model: 'gemini-1.5-flash',
        apiKey: geminiKey,
      );
      final response = await model
          .generateContent([Content.text(prompt)])
          .timeout(const Duration(seconds: 10));
      String cleanText =
          response.text!.replaceAll(RegExp(r'```json|```'), '').trim();
      final output = jsonDecode(cleanText);
      return List<String>.from(output['reasoning']);
    } catch (e1) {
      // 🛡️ TIER 2: GROQ
      try {
        final groqResponse = await http
            .post(
              Uri.parse('https://api.groq.com/openai/v1/chat/completions'),
              headers: {
                'Authorization': 'Bearer $groqKey',
                'Content-Type': 'application/json',
              },
              body: jsonEncode({
                "model": "llama-3.3-70b-versatile",
                "messages": [
                  {"role": "system", "content": prompt},
                ],
                "temperature": 0.2,
                "response_format": {"type": "json_object"},
              }),
            )
            .timeout(const Duration(seconds: 8));

        if (groqResponse.statusCode == 200) {
          final data = jsonDecode(groqResponse.body);
          final output = jsonDecode(data['choices'][0]['message']['content']);
          return List<String>.from(output['reasoning']);
        }
        throw Exception("API Error");
      } catch (e2) {
        return [
          "Paramedic physical assessment warranted override.",
          "Patient condition visibly aligns with $newLevel protocol.",
          "Direct routing to $newDept initiated.",
        ];
      }
    }
  }

  // ======================================================================
  // 3. CHATBOT ASSISTANT
  // ======================================================================
  static Future<Map<String, dynamic>> extractPatientIntakeFields(
    String transcript,
  ) async {
    final String openaiKey = dotenv.env['AI_API_KEY'] ?? '';
    final String geminiKey = dotenv.env['GEMINI_API_KEY'] ?? '';
    final String groqKey = dotenv.env['GROQ_API_KEY'] ?? '';

    final String prompt =
        '''You are CuroPilot's emergency intake extractor. Interpret the spoken report and return EXACTLY one valid JSON object with the following keys:
{
  "accidentType": "String",
  "injuryArea": "String",
  "symptoms": "String",
  "otherAccident": "String",
  "otherInjury": "String",
  "otherSymptom": "String",
  "consciousness": "UNCONSCIOUS" | "CONSCIOUS",
  "patientCondition": "CRITICAL" | "STABLE",
  "pupilResponse": "NORMAL" | "DILATED / SLUGGISH",
  "pulse": "String",
  "bp": "String",
  "spo2": "String",
  "allergies": "String",
  "medications": "String",
  "medicalHistory": "String",
  "gender": "String",
  "age": "String"
}

If the spoken report uses any language, understand it and map the result into these English keys. If the value cannot be precisely determined, return an empty string for that field.

Patient report:
"""
$transcript
"""
''';

    // 🚀 Primary AI: OpenAI with the user-provided AI_API_KEY
    if (openaiKey.isNotEmpty) {
      try {
        final response = await http
            .post(
              Uri.parse('https://api.openai.com/v1/chat/completions'),
              headers: {
                'Authorization': 'Bearer $openaiKey',
                'Content-Type': 'application/json',
              },
              body: jsonEncode({
                'model': 'gpt-4o-mini',
                'messages': [
                  {
                    'role': 'system',
                    'content': 'You are an emergency medical intake parser.',
                  },
                  {'role': 'user', 'content': prompt},
                ],
                'temperature': 0.0,
                'max_tokens': 500,
                'top_p': 1.0,
              }),
            )
            .timeout(const Duration(seconds: 15));

        if (response.statusCode == 200) {
          final body = jsonDecode(response.body);
          final String content =
              body['choices'][0]['message']['content'] as String;
          final String cleanText =
              content.replaceAll(RegExp(r'```json|```'), '').trim();
          return await compute(_parseJsonInBackground, cleanText);
        }
        throw Exception('OpenAI parser status ${response.statusCode}');
      } catch (e1) {
        debugPrint('⚠️ OPENAI PARSER FAILED: $e1');
      }
    }

    // 🛡️ Fallback 1: Gemini
    if (geminiKey.isNotEmpty) {
      try {
        final model = GenerativeModel(
          model: 'gemini-1.5-flash',
          apiKey: geminiKey,
        );

        final response = await model
            .generateContent([Content.text(prompt)])
            .timeout(const Duration(seconds: 15));

        String cleanText =
            response.text!.replaceAll(RegExp(r'```json|```'), '').trim();
        return await compute(_parseJsonInBackground, cleanText);
      } catch (e2) {
        debugPrint('⚠️ GEMINI PARSER FAILED: $e2');
      }
    }

    // 🛡️ Fallback 2: GROQ
    if (groqKey.isNotEmpty) {
      try {
        final groqResponse = await http
            .post(
              Uri.parse('https://api.groq.com/openai/v1/chat/completions'),
              headers: {
                'Authorization': 'Bearer $groqKey',
                'Content-Type': 'application/json',
              },
              body: jsonEncode({
                'model': 'llama-3.3-70b-versatile',
                'messages': [
                  {'role': 'system', 'content': prompt},
                ],
                'temperature': 0.0,
                'response_format': {'type': 'json_object'},
              }),
            )
            .timeout(const Duration(seconds: 15));

        if (groqResponse.statusCode == 200) {
          final data = jsonDecode(groqResponse.body);
          final String groqOutput = data['choices'][0]['message']['content'];
          return await compute(_parseJsonInBackground, groqOutput);
        }
        throw Exception('Groq parser status ${groqResponse.statusCode}');
      } catch (e3) {
        debugPrint('⚠️ GROQ PARSER FAILED: $e3');
      }
    }

    // ❌ Final failsafe: return a safe structure so the form remains editable
    return {
      'accidentType': 'Other (Type below)',
      'injuryArea': 'Other (Type below)',
      'symptoms': 'Other (Type below)',
      'otherAccident': transcript,
      'otherInjury': '',
      'otherSymptom': '',
      'consciousness': 'CONSCIOUS',
      'patientCondition': 'STABLE',
      'pupilResponse': 'NORMAL',
      'pulse': '',
      'bp': '',
      'spo2': '',
      'allergies': '',
      'medications': '',
      'medicalHistory': '',
      'gender': '',
      'age': '',
    };
  }

  // ======================================================================
  // 3. CHATBOT ASSISTANT
  // ======================================================================
  static Future<String> askAssistant(
    String userQuery,
    List<Map<String, String>> chatHistory,
  ) async {
    final String geminiKey = dotenv.env['GEMINI_API_KEY'] ?? '';
    final String groqKey = dotenv.env['GROQ_API_KEY'] ?? '';

    final String systemRules =
        '''You are the CuroPilot AI Assistant, an emergency medical protocol guide.
    BEHAVIOR RULES:
    1. GREETINGS: If the user says "Hi" or thanks you, respond politely and briefly. 
    2. RESTRICTION: For all other questions, you MUST ONLY answer questions about emergency medicine, trauma, and triage.
    3. NO MARKDOWN ALLOWED. Do not use asterisks (* or **) or bolding.
    4. NO EMOJIS ALLOWED. Do not use any emojis whatsoever.
    5. Use simple, plain text. Use standard dashes (-) for bullet points. Keep answers short and safe.
    ''';

    // 🚀 TIER 1: GEMINI
    try {
      if (geminiKey.isEmpty) throw Exception("Key missing");
      final model = GenerativeModel(
        model: 'gemini-1.5-flash',
        apiKey: geminiKey,
        systemInstruction: Content.system(systemRules),
      );

      // Convert local history to Gemini history format
      List<Content> history =
          chatHistory.map((msg) {
            return Content(msg['role'] == 'user' ? 'user' : 'model', [
              TextPart(msg['content']!),
            ]);
          }).toList();

      final chat = model.startChat(history: history);
      final response = await chat
          .sendMessage(Content.text(userQuery))
          .timeout(const Duration(seconds: 15));

      return response.text?.trim() ?? "No response generated.";
    } catch (e1) {
      // 🛡️ TIER 2: GROQ
      try {
        List<Map<String, dynamic>> messages = [
          {"role": "system", "content": systemRules},
        ];
        messages.addAll(chatHistory);
        messages.add({"role": "user", "content": userQuery});

        final groqResponse = await http
            .post(
              Uri.parse('https://api.groq.com/openai/v1/chat/completions'),
              headers: {
                'Authorization': 'Bearer $groqKey',
                'Content-Type': 'application/json',
              },
              body: jsonEncode({
                "model": "llama-3.3-70b-versatile",
                "messages": messages,
                "temperature": 0.3,
              }),
            )
            .timeout(const Duration(seconds: 10));

        if (groqResponse.statusCode == 200) {
          final data = jsonDecode(groqResponse.body);
          return data['choices'][0]['message']['content'].trim();
        } else {
          throw Exception("Groq Chat API Failed");
        }
      } catch (e2) {
        debugPrint("🤖 Chatbot LLM Error: $e2");
        return "Network instability detected. Unable to fetch protocol at this moment. Please check your connection.";
      }
    }
  }
}
