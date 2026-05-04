import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // For Clipboard
import 'package:get/get.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';
import '../Services/ai_service.dart';

class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;

  ChatMessage({
    required this.text,
    required this.isUser,
    required DateTime? time,
  }) : timestamp = time ?? DateTime.now();
}

class AiAssistantController extends GetxController {
  final TextEditingController textController = TextEditingController();
  final ScrollController scrollController = ScrollController();

  // Voice & Audio Instances
  final stt.SpeechToText _speechToText = stt.SpeechToText();
  final FlutterTts _flutterTts = FlutterTts();

  var messages = <ChatMessage>[].obs;
  var isTyping = false.obs;

  // Voice & UI State Observables
  var isListening = false.obs;
  var speakingMessageIndex = (-1).obs;
  var isTextEmpty =
      true.obs; // Tracks if the user is typing to show the Send button

  // Action-oriented, easily understandable Quick Prompts
  final List<String> quickQuestions = [
    "What are the steps for adult CPR?",
    "How do I assess a stroke patient?",
    "What is the protocol for severe burns?",
    "How to treat an anaphylactic shock?",
  ];

  @override
  void onInit() {
    super.onInit();
    _initTts();

    // Listen to text changes to instantly update the Send button UI
    textController.addListener(() {
      isTextEmpty.value = textController.text.trim().isEmpty;
    });
  }

  @override
  void onClose() {
    textController.dispose();
    scrollController.dispose();
    _flutterTts.stop();
    super.onClose();
  }

  // --- TEXT TO SPEECH (TTS) ---
  void _initTts() async {
    await _flutterTts.setLanguage("en-US");
    await _flutterTts.setSpeechRate(0.5);
    await _flutterTts.setVolume(1.0);
    await _flutterTts.setPitch(1.0);

    _flutterTts.setCompletionHandler(() {
      speakingMessageIndex.value = -1;
    });
  }

  Future<void> speakText(String text, int index) async {
    if (speakingMessageIndex.value == index) {
      await _flutterTts.stop();
      speakingMessageIndex.value = -1;
    } else {
      await _flutterTts.stop();
      speakingMessageIndex.value = index;

      // 🔥 SANITIZER: Strictly removes Emojis, URLs, and Markdown before speaking
      String cleanAudioText = text.replaceAll(
        RegExp(r'[^\x00-\x7F]+'),
        '',
      ); // Strips non-ASCII (Emojis)
      cleanAudioText = cleanAudioText.replaceAll(
        RegExp(r'\*\*|\*|-|#'),
        '',
      ); // Strips markdown symbols

      await _flutterTts.speak(cleanAudioText);
    }
  }

  // --- SPEECH TO TEXT (STT) ---
  void toggleListening() async {
    if (!isListening.value) {
      bool available = await _speechToText.initialize(
        onStatus: (status) => debugPrint('STT Status: $status'),
        onError: (error) => debugPrint('STT Error: $error'),
      );
      if (available) {
        isListening.value = true;
        textController.text = ""; // Clear current text for dictation
        _speechToText.listen(
          onResult: (result) {
            textController.text = result.recognizedWords;
          },
          listenFor: const Duration(seconds: 30),
          pauseFor: const Duration(seconds: 3),
        );
      } else {
        Get.snackbar(
          "Microphone Error",
          "Speech recognition permission denied.",
        );
      }
    } else {
      isListening.value = false;
      _speechToText.stop();
    }
  }

  // --- CHAT LOGIC ---
  void sendQuickPrompt(String prompt) {
    textController.text = prompt;
    sendMessage();
  }

  void clearChat() {
    messages.clear();
    _flutterTts.stop();
    speakingMessageIndex.value = -1;
  }

  void copyToClipboard(String text) {
    Clipboard.setData(ClipboardData(text: text));
    Get.snackbar(
      "Copied",
      "Protocol copied to clipboard.",
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.green.shade700,
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
    );
  }

  Future<void> sendMessage() async {
    final text = textController.text.trim();
    if (text.isEmpty) return;

    if (isListening.value) {
      isListening.value = false;
      _speechToText.stop();
    }

    messages.add(ChatMessage(text: text, isUser: true, time: null));
    textController.clear();
    _scrollToBottom();

    isTyping.value = true;
    _scrollToBottom();

    try {
      List<Map<String, String>> chatHistory =
          messages.map((m) {
            return {"role": m.isUser ? "user" : "assistant", "content": m.text};
          }).toList();

      final aiResponse = await AiService.askAssistant(text, chatHistory);

      // Secondary sanitizer to ensure UI is clean of markdown stars
      final cleanResponse = aiResponse.replaceAll(RegExp(r'\*\*|\*'), '');

      messages.add(ChatMessage(text: cleanResponse, isUser: false, time: null));
    } catch (e) {
      messages.add(
        ChatMessage(
          text:
              "System Error: Unable to reach AI servers. Please check your network connection.",
          isUser: false,
          time: null,
        ),
      );
    } finally {
      isTyping.value = false;
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }
}
