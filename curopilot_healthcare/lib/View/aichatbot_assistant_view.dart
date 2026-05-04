import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../Controller/ai_assistant_controller.dart';

class AiAssistantView extends StatelessWidget {
  AiAssistantView({super.key});

  final AiAssistantController controller = Get.put(AiAssistantController());
  final Color primaryBlue = const Color(0xFF2E6FF3);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FB),
      appBar: AppBar(
        backgroundColor: primaryBlue,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'curopilot_ai'.tr,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 18),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.cleaning_services_rounded, color: Colors.white, size: 20),
            tooltip: 'clear_chat'.tr,
            onPressed: () => controller.clearChat(),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Obx(() {
              if (controller.messages.isEmpty) {
                return _buildWelcomeScreen();
              }
              return _buildChatList();
            }),
          ),
          _buildInputArea(),
        ],
      ),
    );
  }

  // --- WELCOME & EMPTY STATE ---
  Widget _buildWelcomeScreen() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
        child: Column(
          children: [
            Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: primaryBlue.withOpacity(0.1),
                border: Border.all(color: primaryBlue.withOpacity(0.3), width: 2),
              ),
              child: Center(child: Icon(Icons.medical_information_rounded, size: 40, color: primaryBlue)),
            ),
            const SizedBox(height: 25),
            Text(
              'how_can_i_assist'.tr,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF1E293B)),
            ),
            const SizedBox(height: 8),
            Text(
              'ai_assistant_prompt'.tr,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 14, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 40),
            
            // Redesigned: Clear, Actionable Questions
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'suggested_questions'.tr,
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Colors.grey.shade500, letterSpacing: 1.2),
              ),
            ),
            const SizedBox(height: 15),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: controller.quickQuestions.length,
              itemBuilder: (context, index) {
                return GestureDetector(
                  onTap: () => controller.sendQuickPrompt(controller.quickQuestions[index]),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade200),
                      boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.help_outline_rounded, color: primaryBlue, size: 20),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            controller.quickQuestions[index],
                            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: Colors.black87),
                          ),
                        ),
                        Icon(Icons.arrow_forward_ios_rounded, color: Colors.grey.shade400, size: 14),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // --- CHAT LIST ---
  Widget _buildChatList() {
    return ListView.builder(
      controller: controller.scrollController,
      padding: const EdgeInsets.all(20),
      physics: const BouncingScrollPhysics(),
      itemCount: controller.messages.length + 1,
      itemBuilder: (context, index) {
        if (index == controller.messages.length) {
          if (controller.isTyping.value) return _buildTypingIndicator();
          return const SizedBox.shrink();
        }
        final msg = controller.messages[index];
        return _buildChatBubble(msg, index);
      },
    );
  }

  Widget _buildChatBubble(ChatMessage msg, int index) {
    return Align(
      alignment: msg.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 15),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        constraints: BoxConstraints(maxWidth: Get.width * 0.85),
        decoration: BoxDecoration(
          color: msg.isUser ? primaryBlue : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: msg.isUser ? const Radius.circular(16) : const Radius.circular(4),
            bottomRight: msg.isUser ? const Radius.circular(4) : const Radius.circular(16),
          ),
          border: msg.isUser ? null : Border.all(color: Colors.grey.shade200),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 5, offset: Offset(0, 2))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              msg.text,
              style: TextStyle(
                color: msg.isUser ? Colors.white : const Color(0xFF1E293B),
                fontSize: 15,
                fontWeight: FontWeight.w500,
                height: 1.4,
              ),
            ),
            // 🔥 NEW: Audio & Copy Utilities for AI Responses
            if (!msg.isUser) ...[
              const SizedBox(height: 12),
              Divider(color: Colors.grey.shade200, height: 1),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Obx(() {
                    bool isSpeaking = controller.speakingMessageIndex.value == index;
                    return GestureDetector(
                      onTap: () => controller.speakText(msg.text, index),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: isSpeaking ? Colors.red.shade50 : primaryBlue.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(isSpeaking ? Icons.stop_circle_rounded : Icons.volume_up_rounded, color: isSpeaking ? Colors.red : primaryBlue, size: 16),
                            const SizedBox(width: 6),
                            Text(
                              isSpeaking ? 'stop'.tr : 'listen'.tr,
                              style: TextStyle(color: isSpeaking ? Colors.red : primaryBlue, fontWeight: FontWeight.bold, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                  GestureDetector(
                    onTap: () => controller.copyToClipboard(msg.text),
                    child: Row(
                      children: [
                        Icon(Icons.copy_rounded, color: Colors.grey.shade500, size: 16),
                        const SizedBox(width: 4),
                        Text('copy'.tr, style: TextStyle(color: Colors.grey.shade500, fontSize: 12, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ],
              ),
            ]
          ],
        ),
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 15),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: primaryBlue)),
            const SizedBox(width: 10),
            Text('checking_protocols'.tr, style: const TextStyle(color: Colors.grey, fontSize: 13, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  // --- NEW: REDESIGNED INPUT AREA ---
  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.only(top: 10, bottom: 25, left: 15, right: 15),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, -5))],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // 1. Dedicated Microphone Button
          Obx(() {
            bool isListening = controller.isListening.value;
            return GestureDetector(
              onTap: () => controller.toggleListening(),
              child: Container(
                margin: const EdgeInsets.only(bottom: 2),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isListening ? Colors.red : const Color(0xFFF4F6FB),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isListening ? Icons.mic_rounded : Icons.mic_none_rounded,
                  color: isListening ? Colors.white : primaryBlue,
                  size: 26,
                ),
              ),
            );
          }),
          const SizedBox(width: 10),
          
          // 2. Text Field
          Expanded(
            child: Obx(() {
              bool isListening = controller.isListening.value;
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 2),
                decoration: BoxDecoration(
                  color: isListening ? Colors.red.shade50 : const Color(0xFFF4F6FB),
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(color: isListening ? Colors.red.shade200 : Colors.grey.shade300),
                ),
                child: TextField(
                  controller: controller.textController,
                  textInputAction: TextInputAction.send,
                  minLines: 1,
                  maxLines: 4, // Allows text field to grow if user types a lot
                  onSubmitted: (_) => controller.sendMessage(),
                  decoration: InputDecoration(
                    hintText: isListening ? 'listening'.tr : 'type_message'.tr,
                    hintStyle: TextStyle(color: isListening ? Colors.red.shade400 : Colors.grey, fontSize: 15),
                    border: InputBorder.none,
                  ),
                ),
              );
            }),
          ),
          const SizedBox(width: 10),

          // 3. Dedicated Send Button (Only shows when text exists)
          Obx(() {
            if (controller.isTextEmpty.value && !controller.isListening.value) {
              return const SizedBox.shrink(); // Hide button if no text
            }
            return GestureDetector(
              onTap: () => controller.sendMessage(),
              child: Container(
                margin: const EdgeInsets.only(bottom: 2),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: primaryBlue,
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: primaryBlue.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 3))],
                ),
                child: const Icon(Icons.send_rounded, color: Colors.white, size: 22),
              ),
            );
          }),
        ],
      ),
    );
  }
}
