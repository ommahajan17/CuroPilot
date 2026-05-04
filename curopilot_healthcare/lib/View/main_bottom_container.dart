import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../Controller/main_controller.dart';
import '../../Controller/notification_controller.dart'; // 🔥 Required for the badge
import 'package:curopilot_healthcare/View/aichatbot_assistant_view.dart';
import 'home_page_view.dart';
import 'cases_view.dart';
import 'notifications_view.dart'; // 🔥 The new Notifications Screen
import 'profile_view.dart';

class MainContainer extends StatelessWidget {
  const MainContainer({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(MainController());

    // Initialize Notification Controller globally so the bottom bar badge can read it
    final notifController = Get.put(NotificationController(), permanent: true);

    final Color primaryBlue = const Color(0xFF2E6FF3);
    final Color emergencyRed = const Color(0xFFD32F2F);

    // 🚀 Now 4 Core Screens
    final List<Widget> screens = [
      const HomeView(),
      const CasesView(),
      const NotificationsView(), // 🔥 Inserted at Index 2
      const ProfileView(), // Moved to Index 3
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),

      // 📱 DYNAMIC BODY WITH CROSS-FADE ANIMATION
      body: Obx(
        () => AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          transitionBuilder: (Widget child, Animation<double> animation) {
            return FadeTransition(opacity: animation, child: child);
          },
          child: screens[controller.currentIndex.value],
        ),
      ),

      // 🤖 FLOATING AI BUTTON (REAL ROUTING)
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.white,
        elevation: 8,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        onPressed: () {
          Get.to(
            () => AiAssistantView(),
            transition: Transition.downToUp,
            duration: const Duration(milliseconds: 350),
          );
        },
        child: Icon(Icons.smart_toy_rounded, color: primaryBlue, size: 32),
      ),

      // 🧭 BOTTOM NAVIGATION BAR
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 15,
              offset: Offset(0, -5),
            ),
          ],
        ),
        child: Obx(
          () => BottomNavigationBar(
            currentIndex: controller.currentIndex.value,
            onTap: controller.changeTab,
            selectedItemColor: emergencyRed,
            unselectedItemColor: Colors.grey.shade400,
            selectedLabelStyle: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 10,
            ),
            unselectedLabelStyle: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 10,
            ),
            type: BottomNavigationBarType.fixed,
            backgroundColor: Colors.white,
            elevation: 0,
            items: [
              BottomNavigationBarItem(
                icon: Icon(
                  Icons.home_filled,
                  size: controller.currentIndex.value == 0 ? 26 : 22,
                ),
                label: 'home'.tr,
              ),
              BottomNavigationBarItem(
                icon: Icon(
                  Icons.folder_copy_rounded,
                  size: controller.currentIndex.value == 1 ? 26 : 22,
                ),
                label: 'cases'.tr,
              ),

              // 🔥 DYNAMIC NOTIFICATION ICON WITH BADGE
              BottomNavigationBarItem(
                icon: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Icon(
                      Icons.notifications_rounded,
                      size: controller.currentIndex.value == 2 ? 26 : 22,
                    ),
                    if (notifController.unreadCount > 0)
                      Positioned(
                        top: -2,
                        right: -4,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            notifController.unreadCount.toString(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 8,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                label: 'alerts'.tr,
              ),

              BottomNavigationBarItem(
                icon: Icon(
                  Icons.person_rounded,
                  size: controller.currentIndex.value == 3 ? 26 : 22,
                ),
                label: 'profile'.tr,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
